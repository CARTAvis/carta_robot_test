"""Robot Framework keywords which calculate histograms from the images on the disk, and compare them with the ones of CARTA."""
import math

import numpy as np
from FitsLibrary import _open_fits


def _calculate(path, expression, bins=None, minimum=None, maximum=None):
    """Return the center of the first bin, the width of the bins and the counts. The ``expression`` gives the pixels from ``image``. The
    default number of bins is the square root of the number of pixels in a plane. The pixels are 32-bit floats, as they are in CARTA."""
    with np.errstate(all="ignore"):
        pixels = np.asarray(eval(expression, {"image": _open_fits(path)[1], "np": np}), dtype=np.float32)
    bins = int(bins or max(2, math.sqrt(pixels.shape[-1] * pixels.shape[-2])))
    pixels = pixels[np.isfinite(pixels)]
    minimum = np.float32(pixels.min() if minimum is None else minimum)
    maximum = np.float32(pixels.max() if maximum is None else maximum)
    width = np.float32((float(maximum) - float(minimum)) / bins)
    pixels = pixels[(pixels >= minimum) & (pixels <= maximum)]
    counts = np.bincount(np.clip(((pixels - minimum) * (np.float32(1) / width)).astype(int), 0, bins - 1), minlength=bins)
    return float(minimum) + float(width) / 2, float(width), counts


def histogram_should_be(data, path, expression, bins=None, minimum=None, maximum=None, x_min=None, x_max=None):
    """Compare a list of (x, count) with the histogram of the pixels. ``minimum`` and ``maximum`` are the bounds of the pixels. ``x_min``
    and ``x_max`` are the range of a zoomed plot, which has one bin more on each side."""
    first, width, counts = _calculate(path, expression, bins, minimum, maximum)
    centers = first + width * np.arange(len(counts))
    if x_min is not None:
        part = slice(max(0, math.floor((float(x_min) - first) / width)), math.ceil((float(x_max) - first) / width) + 1)
        centers, counts = centers[part], counts[part]
    x, y = np.array(data, dtype=float).reshape(-1, 2).T
    if len(x) != len(centers):
        raise AssertionError(f"There are {len(x)} bins instead of {len(centers)}")
    if np.abs(x - centers).max() > 0.01 * width:
        raise AssertionError(f"The bins are from {x[0]} to {x[-1]} instead of {centers[0]} to {centers[-1]}")
    # a few pixels at the edge between two bins can be in the other one, because of the rounding
    if np.abs(y - counts).sum() > 0.0006 * counts.sum():
        wrong = [(float(x[i]), float(y[i]), int(counts[i])) for i in np.flatnonzero(y != counts)[:8]]
        raise AssertionError(f"The counts are wrong. (x, actual, expected): {wrong}")


def clip_values_should_be(actual, path, expression, percentage):
    """Compare the clip values with the percentiles of the histogram, such as 1% and 99% if the percentage is 99."""
    first, width, counts = _calculate(path, expression)
    sums = np.cumsum(counts) / counts.sum()
    expected = []
    for rank in (100 - float(percentage), float(percentage)):
        # the pixels are spread evenly in the bin which reaches the percentile
        index = int(np.searchsorted(sums, rank / 100))
        previous = sums[index - 1] if index else 0
        expected.append(first + width * (index - 0.5 + (rank / 100 - previous) / (sums[index] - previous)))
    if np.abs(np.array(actual, dtype=float) - np.array(expected)).max() > 0.1 * width:
        raise AssertionError(f"The clip values are {actual} instead of {[float(value) for value in expected]}")


def get_mean_and_deviation(path, expression):
    """Return the mean and the standard deviation of the pixels, and the centers of the first and the last bin."""
    first, width, counts = _calculate(path, expression)
    pixels = np.asarray(eval(expression, {"image": _open_fits(path)[1], "np": np}), dtype=float)
    return float(np.nanmean(pixels)), float(np.nanstd(pixels)), first, first + width * (len(counts) - 1)
