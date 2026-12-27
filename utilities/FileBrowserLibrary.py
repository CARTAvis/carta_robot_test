"""Robot Framework keywords which compute what the file browser should show, and which check the images that it saves."""
import os
import time

import numpy as np
from FitsLibrary import _open_fits


def _get_date(path):
    """Return the time if the file is from today, or the date."""
    date = time.localtime(os.stat(path).st_mtime)
    if date[:3] >= time.localtime()[:3]:
        return time.strftime("%H:%M", date)
    return f"{date.tm_mday} {time.strftime('%b %Y', date)}"


def get_file_row(path, file_type):
    """Return the expected cells in the file list: name, type, size and date. The size of a CASA image is the sum of its files. The
    type of a folder is empty, and the number of items replaces the size."""
    name, date = os.path.basename(path), _get_date(path)
    if not file_type:
        items = len(os.listdir(path))
        return [name, "", f"{items} items" if items else "", date]
    size = os.path.getsize(path)
    if os.path.isdir(path):
        size = sum(os.path.getsize(os.path.join(folder, file)) for folder, _, files in os.walk(path) for file in files)
    for limit, unit in ((1e9, "GB"), (1e6, "MB"), (1e3, "kB")):
        if size >= limit:
            return [name, file_type, f"{size / limit:.1f} {unit}", date]
    return [name, file_type, f"{size} B", date]


def get_header_lines(path):
    """Return the lines "name = value / comment" of the primary header of a FITS file, without END."""
    lines = []
    with open(path, "rb") as file:
        while True:
            card = file.read(80).decode("ascii")
            name, rest = card[:8].strip(), card[10:]
            if name == "END":
                return lines
            if rest.startswith("'"):
                value, _, comment = rest[1:].partition("'")
                comment = comment.partition("/")[2]
            else:
                value, _, comment = rest.partition("/")
            lines.append(f"{name} = {value.strip()}" + (f" / {comment.strip()}" if comment.strip() else ""))


def header_text_should_be(text, path):
    """Compare an exported header with the FITS file. The numbers can have another format."""
    title, *actual = text.splitlines()
    expected = get_header_lines(path)
    if title != f"# {os.path.basename(path)}" or len(actual) != len(expected):
        raise AssertionError(f"The title is {title}, and there are {len(actual)} lines instead of {len(expected)}")
    for line, expected_line in zip(actual, expected):
        (name, _, value), (expected_name, _, expected_value) = line.partition(" = "), expected_line.partition(" = ")
        try:
            is_same = np.isclose(float(value), float(expected_value), rtol=1e-11, atol=0)
        except ValueError:
            is_same = value == expected_value
        if name != expected_name or not is_same:
            raise AssertionError(f"The line is {line} instead of {expected_line}")


def saved_image_should_be(path, source, expression):
    """Compare the shape and all pixels of a saved FITS file with a numpy ``expression``, which can use the pixels of the source file as
    ``image``. Its axes are polarization, channel, y and x. NaN only matches NaN."""
    actual, expected = np.asarray(_open_fits(path)[1]), np.asarray(eval(expression, {"image": _open_fits(source)[1], "np": np}))
    if actual.shape != expected.shape:
        raise AssertionError(f"The shape is {actual.shape} instead of {expected.shape}")
    wrong = ~np.isclose(actual, expected, rtol=1e-6, atol=0, equal_nan=True)
    if wrong.any():
        index = tuple(int(i) for i in np.argwhere(wrong)[0])
        raise AssertionError(f"{wrong.sum()} pixels are wrong. The pixel {index} is {actual[index]} instead of {expected[index]}")


def coordinates_should_be(path, axis, name, *values):
    """Check the name of an axis of a FITS file, and the coordinates of its first pixels without the projection."""
    header = _open_fits(path)[0]
    actual_name = header[f"CTYPE{axis}"].strip("' ")
    if actual_name != name:
        raise AssertionError(f"The axis {axis} is {actual_name} instead of {name}")
    start, reference, step = (float(header[f"{key}{axis}"]) for key in ("CRVAL", "CRPIX", "CDELT"))
    actual = [start + (pixel + 1 - reference) * step for pixel in range(len(values))]
    if not np.allclose(actual, [float(value) for value in values], rtol=1e-9, atol=1e-9):
        raise AssertionError(f"The coordinates of the axis {axis} are {actual} instead of {list(values)}")


def header_value_should_be(path, name, expected):
    """Compare a number in the primary header of a FITS file."""
    actual = float(_open_fits(path)[0][name])
    if not np.isclose(actual, float(expected), rtol=1e-9, atol=0):
        raise AssertionError(f"{name} is {actual} instead of {expected}")
