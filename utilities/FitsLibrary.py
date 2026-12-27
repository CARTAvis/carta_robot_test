"""Robot Framework keywords which compute expected values from the images on the disk."""
import numpy as np


def _open_fits(path):
    """Return the header and the primary image of a FITS file without reading all of it. The first axis of the array is the last one of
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
        return header, np.memmap(file, dtype=">f4", mode="r", offset=file.tell(), shape=tuple(shape))


def get_values_in_image(path, expression):
    """Return the list of values that a numpy ``expression`` gives. It can use the pixels as ``image``, in the order of
    polarization (if there is one), channel, y and x, and numpy as ``np``. Example: ``image[15, 25, 10:41]`` is a part of
    the row 25 in the channel 15."""
    return np.asarray(eval(expression, {"image": _open_fits(path)[1], "np": np}), dtype=float).tolist()


def values_should_match(actual, expected, tolerance):
    """Compare two lists of numbers. NaN only matches NaN."""
    actual, expected = np.asarray(actual, dtype=float), np.asarray(expected, dtype=float)
    if actual.shape != expected.shape:
        raise AssertionError(f"There are {actual.size} values instead of {expected.size}: {actual} instead of {expected}")
    is_wrong = ~np.isclose(actual, expected, rtol=0, atol=float(tolerance), equal_nan=True)
    if is_wrong.any():
        wrong = [(int(index), actual[index], expected[index]) for index in np.flatnonzero(is_wrong)[:8]]
        raise AssertionError(f"{int(is_wrong.sum())} of {actual.size} values are wrong. (index, actual, expected): {wrong}")


def get_values_in_moment_image(path, moment, x, y, cube="image", channels=None, include=None, exclude=None, rest_frequency=None):
    """Return the row ``y`` and the column ``x`` of a moment image. It is calculated from the pixels in the file.

    ``cube`` is a numpy expression for the pixels in the order of channel, y and x, as in `Get Values In Image`. It can be a
    part of the image or a polarization. ``channels`` is the first and the last channel. ``include`` and ``exclude`` are the
    limits of the mask. The velocities are in km/s, and are the ones of the spectral axis: radio velocity from a frequency
    with the ``rest_frequency`` in Hz, or the velocity in the file."""
    header, image = _open_fits(path)
    data = np.asarray(eval(cube, {"image": image, "np": np}), dtype=float)
    world = float(header["CRVAL3"]) + float(header["CDELT3"]) * (np.arange(1, len(data) + 1) - float(header["CRPIX3"]))
    if "FREQ" in header["CTYPE3"]:
        velocity = 299792.458 * (1 - world / float(rest_frequency or header["RESTFRQ"]))
    else:
        velocity = world / 1000
    width = abs(float(velocity[1] - velocity[0]))
    first, last = (int(channel) for channel in channels) if channels else (0, len(data) - 1)
    data, velocity = data[first : last + 1], velocity[first : last + 1]
    is_used = ~np.isnan(data)
    if include:
        is_used &= (data >= min(include)) & (data <= max(include))
    if exclude:
        is_used &= (data < min(exclude)) | (data > max(exclude))

    def calculate(spectrum, mask):
        values, coordinates = spectrum[mask], velocity[mask]
        if not values.size:
            return np.nan
        if moment == "average":
            return values.mean()
        if moment == "integrated":
            return values.sum() * width
        if moment == "median":
            # casacore takes the lower one of the two values in the middle if there are more than 100 values
            return np.percentile(values, 50, method="lower") if values.size > 100 else np.median(values)
        if moment == "median_coord":
            # the first channel where the cumulative sum has at least a half of the total
            return coordinates[np.argmax(values.cumsum() >= values.sum() / 2)]
        if moment == "standard_deviation":
            return values.std(ddof=1) if values.size > 1 else np.nan
        if moment == "rms":
            return np.sqrt((values**2).mean())
        if moment == "abs_mean_dev":
            return np.abs(values - values.mean()).mean()
        if moment in ("maximum", "minimum"):
            return values.max() if moment == "maximum" else values.min()
        if moment in ("maximum_coord", "minimum_coord"):
            return coordinates[values.argmax() if moment == "maximum_coord" else values.argmin()]
        center = (values * coordinates).sum() / values.sum()
        if moment == "weighted_coord":
            return center
        if moment == "weighted_dispersion_coord":
            return np.sqrt((values * (coordinates - center) ** 2).sum() / values.sum())
        raise ValueError(f"unknown moment {moment}")

    x, y = int(x), int(y)
    row = [float(calculate(data[:, y, i], is_used[:, y, i])) for i in range(data.shape[2])]
    column = [float(calculate(data[:, i, x], is_used[:, i, x])) for i in range(data.shape[1])]
    return row, column
