"""Robot Framework keywords which check many pixels of a screenshot in one call.

The other pixel checks start a Python process for each pixel. These keywords run in the robot process, so a test can
check a row of pixels, or a whole screenshot, without that cost. Like the other pixel checks, they do nothing if
${PIXEL_TESTING} is not True.
"""
import math

import numpy as np
from PIL import Image, ImageDraw
from robot.api import logger
from robot.libraries.BuiltIn import BuiltIn


def _is_disabled():
    if str(BuiltIn().get_variable_value("${PIXEL_TESTING}")) == "True":
        return False
    logger.info("Pixel testing is disabled.", also_console=True)
    return True


def _load(image):
    with Image.open(image) as opened:
        return np.asarray(opened.convert("RGB")).astype(int)


def _color(text):
    return tuple(int(value) for value in str(text).split(","))


def _mask(image, color, tolerance):
    return (np.abs(_load(image) - np.array(_color(color))) <= int(tolerance)).all(axis=2)


def _runs(flags):
    """Return the center of each group of neighboring True values."""
    indexes = np.flatnonzero(flags)
    if indexes.size == 0:
        return []
    return [float(group.mean()) for group in np.split(indexes, np.flatnonzero(np.diff(indexes) > 1) + 1)]


def pixels_in_row_should_have_colors(image, y, xs, colors, tolerance=0):
    """Check the pixels at the positions ``xs`` of the row ``y``. Each color is "r,g,b". An empty color is not checked."""
    if _is_disabled():
        return
    row = _load(image)[int(y)]
    wrong = []
    for x, color in zip(xs, colors, strict=True):
        if not color:
            continue
        actual = tuple(int(value) for value in row[int(x)])
        if max(abs(a - b) for a, b in zip(actual, _color(color))) > int(tolerance):
            wrong.append(f"x={x}: expected {color}, got {','.join(map(str, actual))}")
    if wrong:
        raise AssertionError(f"Wrong colors in the row {y} of {image}: " + "; ".join(wrong))


def color_should_cross_row_at(image, y, color, xs, position_tolerance=1.5, color_tolerance=0):
    """Check that the row ``y`` has the color at the positions ``xs``, and nowhere else. ``xs`` are the centers of lines."""
    if _is_disabled():
        return
    actual = _runs(_mask(image, color, color_tolerance)[int(y)])
    expected = sorted(float(x) for x in xs)
    if len(actual) != len(expected) or any(abs(a - b) > float(position_tolerance) for a, b in zip(actual, expected)):
        raise AssertionError(f"The color {color} should cross the row {y} of {image} at {expected}, but it does at {actual}")


