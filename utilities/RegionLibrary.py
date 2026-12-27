"""Robot Framework keywords for region files, and for the regions that CARTA shows."""
import math
import re

from robot.api import logger

# with other names, since Robot Framework would use these functions as keywords of this library
from CatalogLibrary import format_angle as _format_angle, get_sky_positions as _get_sky_positions
from FitsLibrary import get_position_at_coordinates as _get_position_at_coordinates

_HEADERS = {"reg": "# Region file format: DS9", "crtf": "#CRTFv0 CASA Region Text Format version 0"}
_ARCSEC = {'"': 1, "'": 60, "deg": 3600}


def create_region_file(path, *lines, image=None):
    """Create a DS9 (.reg) or CASA (.crtf) region file. Sky coordinates are written as "<50,40>", which is a position in pixels of the
    ``image`` from 0. They are in degrees and ICRS, or have another format or system, as in "<50,40 hms>" or "<50,40 Galactic>"."""
    is_casa = path.endswith(".crtf")

    def replace(match):
        x, y, style = float(match[1]), float(match[2]), match[3]
        is_sexagesimal = style in ("hms", "h:m:s")
        [(longitude, latitude)] = _get_sky_positions(image, [(x, y)], "ICRS" if is_sexagesimal or not style else style)
        if is_sexagesimal:
            return f"{_format_angle(longitude, style)}, {_format_angle(latitude, style.replace('h', 'd'))}"
        unit = "deg" if is_casa else ""
        return f"{longitude:.8f}{unit}, {latitude:.8f}{unit}"

    text = "\n".join([_HEADERS[path.split(".")[-1]], *lines, ""])
    text = re.sub(r"<([\d.]+),([\d.]+)(?: ([^<>]+))?>", replace, text)
    logger.info(text)
    with open(path, "w", encoding="utf-8") as file:
        file.write(text)


def _parse_size(text):
    """Return an angle such as 18.0", 1.5' or 2.0 deg in arcsec."""
    number, unit = re.fullmatch(r"([-+.\de]+)\s*(\"|'|deg)", text.strip()).groups()
    return float(number) * _ARCSEC[unit]


def get_regions_in_pixels(rows, image, scale=3.6):
    """Convert the rows of the region list to lists of the type, the center and the size in pixels of the image, and the angle."""
    regions = []
    for name, kind, center, size, angle in rows:
        x, y = _get_position_at_coordinates(image, *center.split())
        sizes = [_parse_size(part) / float(scale) for part in size.split("\n") if part.strip()]
        regions.append([kind, x, y, *sizes, float(angle)])
    return regions


def regions_should_be(rows, image, expected, tolerance=0.03, scale=3.6):
    """Compare the rows of the region list with texts such as "Ellipse 50 40 10 5 300": the type, the center and the size in pixels, and the
    angle in degrees. The angle has an uncertainty of 0.1, and those of a half turn more are the same."""
    actual = get_regions_in_pixels(rows, image, scale)
    actual_text = "\n".join(" ".join([region[0], *(f"{value:.3f}" for value in region[1:])]) for region in actual)
    logger.info(actual_text)
    is_correct = len(actual) == len(expected)
    for region, text in zip(actual, expected):
        kind, numbers = re.fullmatch(r"([A-Za-z][A-Za-z -]*[A-Za-z]) ([-\d. ]+)", text).groups()
        numbers = [float(number) for number in numbers.split()]
        values = region[1:]
        if region[0] != kind or len(numbers) != len(values):
            is_correct = False
            continue
        is_correct &= all(abs(a - b) <= float(tolerance) for a, b in zip(values[:-1], numbers[:-1]))
        is_correct &= abs((values[-1] - numbers[-1] + 90) % 180 - 90) <= 0.15
    if not is_correct:
        raise AssertionError("The regions should be\n" + "\n".join(expected) + "\nbut are\n" + actual_text)


def shape_in_region_file_should_be(path, shape, *numbers, unit="", tolerance=0.02):
    """Check the numbers of the first ``shape``, such as "circle", in a region file, and that the last one has the unit."""
    with open(path, encoding="utf-8") as file:
        text = file.read()
    logger.info(text)
    match = re.search(rf"^(?:# |ann )?{shape}\s*[(\[](.*?)(?:\)| coord=|$)", text, re.MULTILINE)
    if not match:
        raise AssertionError(f"There is no {shape} in\n{text}")
    parts = re.findall(r"(-?\d+\.?\d*)\s*([^\s,\[\]]*)", match[1])
    values = [float(value) for value, _ in parts]
    is_correct = len(values) == len(numbers) and all(abs(a - float(b)) <= float(tolerance) for a, b in zip(values, numbers))
    if not is_correct or parts[-1][1] != unit:
        raise AssertionError(f"The {shape} should have the numbers {list(numbers)} and the unit '{unit}', but is {match[0]}")


def fields_should_be(actual, *expected, tolerance=0.02):
    """Compare fields of the region dialog with texts such as "Width=20". Numbers can be different by the tolerance."""
    wrong = []
    for text in expected:
        name, value = text.split("=", 1)
        shown = actual.get(name)
        try:
            is_equal = math.isclose(float(shown), float(value), abs_tol=float(tolerance))
        except (TypeError, ValueError):
            is_equal = shown == value
        if not is_equal:
            wrong.append(f"{name} should be {value}, but is {shown}")
    if wrong:
        raise AssertionError("\n".join(wrong))
