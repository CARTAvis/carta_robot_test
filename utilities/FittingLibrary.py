"""Robot Framework keywords which check the results of the image fitting dialog."""
import math
import re

import numpy as np
import FitsLibrary

_UNITS = {"px": 1, "arcsec": 1, "arcmin": 60, "deg": 3600, "mas": 1e-3}
# 120 x 100 pixels of 0.5 arcsec, with a beam of 4 x 2 arcsec
_HEADER = {
    "CTYPE1": "'RA---SIN'", "CRVAL1": 150.0, "CRPIX1": 61.0, "CDELT1": -0.5 / 3600, "CUNIT1": "'deg     '",
    "CTYPE2": "'DEC--SIN'", "CRVAL2": 40.0, "CRPIX2": 51.0, "CDELT2": 0.5 / 3600, "CUNIT2": "'deg     '",
    "RADESYS": "'ICRS    '", "BUNIT": "'Jy/beam '", "BMAJ": 4 / 3600, "BMIN": 2 / 3600, "BPA": 0.0,
}  # fmt: skip


def gaussian(components, background="0"):
    """Return the numpy expression of an image. Each component is a list of the center x and y in pixels, the amplitude, the FWHM of the
    major and the minor axis in pixels, and the position angle from the y axis to the negative x axis in degrees."""
    expression = str(background)
    for x, y, amplitude, major, minor, angle in components:
        cos, sin = math.cos(math.radians(float(angle))), math.sin(math.radians(float(angle)))
        along = f"((y - {y}) * {cos} - (x - {x}) * {sin}) / {major}"
        across = f"((x - {x}) * {cos} + (y - {y}) * {sin}) / {minor}"
        expression += f" + {amplitude} * np.exp(-4 * np.log(2) * (({along}) ** 2 + ({across}) ** 2))"
    return expression


def create_gaussian_image(path, components, background="0", noise=0.01, **header):
    """Create an image with Gaussian components, and noise that is always the same. A card of the header that is None is left out."""
    expression = f"{gaussian(components, background)} + np.random.default_rng(1).normal(0, {noise}, x.shape)"
    cards = {name: value for name, value in {**_HEADER, **header}.items() if value is not None and str(value) != "None"}
    FitsLibrary.create_fits_file(path, -32, expression, 120, 100, **{name: f"{value:.12g}" if isinstance(value, float) else value for name, value in cards.items()})


def create_gaussian_cube(path, components, channels, polarizations):
    """Create a cube with noise. The parameters of the components can be expressions with the index of the ``channel`` and the one of the
    ``polarization``."""
    names = {"channel": "np.indices(x.shape)[1]", "polarization": "np.indices(x.shape)[0]"}
    components = [[re.sub(r"\b(channel|polarization)\b", lambda match: names[match[0]], f"({value})") for value in part[:5]] + part[5:] for part in components]
    axes = {"CTYPE3": "'FREQ    '", "CRVAL3": 1e11, "CRPIX3": 1.0, "CDELT3": 1e6, "CUNIT3": "'Hz      '"}
    axes.update({"CTYPE4": "'STOKES  '", "CRVAL4": 1.0, "CRPIX4": 1.0, "CDELT4": 1.0})
    expression = f"{gaussian(components)} + np.random.default_rng(1).normal(0, 0.01, x.shape)"
    cards = {name: f"{value:.12g}" if isinstance(value, float) else value for name, value in {**_HEADER, **axes}.items()}
    FitsLibrary.create_fits_file(path, -32, expression, 120, 100, channels, polarizations, **cards)


def get_fit_results(text):
    """Return the numbers in the text of the tab with the fitting results: a list of components, and the background. Each component and
    the background have the name of the parameter, and the value as text, its uncertainty (None if it is fixed), and the unit."""
    results = []
    for line in text.splitlines():
        if line.startswith("Component #"):
            results.append({})
        match = re.match(r"(\S[^=]*?)\s*= (\S+)(?: \((\w+)\))?(?: ± (\S+))?(?: \((?!fixed)(.*?)\))?(?: \(fixed\))?$", line)
        if match:
            name, value, value_unit, error, unit = match.groups()
            if name == "Background":
                return results, (float(value), None if error is None else float(error))
            results[-1][name] = value, None if error is None else float(error), unit or value_unit
    raise AssertionError(f"There is no fitting result: {text}")


def fit_should_be(text, path, components, background=0, x_size=0.5, y_size=0.5, beam=32):
    """Compare the results with the components of the image. The order can be different. The sizes of a pixel are in arcsec. If there are
    no sky coordinates, ``x_size`` and ``y_size`` are 1. The ``beam`` is the product of its axes in pixels, 0 if the
    unit is Jy/pixel, or None if there is no flux.

    The size of an axis is the angular distance between its ends, so it also depends on the angle if the pixels are not squares."""
    results, actual_background = get_fit_results(text)
    if len(results) != len(components):
        raise AssertionError(f"There are {len(results)} components instead of {len(components)}: {text}")
    x_size, y_size = float(x_size), float(y_size)
    actual, expected = [], []
    for result in results:
        x, y = (result[f"Center {axis}"][0] for axis in "XY")
        x, y = (float(x), float(y)) if result["Center X"][2] == "px" else FitsLibrary.get_position_at_coordinates(path, x, y)
        major, minor = (float(result[f"FWHM {axis} Axis"][0]) * _UNITS[result[f"FWHM {axis} Axis"][2]] for axis in ("Major", "Minor"))
        flux = float(result["Integrated flux"][0]) if beam is not None else 0
        actual.append([x, y, float(result["Amplitude"][0]), major, minor, float(result["P.A."][0]), flux])
    for x, y, amplitude, major, minor, angle in (map(float, component) for component in components):
        cos, sin = math.cos(math.radians(angle)), math.sin(math.radians(angle))
        if beam is None:
            flux = 0
        else:
            flux = amplitude * major * minor / float(beam) if float(beam) else amplitude * major * minor * math.pi / 4 / math.log(2)
        sizes = major * math.hypot(cos * y_size, sin * x_size), minor * math.hypot(cos * x_size, sin * y_size)
        expected.append([x, y, amplitude, *sizes, angle, flux])
    for values, truth in zip(sorted(actual), sorted(expected)):
        # the angle of a circle is arbitrary, and the one of an ellipse is the same after 180 degrees
        is_circle = abs(truth[3] - truth[4]) < 0.01 * truth[3]
        turn = 0 if is_circle else abs((values[5] - truth[5] + 90) % 180 - 90)
        is_close = np.isclose(values[2:5] + values[6:], truth[2:5] + truth[6:], rtol=0.03 , atol=0).all()
        if not is_close or max(abs(values[0] - truth[0]), abs(values[1] - truth[1])) > 0.2  or turn > 2 :
            names = "(x, y, amplitude, major axis, minor axis, angle, flux)"
            raise AssertionError(f"The component is {np.round(values, 4).tolist()} instead of {np.round(truth, 4).tolist()} {names}")
    if abs(actual_background[0] - float(background)) > 0.005:
        raise AssertionError(f"The background is {actual_background[0]} instead of {background}")
