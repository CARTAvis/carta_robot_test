"""Robot Framework keywords which check many pixels of a screenshot in one call.

The other pixel checks start a Python process for each pixel. These keywords run in the robot process, so a test can
check a row of pixels, or a whole screenshot, without that cost. Like the other pixel checks, they do nothing if
${PIXEL_TESTING} is not True, and the test is shown as skipped then.
"""
import math

import numpy as np
from PIL import Image, ImageDraw
from robot.api import logger
from robot.libraries.BuiltIn import BuiltIn


def _is_disabled():
    if str(BuiltIn().get_variable_value("${PIXEL_TESTING}")) == "True":
        return False
    BuiltIn().run_keyword("Leave Out Pixel Check")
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


def vectors_should_have_angles(image, color, vectors, radius=6, tolerance=12):
    """Check the directions of lines without arrows. Each item of ``vectors`` is the center x and y in the screenshot, and the angle in
    degrees from the top through the left side, as a position angle is on the sky. The direction with the most pixels of the color
    within ``radius`` from the center is compared."""
    if _is_disabled():
        return
    mask = _mask(image, color, 60)
    angles = np.arange(180)
    steps = np.arange(-float(radius), float(radius) + 0.25, 0.5)
    x_offsets, y_offsets = -np.sin(np.radians(angles))[:, None] * steps, -np.cos(np.radians(angles))[:, None] * steps
    wrong, differences = [], []
    for x, y, angle in vectors:
        scores = mask[np.rint(y + y_offsets).astype(int), np.rint(x + x_offsets).astype(int)].mean(axis=1)
        best = angles[scores >= scores.max() - 0.04]
        # the mean of directions, for which 0 and 180 degrees are the same
        actual = np.degrees(np.angle(np.exp(2j * np.radians(best)).mean())) / 2
        difference = (actual - angle + 90) % 180 - 90
        differences.append(difference)
        if scores.max() < 0.8 or abs(difference) > float(tolerance):
            wrong.append(f"x={x:.0f}, y={y:.0f}: {actual % 180:.0f} instead of {angle % 180:.0f}, {scores.max():.0%} of the line is drawn")
    logger.info(f"{len(differences)} vectors in {image}, the differences are {np.round(differences, 1).tolist()}")
    if wrong or not differences:
        raise AssertionError(f"{len(wrong)} of {len(differences)} vectors in {image} are wrong: " + "; ".join(wrong[:8]))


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


def _parse_region(region, shape):
    """Return the slices of ``region``, which is "left,top,right,bottom" in pixels, and the position of its top left corner."""
    left, top, right, bottom = _color(region) if region else (0, 0, shape[1], shape[0])
    return (slice(top, bottom), slice(left, right)), (left, top)


def _segments(flags, offset=0):
    """Return the center and the length of each group of neighboring True values."""
    edges = np.flatnonzero(np.diff(np.concatenate(([0], np.asarray(flags, dtype=int), [0]))))
    return [((first + last - 1) / 2 + offset, int(last - first)) for first, last in zip(edges[::2], edges[1::2])]


def color_should_cross_line_at(
    image, line, color, centers, start, end, width=None, position_tolerance=1.5, width_tolerance=1.5, color_tolerance=40
):
    """Check where a part of a row or a column has the color. ``line`` is "row 10" or "column 10", and the part is from
    ``start`` to ``end``. If ``width`` is given, the color must have this width at each of the ``centers``."""
    if _is_disabled():
        return
    direction, position = line.split()
    start, end = round(float(start)), round(float(end))
    mask = _mask(image, color, color_tolerance)
    flags = (mask if direction == "row" else mask.T)[int(position)][start:end]
    actual = _segments(flags, start)
    expected = sorted(float(center) for center in centers)
    is_correct = len(actual) == len(expected) and all(
        abs(center - other) <= float(position_tolerance) and (width is None or abs(length - float(width)) <= float(width_tolerance))
        for (center, length), other in zip(actual, expected)
    )
    logger.info(f"{line} of {image}: expected {expected}, got {actual}")
    if not is_correct:
        raise AssertionError(
            f"The color {color} should cross the {line} of {image} at {np.round(expected, 1).tolist()} with a width of {width}, "
            f"but the centers and the widths are {actual}"
        )


def get_ellipse_path(x, y, radius_x, radius_y, angle=0):
    """Return the outline of an ellipse. The angle is counterclockwise in degrees, if the y axis points up."""
    x, y, radius_x, radius_y, angle = (float(value) for value in (x, y, radius_x, radius_y, angle))
    steps = np.linspace(0, 2 * np.pi, 361)
    return _rotate(np.stack([radius_x * np.cos(steps), radius_y * np.sin(steps)], axis=1), angle) + (x, y)


def get_rectangle_path(x, y, width, height, angle=0):
    """Return the outline of a rectangle with the center ``x``, ``y``. The angle is as in "Get Ellipse Path"."""
    x, y, width, height, angle = (float(value) for value in (x, y, width, height, angle))
    corners = np.array([(-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1)]) * (width / 2, height / 2)
    return _rotate(corners, angle) + (x, y)


