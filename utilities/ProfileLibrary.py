"""Robot Framework keywords which smooth profiles and calculate the profiles of regions, to compare them with the ones of CARTA."""
import math

import FitsLibrary
import numpy as np
from robot.api import logger
from scipy import signal


def get_smoothed_profile(x, y, method, size, order=0):
    """Return the x and y values of a smoothed profile. The ``size`` is the number of channels of the kernel, the bin or the group, or the
    sigma of a Gaussian in channels. A channel has no value if there is a blank channel or the end of the profile in its kernel.

    An even kernel of "Boxcar" has one channel more on the right side. The other kernels are symmetric. The Gaussian ends at 4 sigma, and
    the Hanning window has its zeros outside of the kernel. "Decimation" keeps the minimum and the maximum of each group."""
    x, y, size = np.asarray(x, dtype=float), np.asarray(y, dtype=float), float(size)
    if method in ("Binning", "Decimation"):
        groups = [slice(start, start + int(size)) for start in range(0, len(x), int(size))]
        if method == "Binning":
            return [float(x[group].mean()) for group in groups], [float(y[group].mean()) for group in groups]
        indexes = sorted({group.start + int(function(y[group])) for group in groups for function in (np.argmin, np.argmax)})
        return x[indexes].tolist(), y[indexes].tolist()
    if method == "Boxcar":
        offsets = np.arange(int(size)) - (int(size) - 1) // 2
        weights = np.ones(len(offsets))
    elif method == "Gaussian":
        offsets = np.arange(-math.ceil(4 * size), math.ceil(4 * size) + 1)
        weights = np.exp(-(offsets**2) / (2 * size**2))
    elif method == "Hanning":
        offsets = np.arange(int(size)) - int(size) // 2
        weights = np.cos(np.pi * offsets / (size + 1)) ** 2
    elif method == "Savitzky-Golay":
        offsets = np.arange(int(size)) - int(size) // 2
        weights = signal.savgol_coeffs(int(size), int(order), use="dot")
    else:
        raise ValueError(f"unknown method {method}")
    result = np.full(len(y), np.nan)
    for index in range(-offsets[0], len(y) - offsets[-1]):
        result[index] = (y[index + offsets] * weights).sum() / weights.sum()
    return x.tolist(), result.tolist()


def smoothed_profile_should_be(lines, smoothed_lines, method, size, order=0, tolerance=1e-6):
    """Compare the exported data of a smoothed profile with the ones that are calculated from the original profile. Both are the lines of
    a file with x and y in the first two columns. The tolerance is relative to the largest value."""
    (x, y), (actual_x, actual_y) = (
        np.array([[float(value) for value in line.split("\t")[:2]] for line in data if line.strip() and not line.startswith("#")]).T
        for data in (lines, smoothed_lines)
    )
    expected_x, expected_y = (np.array(values) for values in get_smoothed_profile(x, y, method, size, order))
    # channels without a value are not in the file
    has_value = ~np.isnan(expected_y)
    expected_x, expected_y = expected_x[has_value], expected_y[has_value]
    actual_x, actual_y = actual_x[~np.isnan(actual_y)], actual_y[~np.isnan(actual_y)]
    if not len(expected_x):
        raise AssertionError(f"{method}: the kernel is wider than the profile")
    if len(actual_x) != len(expected_x):
        raise AssertionError(f"{method}: there are {len(actual_x)} channels instead of {len(expected_x)}")
    if not np.allclose(actual_x, expected_x, rtol=1e-9, atol=0):
        raise AssertionError(f"{method}: the x values are {actual_x[:5]} ... instead of {expected_x[:5]} ...")
    difference = np.abs(actual_y - expected_y) / np.abs(expected_y).max()
    logger.info(f"{method}: {len(actual_x)} channels, the largest relative difference is {difference.max():.2g}")
    if difference.max() > float(tolerance):
        index = int(difference.argmax())
        raise AssertionError(f"{method}: the value at x = {actual_x[index]} is {actual_y[index]} instead of {expected_y[index]}")


def get_mean_profile_of_region(path, shape, *numbers):
    """Return the mean of the pixels of a region in each channel of a cube with one polarization.

    The numbers are the position in degrees for a "point", then the width and the height in arcsec for a "rectangle", or the radius for a
    "circle". A "polygon" has the positions of its corners. The pixels with their center in the region are used."""
    header, image = FitsLibrary._open_fits(path)
    numbers = [float(number) for number in numbers]
    scale = abs(float(header["CDELT2"])) * 3600
    y, x = np.mgrid[: image.shape[-2], : image.shape[-1]]
    corners = [FitsLibrary.get_position_at_coordinates(path, *numbers[index : index + 2]) for index in range(0, len(numbers) - 1, 2)]
    x0, y0 = corners[0]
    if shape == "point":
        is_inside = (x == round(x0)) & (y == round(y0))
    elif shape == "rectangle":
        is_inside = (np.abs(x - x0) <= numbers[2] / scale / 2) & (np.abs(y - y0) <= numbers[3] / scale / 2)
    elif shape == "circle":
        is_inside = (x - x0) ** 2 + (y - y0) ** 2 <= (numbers[2] / scale) ** 2
    elif shape == "polygon":
        # a line to the right crosses the edges of the polygon an odd number of times
        is_inside = np.zeros(x.shape, dtype=bool)
        for (x1, y1), (x2, y2) in zip(corners, corners[1:] + corners[:1]):
            if y1 != y2:
                is_inside ^= ((y1 > y) != (y2 > y)) & (x < x1 + (y - y1) * (x2 - x1) / (y2 - y1))
    else:
        raise ValueError(f"unknown shape {shape}")
    pixels = image.reshape(-1, *image.shape[-2:])[:, is_inside].astype(float)
    logger.info(f"{shape}: {pixels.shape[1]} pixels")
    return [float(value) for value in np.nanmean(pixels, axis=1)]


def get_rotation_measure(wavelength_squares, angles):
    """Return the slope of polarization angles in degrees against the squares of the wavelength in m^2, in rad/m^2. The difference between two
    channels must be less than 90 degrees. Blank channels are left out."""
    squares, angles = np.asarray(wavelength_squares, dtype=float), np.asarray(angles, dtype=float)
    is_used = np.isfinite(angles)
    return float(np.polyfit(squares[is_used], np.unwrap(np.radians(angles[is_used]), period=np.pi), 1)[0])
