"""Robot Framework keywords which check the results of the image fitting dialog."""
import math
import os
import re

import numpy as np
from scipy.optimize import least_squares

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


def fit_should_be(text, path, components, background=0, x_size=0.5, y_size=0.5, beam=32, tolerance=0.03, distance=0.2):
    """Compare the results with the components of the image. The order can be different. The sizes of a pixel are in arcsec. If there are
    no sky coordinates, ``x_size`` and ``y_size`` are 1. The ``beam`` is the product of its axes in pixels, 0 if the
    unit is Jy/pixel, or None if there is no flux. The amplitude, the sizes and the flux can be wrong by the relative ``tolerance``, and the
    center by the ``distance`` in pixels. The default values are for an image with noise.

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
        is_close = np.isclose(values[2:5] + values[6:], truth[2:5] + truth[6:], rtol=float(tolerance), atol=0).all()
        if not is_close or max(abs(values[0] - truth[0]), abs(values[1] - truth[1])) > float(distance) or turn > 2:
            names = "(x, y, amplitude, major axis, minor axis, angle, flux)"
            raise AssertionError(f"The component is {np.round(values, 4).tolist()} instead of {np.round(truth, 4).tolist()} {names}")
    if abs(actual_background[0] - float(background)) > 0.005:
        raise AssertionError(f"The background is {actual_background[0]} instead of {background}")


_NAMES = ("x", "y", "amplitude", "major", "minor", "angle")


def get_logged_results(log):
    """Return the parameters of the components in the tab with the full log, with the center and the axes in pixels. A parameter has a value
    and its uncertainty, which is None if the value is fixed."""
    components, name = [], ""
    # the start values that CARTA generated are in front of the result
    for line in log[max(log.find("Gaussian fitting with"), 0) :].splitlines():
        if line.startswith("Component #"):
            components.append({})
        match = re.match(r"\s*(.*?)\s*= (\S+)(?: \(\w+\))?(?: ± (\S+))?(?: \((.*?)\))?(?: \(fixed\))?$", line)
        if match and components:
            # the line with the pixels follows the one with the world coordinates, and has no name
            name = match[1] or name
            if name != "Background":
                components[-1][name] = match[2], None if match[3] is None else float(match[3])
    if not components or "P.A." not in components[-1]:
        raise AssertionError(f"There is no fitting result: {log}")
    labels = ("Center X", "Center Y", "Amplitude", "FWHM Major Axis", "FWHM Minor Axis", "P.A.")
    return [[(float(component[label][0]), component[label][1]) for label in labels] for component in components]


def _model(parameters, x, y):
    image = 0
    for center_x, center_y, amplitude, major, minor, angle in np.reshape(parameters, (-1, 6)):
        cos, sin = np.cos(np.radians(angle)), np.sin(np.radians(angle))
        along, across = (y - center_y) * cos - (x - center_x) * sin, (x - center_x) * cos + (y - center_y) * sin
        image = image + amplitude * np.exp(-4 * np.log(2) * ((along / major) ** 2 + (across / minor) ** 2))
    return image


def _get_pixels(path, box):
    """Return x, y and the value of each pixel that is not blank. ``box`` has the center, the width, the height and the angle of a
    rectangle."""
    if os.path.isdir(path):
        header = FitsLibrary._get_header(path)
        shape = int(header["NAXIS2"]), int(header["NAXIS1"])
        image = np.fromfile(os.path.join(path, "image"), ">f4", math.prod(shape), offset=4).reshape(shape)
    else:
        image = FitsLibrary._read_hdu(path, 0).squeeze()
    y, x = np.indices(image.shape)
    is_used = np.isfinite(image)
    if box:
        center_x, center_y, width, height, angle = map(float, box)
        cos, sin = math.cos(math.radians(angle)), math.sin(math.radians(angle))
        is_used &= abs((x - center_x) * cos + (y - center_y) * sin) <= width / 2
        is_used &= abs((y - center_y) * cos - (x - center_x) * sin) <= height / 2
    return x[is_used], y[is_used], image[is_used].astype(float)


def _get_uncertainties(component, noise, beam):
    """Return the uncertainties of a component from Condon (1997, PASP 109, 166). ``beam`` is the geometric mean of the axes of the beam in
    pixels, or 0 if there is no beam."""
    _, _, amplitude, major, minor, angle = component
    major, minor = abs(major), abs(minor)
    if major < minor:
        # the same Gaussian with the major axis first
        *center, of_amplitude, of_minor, of_major, of_angle = _get_uncertainties([0, 0, amplitude, minor, major, angle + 90], noise, beam)
        return [*center, of_amplitude, of_major, of_minor, of_angle]
    if beam:

        def get_ratio(power_major, power_minor):
            factors = (1 + (beam / major) ** 2) ** power_major * (1 + (beam / minor) ** 2) ** power_minor
            return math.sqrt(2 / (major * minor / (4 * beam**2) * factors)) * noise / amplitude

        of_amplitude, of_major, of_minor = get_ratio(1.5, 1.5), get_ratio(2.5, 0.5), get_ratio(0.5, 2.5)
    else:
        of_amplitude = of_major = of_minor = math.sqrt(2 * 8 * math.log(2) / (math.pi * major * minor)) * noise / amplitude
    along, across = (size * ratio / math.sqrt(8 * math.log(2)) for size, ratio in ((major, of_major), (minor, of_minor)))
    cos, sin = math.cos(math.radians(angle)), math.sin(math.radians(angle))
    of_angle = math.degrees(math.sqrt(2) * of_minor * major * minor / abs(major**2 - minor**2)) if major != minor else math.inf
    center = math.hypot(along * sin, across * cos), math.hypot(along * cos, across * sin)
    return [abs(value) for value in (*center, amplitude * of_amplitude, major * of_major, minor * of_minor, of_angle)]


def fit_should_be_least_squares(log, path, start, fixed=None, box=None, is_generated=False):
    """Fit the same pixels with SciPy, and compare the result with the text in the tab with the full log.

    ``start`` has the start values of each component: x and y of the center in pixels, the amplitude, the FWHM of the major and the minor
    axis in pixels, and the position angle. ``fixed`` has the names of the parameters that are fixed for each component, such as
    ``[["x", "y"], []]``. ``box`` is a list with the center, the width, the height and the angle of a rectangle for a part of the image.
    ``is_generated`` is for start values that CARTA generated, so ``start`` only has similar values, and the order can be different.

    The sum of the squared residuals, in units of the noise, has to be less than 0.1 above the one of SciPy. It would be 1 if a value
    were wrong by its uncertainty. The uncertainties are the ones from Condon (1997), with the noise from the median absolute deviation of the
    pixels, as in CARTA."""
    results = get_logged_results(log)
    start = np.array(start, dtype=float)
    fixed = [list(names) for names in fixed or [[]] * len(start)]
    if len(results) != len(start):
        raise AssertionError(f"There are {len(results)} components instead of {len(start)}: {log}")
    x, y, values = _get_pixels(path, box)
    is_free = np.array([name not in names for names in fixed for name in _NAMES])

    def get_residuals(free_parameters):
        parameters = start.ravel().copy()
        parameters[is_free] = free_parameters
        return _model(parameters, x, y) - values

    scale = np.tile([1, 1, abs(start[:, 2]).max(), 10, 10, 30], len(start))[is_free]
    fit = least_squares(get_residuals, start.ravel()[is_free], method="lm", x_scale=scale, xtol=1e-12, ftol=1e-12, gtol=1e-12)
    best, degrees_of_freedom = 2 * fit.cost, len(values) - is_free.sum()
    actual = float(((_model([value for component in results for value, _ in component], x, y) - values) ** 2).sum())
    noise = 1.482602218505602 * np.median(abs(values - np.median(values)))
    difference = (actual - best) / max(best / degrees_of_freedom, noise**2)
    problems = []
    if not difference < 0.1:
        problems.append(f"the squared residuals are {difference:.3g} times the squared noise above the least ones, which are at {np.round(fit.x, 4).tolist()}")

    header = FitsLibrary._get_header(path)
    beam = math.sqrt(float(header["BMAJ"]) * float(header["BMIN"]) / abs(float(header["CDELT1"]) * float(header["CDELT2"]))) if "BMAJ" in header else 0
    for index, (component, start_values, names) in enumerate(zip(results, start, fixed), 1):
        for name, (value, error), start_value in zip(_NAMES, component, start_values):
            if (error is None) != (name in names):
                problems.append(f"{name} of component {index} is {'fixed' if error is None else 'not fixed'}")
            if name in names and not math.isclose(value, start_value, rel_tol=1e-9, abs_tol=1e-9):
                problems.append(f"{name} of component {index} is {value} instead of {start_value}")
        for name, (_, error), expected in zip(_NAMES, component, _get_uncertainties([value for value, _ in component], noise, beam)):
            # the angle of a circle has no meaning
            is_circle = math.isclose(abs(component[3][0]), abs(component[4][0]), rel_tol=1e-6)
            if error is not None and not (name == "angle" and is_circle) and not math.isclose(error, expected, rel_tol=1e-3):
                problems.append(f"the uncertainty of {name} of component {index} is {error:.6g} instead of {expected:.6g}")

    # the sums of the squared residuals before and after the fit
    logged = {name: float(value) for name, value in re.findall(r"^(initial cost|final cost|residual variance) *= (\S+)$", log, re.M)}
    initial = float((get_residuals(start.ravel()[is_free]) ** 2).sum())
    for name, expected in (("initial cost", initial), ("final cost", actual), ("residual variance", actual / degrees_of_freedom)):
        if not (is_generated and name == "initial cost") and not math.isclose(logged[name], expected, rel_tol=1e-4, abs_tol=1e-9 * initial):
            problems.append(f"the {name} is {logged[name]} instead of {expected}")
    if problems:
        raise AssertionError("The result is not the one of a fit with SciPy: " + "; ".join(problems))


def uncertainties_should_be_realistic(log, path, components, noise):
    """Compare the result with the ``components`` in an image that has independent pixels with this ``noise`` and no beam. The uncertainties have to
    be the ones from the covariance matrix within 10 percent, and the values cannot be wrong by more than 4 times the uncertainty."""
    x, y, _ = _get_pixels(path, None)
    truth = np.array(components, dtype=float).ravel()
    steps = np.diag(np.tile([0.01, 0.01, 0.001, 0.01, 0.01, 0.01], len(components)))
    slopes = [(_model(truth + step, x, y) - _model(truth - step, x, y)) / (2 * step.max()) for step in steps]
    expected = float(noise) * np.sqrt(np.diag(np.linalg.inv(np.array(slopes) @ np.array(slopes).T)))
    values, errors = np.array([value for component in get_logged_results(log) for value in component]).T
    problems = []
    for index, name in enumerate(_NAMES * len(components)):
        difference = values[index] - truth[index]
        difference = (difference + 90) % 180 - 90 if name == "angle" else difference
        if abs(difference) > 4 * expected[index] or not math.isclose(errors[index], expected[index], rel_tol=0.1):
            problems.append(f"{name} is {values[index]:.5g} ± {errors[index]:.3g} instead of {truth[index]:.5g} ± {expected[index]:.3g}")
    if problems:
        raise AssertionError("; ".join(problems))


def spectral_lines_should_be_least_squares(components, x, path, pixel_x, pixel_y, start, has_fixed_centers=False):
    """Fit Gaussian lines to the spectrum of a pixel with SciPy, and compare the values and the uncertainties with the ``components``.

    Each component is a dictionary with the names in the tab with the result, such as "FWHM" and "FWHM Error". ``x`` has the spectral value of
    each channel. ``start`` has the center, the amplitude and the FWHM of each line, in the order of the components."""
    x, start = np.array(x, dtype=float), np.array(start, dtype=float)
    spectrum = FitsLibrary._read_hdu(path, 0).squeeze()[:, int(pixel_y), int(pixel_x)].astype(float)
    is_free = np.tile([not has_fixed_centers, True, True], len(start))

    def get_residuals(free_parameters):
        parameters = start.ravel().copy()
        parameters[is_free] = free_parameters
        return sum(peak * np.exp(-4 * np.log(2) * ((x - center) / fwhm) ** 2) for center, peak, fwhm in parameters.reshape(-1, 3)) - spectrum

    scale = np.tile([1, abs(start[:, 1]).max(), 1], len(start))[is_free]
    fit = least_squares(get_residuals, start.ravel()[is_free], x_scale=scale, xtol=1e-12, ftol=1e-12, gtol=1e-12)
    parameters, covariance = start.ravel().copy(), np.zeros((start.size, start.size))
    parameters[is_free] = fit.x
    covariance[np.ix_(is_free, is_free)] = np.linalg.inv(fit.jac.T @ fit.jac) * 2 * fit.cost / (len(x) - is_free.sum())
    if len(components) != len(start):
        raise AssertionError(f"There are {len(components)} lines instead of {len(start)}")
    problems = []
    for index, (component, (center, peak, fwhm)) in enumerate(zip(components, parameters.reshape(-1, 3))):
        errors = covariance[3 * index : 3 * index + 3, 3 * index : 3 * index + 3]
        area = math.sqrt(math.pi / (4 * math.log(2)))
        slopes = np.array([0, area * fwhm, area * peak])
        expected = {"Center": center, "Amplitude": peak, "FWHM": fwhm, "Integral": area * peak * fwhm}
        expected.update({"Amplitude Error": math.sqrt(errors[1, 1]), "FWHM Error": math.sqrt(errors[2, 2]), "Integral Error": math.sqrt(slopes @ errors @ slopes)})
        if not has_fixed_centers:
            expected["Center Error"] = math.sqrt(errors[0, 0])
        elif "Center Error" in component:
            problems.append(f"the center of line {index + 1} is not fixed")
        for name, value in expected.items():
            # the fit of CARTA can stop a bit earlier. The values are shown with six decimals
            actual, uncertainty = component.get(name, math.nan), value if "Error" in name else expected.get(f"{name} Error", 0)
            if not abs(actual - value) <= 0.01 * uncertainty + 2e-6:
                problems.append(f"the {name} of line {index + 1} is {actual} instead of {value:.6f}")
    if problems:
        raise AssertionError("The result is not the one of a fit with SciPy: " + "; ".join(problems))
