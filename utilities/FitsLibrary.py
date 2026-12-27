"""Robot Framework keywords which compute expected values from the images on the disk."""
import numpy as np


def _open_fits(path):
    """Return the primary image of a FITS file without reading all of it. The first axis of the array is the last one of
    the file."""
    header = {}
    with open(path, "rb") as file:
        while "END" not in header:
            block = file.read(2880).decode("ascii")
            if len(block) < 2880:
                raise ValueError(f"{path} has no complete FITS header")
            for card in (block[start : start + 80] for start in range(0, 2880, 80)):
                header.setdefault(card[:8].strip(), card[10:].split("/")[0].strip())
        if header["BITPIX"] != "-32" or float(header.get("BSCALE", 1)) != 1 or float(header.get("BZERO", 0)) != 0:
            raise ValueError(f"{path} does not have 32-bit float pixels")
        shape = [int(header[f"NAXIS{axis}"]) for axis in range(int(header["NAXIS"]), 0, -1)]
        return np.memmap(file, dtype=">f4", mode="r", offset=file.tell(), shape=tuple(shape))


def get_values_in_image(path, expression):
    """Return the list of values that a numpy ``expression`` gives. It can use the pixels as ``image``, in the order of
    polarization (if there is one), channel, y and x, and numpy as ``np``. Example: ``image[15, 25, 10:41]`` is a part of
    the row 25 in the channel 15."""
    return np.asarray(eval(expression, {"image": _open_fits(path), "np": np}), dtype=float).tolist()


def values_should_match(actual, expected, tolerance):
    """Compare two lists of numbers. NaN only matches NaN."""
    actual, expected = np.asarray(actual, dtype=float), np.asarray(expected, dtype=float)
    if actual.shape != expected.shape:
        raise AssertionError(f"There are {actual.size} values instead of {expected.size}: {actual} instead of {expected}")
    is_wrong = ~np.isclose(actual, expected, rtol=0, atol=float(tolerance), equal_nan=True)
    if is_wrong.any():
        wrong = [(int(index), actual[index], expected[index]) for index in np.flatnonzero(is_wrong)[:8]]
        raise AssertionError(f"{int(is_wrong.sum())} of {actual.size} values are wrong. (index, actual, expected): {wrong}")