def get_point_shape(x, y, shape, size):
    """Return the paths of a point annotation: "circle", "box", "diamond", "cross" or "x". The words after the first one are ignored."""
    x, y, half = float(x), float(y), float(size) / 2
    shape = shape.split()[0]
    if shape == "circle":
        return [get_ellipse_path(x, y, half, half)]
    if shape == "box":
        return [get_rectangle_path(x, y, 2 * half, 2 * half)]
    if shape == "diamond":
        return [[(x, y - half), (x + half, y), (x, y + half), (x - half, y), (x, y - half)]]
    if shape == "cross":
        return [[(x, y - half), (x, y + half)], [(x - half, y), (x + half, y)]]
    return [[(x - half, y - half), (x + half, y + half)], [(x - half, y + half), (x + half, y - half)]]


def color_should_fill_shape(image, color, path, region, tolerance=2, color_tolerance=60):
    """Check that the pixels with the color in the ``region`` are those inside of a closed path. Pixels closer to the path than the ``tolerance``
    are ignored."""
    if _is_disabled():
        return
    mask = _mask(image, color, color_tolerance)
    slices, (left, top) = _parse_region(region, mask.shape)
    canvas = Image.new("1", (mask.shape[1], mask.shape[0]))
    ImageDraw.Draw(canvas).polygon([(float(x), float(y)) for x, y in path], fill=1)
    wrong = np.argwhere((mask != np.asarray(canvas))[slices])[:, ::-1] + (left, top)
    points = np.concatenate([np.linspace(first, last, 50) for first, last in zip(np.array(path, dtype=float), np.array(path, dtype=float)[1:])])
    distances = [np.hypot(*(points - pixel).T).min() for pixel in wrong]
    if max(distances, default=0) > float(tolerance):
        raise AssertionError(f"The color {color} in {image} does not fill the shape: a wrong pixel is {max(distances):.1f} pixels away from the outline")


def _rotate(points, angle):
    cos, sin = math.cos(math.radians(angle)), math.sin(math.radians(angle))
    return points @ np.array([(cos, sin), (-sin, cos)])


def color_should_follow_paths(image, color, paths, region=None, tolerance=2, color_tolerance=60):
    """Check that the pixels with the color are on the paths, and that all parts of the paths have the color.

    Each path is a list of points in pixels of the screenshot, which are connected by straight lines. Only the pixels in the
    ``region`` are checked. The ``tolerance`` is the largest distance, so it must include half of the line width.
    """
    if _is_disabled():
        return
    mask = _mask(image, color, color_tolerance)
    slices, corner = _parse_region(region, mask.shape)
    actual = np.argwhere(mask[slices])[:, ::-1] + corner
    if actual.size == 0:
        raise AssertionError(f"There are no pixels with the color {color} in {image}")
    points = []
    for path in paths:
        path = np.array(path, dtype=float)
        for first, last in zip(path, path[1:]):
            steps = np.linspace(0, 1, max(2, 2 * int(np.hypot(*(last - first))) + 1))
            points.append(first + steps[:, None] * (last - first))
    expected = np.concatenate(points)
    stray, missing = _largest_distance(actual, expected), _largest_distance(expected, actual)
    logger.info(f"The largest distances are {stray:.2f} from a pixel to the paths, and {missing:.2f} from the paths to a pixel")
    if max(stray, missing) > float(tolerance):
        raise AssertionError(
            f"The color {color} in {image} does not follow the paths: a pixel is {stray:.2f} pixels away from the paths, "
            f"and a part of the paths is {missing:.2f} pixels away from a pixel with the color"
        )


def get_bounds_of_color(image, color, region=None, color_tolerance=60):
    """Return the left, top, right and bottom positions of the pixels with the color. Return None if the pixel testing is
    disabled."""
    if _is_disabled():
        return None
    mask = _mask(image, color, color_tolerance)
    slices, (left, top) = _parse_region(region, mask.shape)
    y, x = np.nonzero(mask[slices])
    if x.size == 0:
        raise AssertionError(f"There are no pixels with the color {color} in {image}")
    bounds = [int(x.min()) + left, int(y.min()) + top, int(x.max()) + left, int(y.max()) + top]
    logger.info(f"The color {color} is between {bounds[:2]} and {bounds[2:]} of {image}")
    return bounds


def get_vertical_lines_of_color(image, color, color_tolerance=60):
    """Return the horizontal positions of the vertical lines with the color. A line covers more than half of the height.

    The test needs the positions for the next steps, so this also works if the pixel testing is disabled."""
    mask = _mask(image, color, color_tolerance)
    flags = mask.sum(axis=0) > mask.shape[0] / 2
    lines = [float(center) for center, width in _segments(flags)]
    logger.info(f"The vertical lines with the color {color} in {image} are at {lines}")
    return lines


def color_should_have_bounds(image, color, bounds, region=None, tolerance=1.5, color_tolerance=60):
    """Check the left, top, right and bottom positions of the pixels with the color. A bound that is None is not checked."""
    if _is_disabled():
        return
    actual = get_bounds_of_color(image, color, region, color_tolerance)
    if any(b is not None and abs(a - float(b)) > float(tolerance) for a, b in zip(actual, bounds, strict=True)):
        raise AssertionError(f"The bounds of the color {color} in {image} should be {bounds}, but are {actual}")