def pixel_grid_should_be_visible(image, y, xs, is_visible, opacity=0.25, tolerance=4):
    """Check the edges between the columns of an image with the centers ``xs``. The grid lines are white. Their opacity is
    at most ``opacity``, and it is lower if the line is not exactly on a pixel of the screenshot."""
    if _is_disabled():
        return
    row = _load(image)[int(y)]

    def is_line(pixel, color):
        fraction = (pixel - color).sum() / (255 - color).sum()
        is_mixed_with_white = np.abs(pixel - (color + fraction * (255 - color))).max() <= int(tolerance)
        return is_mixed_with_white and float(opacity) / 2 < fraction < float(opacity) + 0.02

    for left, right in zip(xs, xs[1:]):
        left, right = int(left), int(right)
        middle = row[(left + right) // 2 - 5 : (left + right) // 2 + 6]
        has_line = any(is_line(pixel, color) for pixel in middle for color in (row[left], row[right]))
        if has_line != bool(is_visible):
            raise AssertionError(f"Grid line between x={left} and x={right} of {image}: {has_line}, pixels: {middle.tolist()}")


def blocks_in_row_should_have_sizes(
    image, y, xs, values, intensity_min, intensity_max, width_min, width_max, color, tolerance=1.6
):
    """Check the widths of square blocks with the centers ``xs``. The width increases linearly with the value from
    ``width_min`` at ``intensity_min`` to ``width_max`` at ``intensity_max``."""
    if _is_disabled():
        return
    row = _load(image)[int(y)]
    has_color = np.abs(row - np.array(_color(color))).max(axis=1) <= 2
    intensity_min, intensity_max = float(intensity_min), float(intensity_max)
    fractions = np.clip((np.array(values, dtype=float) - intensity_min) / (intensity_max - intensity_min), 0, 1)
    expected = float(width_min) + fractions * (float(width_max) - float(width_min))
    half_pitch = (int(xs[1]) - int(xs[0])) // 2
    actual = np.array([has_color[int(x) - half_pitch : int(x) + half_pitch].sum() for x in xs])
    if (np.abs(actual - expected) > float(tolerance)).any():
        raise AssertionError(
            f"Widths of the blocks in row {y} of {image} should be {expected.round(1).tolist()}, but are {actual.tolist()}"
        )


def _draw_marker(shape, size, thickness, half_window, oversampling=4):
    """Return the mask of an ideal catalog marker in the center of a square window."""
    width = (2 * half_window + 1) * oversampling
    canvas = Image.new("1", (width, width))
    draw = ImageDraw.Draw(canvas)
    center = width / 2
    radius, line = size / 2 * oversampling, thickness * oversampling

    def polygon(number, start, outer):
        angles = [math.radians(start + 360 / number * index) for index in range(number)]
        return [(center + outer * math.cos(angle), center + outer * math.sin(angle)) for angle in angles]

    # number of corners, direction of the first corner clockwise from the right, and radius of the circumscribed circle
    polygons = {
        "circle-lined": (90, 0, radius),
        "circle-filled": (90, 0, radius),
        "box-lined": (4, 45, radius),
        "rhomb-lined": (4, 0, radius),
        "hexagon-lined": (6, 0, radius),
        "hexagon-lined-2": (6, 30, radius),
        "triangle-lined-up": (3, -90, radius),
        "triangle-lined-down": (3, 90, radius),
    }
    if shape in polygons:
        number, start, outer = polygons[shape]
        draw.polygon(polygon(number, start, outer), fill=1)
        if shape.split("-")[1] != "filled":
            draw.polygon(polygon(number, start, outer - line / math.cos(math.pi / number)), fill=0)
    else:
        # the shader makes the lines shorter by half of the thickness at each end
        for start in {"cross-filled": (0, 90), "x-filled": (45, 135)}[shape]:
            draw.line(polygon(2, start, radius - line / 2), fill=1, width=round(line))
    cells = np.asarray(canvas).reshape(2 * half_window + 1, oversampling, 2 * half_window + 1, oversampling)
    return cells.mean(axis=(1, 3)) >= 0.5


def _largest_distance(points, others):
    """Return how far a point can be from the closest one of the other points."""
    return np.sqrt(((points[:, None, :] - others[None, :, :]) ** 2).sum(axis=2)).min(axis=1).max()


def marker_should_have_shape(image, x, y, color, shape, size, thickness, tolerance=2.2):
    """Compare a catalog marker with an ideal one. Each pixel of one of them must be close to a pixel of the other one."""
    if _is_disabled():
        return
    x, y, half_window = int(x), int(y), int(size) // 2 + 4
    window = _mask(image, color, 30)[y - half_window : y + half_window + 1, x - half_window : x + half_window + 1]
    actual = np.argwhere(window)
    if actual.size == 0:
        raise AssertionError(f"There is no marker at {x},{y} of {image}")
    expected = np.argwhere(_draw_marker(shape, float(size), float(thickness), half_window))
    distance = max(_largest_distance(actual, expected), _largest_distance(expected, actual))
    logger.info(f"The largest distance to the shape {shape} is {distance:.2f} pixels")
    if distance > float(tolerance):
        raise AssertionError(
            f"The marker at {x},{y} of {image} is not {shape} with a size of {size} and a thickness of {thickness}: "
            f"the largest distance is {distance:.2f} pixels"
        )


def get_number_of_pixels_with_color(image, color, tolerance=0):
    """Return the number of pixels with the color. Return None if the pixel testing is disabled."""
    if _is_disabled():
        return None
    count = int(_mask(image, color, tolerance).sum())
    logger.info(f"{count} pixels of {image} have the color {color}")
    return count


def get_scaled_color_indexes(values, clip_min, clip_max, formula, number_of_colors, margin=0.03):
    """Return the index of the color for each value, or None if the result is too close to the edge between two colors.

    ``formula`` is the scaling function of ``x``, which is the value normalized to the range from 0 to 1 by the clip
    values. The functions of the math module can be used in it.
    """
    indexes = []
    for value in values:
        x = (float(value) - float(clip_min)) / (float(clip_max) - float(clip_min))
        x = min(max(x, 0.0), 1.0)
        position = eval(formula, {**vars(math), "x": x, "min": min, "max": max})  # the formulas are in the test suite
        position = min(max(position, 0.0), 1.0) * int(number_of_colors)
        edge = round(position)
        is_close = 0 < edge < int(number_of_colors) and abs(position - edge) < float(margin)
        indexes.append(None if is_close else min(int(position), int(number_of_colors) - 1))
    if sum(index is None for index in indexes) > 1:
        raise ValueError(f"More than one value is too close to the edge between two colors: {formula}")
    logger.info(f"{formula}: {indexes}")
    return indexes