def boxes_of_color_should_be(image, color, boxes, region=None, tolerance=1.5, color_tolerance=60, minimum_size=3):
    """Check the boxes around all shapes that have the color. Each box is "x, y" of its center, or "x, y, width, height". Parts of a shape
    that are at most 2 pixels away from each other belong together. Shapes that are smaller than ``minimum_size`` are ignored, such as pixels of a text."""
    if _is_disabled():
        return
    mask = _mask(image, color, int(color_tolerance))
    part, (left, top) = _parse_region(region, mask.shape)
    remaining = {(int(x) + left, int(y) + top) for y, x in np.argwhere(mask[part])}
    actual = []
    while remaining:
        shape = [remaining.pop()]
        for x, y in shape:
            near = {(x + dx, y + dy) for dx in range(-2, 3) for dy in range(-2, 3)} & remaining
            remaining -= near
            shape += near
        (x_min, y_min), (x_max, y_max) = np.min(shape, axis=0), np.max(shape, axis=0)
        if max(x_max - x_min, y_max - y_min) + 1 >= int(minimum_size):
            actual.append(((x_min + x_max) / 2, (y_min + y_max) / 2, x_max - x_min + 1, y_max - y_min + 1))
    logger.info(f"The boxes in {image} are {[tuple(map(float, box)) for box in actual]}")
    missing = []
    others = list(actual)
    for box in boxes:
        match = [other for other in others if all(abs(a - b) <= float(tolerance) for a, b in zip(other, box))]
        if match:
            others.remove(match[0])
        else:
            missing.append(tuple(round(float(value), 1) for value in box))
    if missing or others:
        raise AssertionError(f"{image} has no {color} at {missing}, but has it at {[tuple(map(float, box)) for box in others]}")


def color_should_have_opacity(image, image_without_color, points, color, opacity, tolerance=3):
    """Check that the color is blended with the opacity over the pixels of a screenshot without the color."""
    if _is_disabled():
        return
    actual, background = _load(image), _load(image_without_color)
    for x, y in points:
        x, y = round(float(x)), round(float(y))
        expected = float(opacity) * np.array(_color(color)) + (1 - float(opacity)) * background[y, x]
        if np.abs(actual[y, x] - expected).max() > float(tolerance):
            raise AssertionError(
                f"The pixel {x},{y} of {image} should be {expected.round().tolist()}, but is {actual[y, x].tolist()}. "
                f"The background is {background[y, x].tolist()}"
            )


def images_should_show_the_same(image, reference, region=None, tolerance=40, maximum=0, shift=1):
    """Compare a part of two images. If the image is an integer number of times larger, it is reduced to the size of the
    reference. The sizes can then differ by two pixels. Each pixel must be similar to the same pixel of the reference or to one
    of its neighbors, so a shift by ``shift`` pixels is ignored. At most ``maximum`` pixels can be different."""
    if _is_disabled():
        return
    count = _count_different_pixels(image, reference, region, tolerance, int(shift))
    if count > int(maximum):
        raise AssertionError(f"{count} pixels of {image} are different from {reference}")


def _count_different_pixels(image, reference, region, tolerance, shift=1):
    expected = _load(reference)
    with Image.open(image) as opened:
        scale = max(1, round(opened.width / expected.shape[1]))
        actual = np.asarray(opened.convert("RGB").reduce(scale)).astype(int)
    height, width = np.minimum(actual.shape[:2], expected.shape[:2])
    if max(actual.shape[0], expected.shape[0]) > height + 2 or max(actual.shape[1], expected.shape[1]) > width + 2:
        raise AssertionError(f"The size of {image} is {actual.shape[1::-1]}, but the size of {reference} is {expected.shape[1::-1]}")
    actual, expected = actual[:height, :width], expected[:height, :width]
    padded = np.pad(expected, ((shift, shift), (shift, shift), (0, 0)), mode="edge")
    shifted = [padded[y : y + height, x : x + width] for y in range(2 * shift + 1) for x in range(2 * shift + 1)]
    distance = np.min([np.abs(actual - other).max(axis=2) for other in shifted], axis=0)
    slices, _ = _parse_region(region, distance.shape)
    count = int((distance[slices] > float(tolerance)).sum())
    logger.info(f"{count} pixels of {image} are different from {reference}")
    return count


def get_image_size(image):
    """Return the width and the height."""
    with Image.open(image) as opened:
        return list(opened.size)


def pixel_should_have_rgba(image, x, y, rgba, tolerance=0):
    """Check the red, green, blue and alpha values of a pixel. The other keywords ignore the alpha value."""
    if _is_disabled():
        return
    with Image.open(image) as opened:
        actual = opened.convert("RGBA").getpixel((int(x), int(y)))
    if max(abs(a - b) for a, b in zip(actual, _color(rgba), strict=True)) > int(tolerance):
        raise AssertionError(f"The pixel {x},{y} of {image} should be {rgba}, but is {actual}")
