"""Robot Framework keywords which calculate the expected results of conversions from physical constants and formulas."""
import math
from datetime import datetime, timezone

import numpy as np

LIGHT_SPEED = 299792458.0
_BOLTZMANN = 1.380649e-23
_ARCSEC = math.radians(1 / 3600)

# --- intensity ---------------------------------------------------------------------------------------------------------------------

_PREFIXES = {"M": 1e6, "k": 1e3, "m": 1e-3, "u": 1e-6}


def _split_intensity_unit(unit):
    """Return the scale of the prefix, and the unit without it."""
    for base in ("Jy", "K"):
        prefix, found, rest = unit.partition(base)
        if found and (not prefix or prefix in _PREFIXES):
            return _PREFIXES.get(prefix, 1.0), base + rest
    raise ValueError(f"unknown unit {unit}")


def _jy_per_sr(unit, frequency, beam, pixel):
    if unit == "Jy/sr":
        return 1.0
    if unit == "Jy/arcsec^2":
        return 1 / _ARCSEC**2
    if unit == "Jy/pixel":
        return 1 / (pixel[0] * pixel[1] * _ARCSEC**2)
    if unit == "Jy/beam":
        return 4 * math.log(2) / (math.pi * beam[0] * beam[1] * _ARCSEC**2)
    if unit == "K":
        return 2 * _BOLTZMANN * frequency**2 / LIGHT_SPEED**2 / 1e-26
    raise ValueError(f"unknown unit {unit}")


def convert_intensity(value, unit, new_unit, frequency=None, beam=None, pixel=None):
    """Convert an intensity. The frequency is in Hz. The beam (FWHM) and the pixel are pairs of lengths in arcsec."""
    (scale, unit), (new_scale, new_unit) = _split_intensity_unit(unit), _split_intensity_unit(new_unit)
    ratio = _jy_per_sr(unit, frequency, beam, pixel) / _jy_per_sr(new_unit, frequency, beam, pixel) if unit != new_unit else 1
    return float(value) * scale / new_scale * ratio


def convert_intensities(values, unit, new_unit, frequencies, beams=None, pixel=None):
    """Convert the values of all channels. There is one beam for each channel, or a pair for all of them."""
    if beams and not isinstance(beams[0], (list, tuple)):
        beams = [beams] * len(values)
    return [convert_intensity(value, unit, new_unit, frequency, beam, pixel) for value, frequency, beam in zip(values, frequencies, beams or [None] * len(values))]


def get_flux_densities(sums, unit, new_unit, frequencies, beam, pixel):
    """Return the unit and the values of the flux density of a region from the sums of its pixels in all channels. It is in Jy with a prefix.
    For a temperature it is the integral over the area in arcsec^2."""
    prefix = new_unit.partition("K" if "K" in new_unit else "Jy")[0]
    integrand, new_unit = (f"{prefix}K", f"{prefix}K*arcsec^2") if "K" in new_unit else (f"{prefix}Jy/arcsec^2", f"{prefix}Jy")
    values = convert_intensities(sums, unit, integrand, frequencies, beam, pixel)
    return new_unit, [value * pixel[0] * pixel[1] for value in values]


# --- spectral axis -----------------------------------------------------------------------------------------------------------------

_LENGTHS = {"m": 1.0, "mm": 1e-3, "um": 1e-6, "nm": 1e-9, "Angstrom": 1e-10}
_FREQUENCIES = {"Hz": 1.0, "kHz": 1e3, "MHz": 1e6, "GHz": 1e9}
_SPEEDS = {"m/s": 1.0, "km/s": 1e3}


def _refractive_index(air_wavelength):
    """The formula of the FITS standard (Greisen et al. 2006, equation 65) for a wavelength in m."""
    microns = air_wavelength * 1e6
    return 1 + 1e-6 * (287.6155 + 1.62887 / microns**2 + 0.01360 / microns**4)


def get_frequency(value, kind, unit, rest_frequency=None):
    """Return the frequency in Hz of a "Frequency", "Radio velocity", "Optical velocity", "Vacuum wavelength" or "Air wavelength"."""
    if kind == "Frequency":
        return value * _FREQUENCIES[unit]
    if kind == "Radio velocity":
        return rest_frequency * (1 - value * _SPEEDS[unit] / LIGHT_SPEED)
    if kind == "Optical velocity":
        return rest_frequency / (1 + value * _SPEEDS[unit] / LIGHT_SPEED)
    wavelength = value * _LENGTHS[unit]
    if kind == "Air wavelength":
        wavelength *= _refractive_index(wavelength)
    elif kind != "Vacuum wavelength":
        raise ValueError(f"unknown spectral type {kind}")
    return LIGHT_SPEED / wavelength


def get_spectral_value(frequency, kind, unit, rest_frequency=None):
    """The inverse of `Get Frequency`. The unit of a wavelength can also be a square, such as "um^2"."""
    if kind == "Frequency":
        return frequency / _FREQUENCIES[unit]
    if kind == "Radio velocity":
        return LIGHT_SPEED * (1 - frequency / rest_frequency) / _SPEEDS[unit]
    if kind == "Optical velocity":
        return LIGHT_SPEED * (rest_frequency / frequency - 1) / _SPEEDS[unit]
    vacuum = wavelength = LIGHT_SPEED / frequency
    if kind == "Air wavelength":
        for _ in range(5):
            wavelength = vacuum / _refractive_index(wavelength)
    elif kind != "Vacuum wavelength":
        raise ValueError(f"unknown spectral type {kind}")
    base, is_square, _ = unit.partition("^2")
    return (wavelength / _LENGTHS[base]) ** (2 if is_square else 1)


def convert_spectral_values(values, kind, unit, new_kind, new_unit, rest_frequency=None, redshift=0):
    """Convert a list of values. With a redshift, the new ones are in the rest frame of the source."""
    frequencies = [get_frequency(float(value), kind, unit, rest_frequency) * (1 + float(redshift)) for value in values]
    return [get_spectral_value(frequency, new_kind, new_unit, rest_frequency) for frequency in frequencies]


# --- directions on the sky ---------------------------------------------------------------------------------------------------------


def _direction(longitude, latitude):
    longitude, latitude = math.radians(longitude), math.radians(latitude)
    return np.array([math.cos(latitude) * math.cos(longitude), math.cos(latitude) * math.sin(longitude), math.sin(latitude)])


def _rotation(axis, degrees):
    """The matrix that rotates the axes of the coordinates."""
    cos, sin = math.cos(math.radians(degrees)), math.sin(math.radians(degrees))
    return np.array({"x": [[1, 0, 0], [0, cos, sin], [0, -sin, cos]], "y": [[cos, 0, -sin], [0, 1, 0], [sin, 0, cos]], "z": [[cos, sin, 0], [-sin, cos, 0], [0, 0, 1]]}[axis])


# FK4 (B1950) to FK5 (J2000) for a source without proper motion in FK5, observed at the epoch B1950 (Murray 1989)
_FK4_TO_FK5 = np.array(
    [
        [0.9999256794956877, -0.0111814832204662, -0.0048590038153592],
        [0.0111814832391717, 0.9999374848933135, -0.0000271625947142],
        [0.0048590037723143, -0.0000271702937440, 0.9999881946023742],
    ]
)
# the E-terms of aberration, which are a part of FK4 coordinates
_E_TERMS = np.array([-1.62557e-6, -0.31919e-6, -0.13843e-6])
_OBLIQUITY = 23.4392911


def _to_fk5(system):
    """Return the matrix from the system to FK5 (J2000)."""
    if system in ("FK5", "ICRS"):
        # the two are the same within 0.03 arcsec
        return np.eye(3)
    if system == "FK4":
        return _FK4_TO_FK5
    if system == "Ecliptic":
        return _rotation("x", _OBLIQUITY).T
    if system == "Galactic":
        return (_rotation("z", 180 - 122.93192) @ _rotation("y", 90 - 27.12825) @ _rotation("z", 192.85948)).T
    if system.startswith("FK5 J"):
        # the precession of IAU 1976
        century = (float(system[5:]) - 2000) / 100
        zeta = (2306.2181 * century + 0.30188 * century**2 + 0.017998 * century**3) / 3600
        z = (2306.2181 * century + 1.09468 * century**2 + 0.018203 * century**3) / 3600
        theta = (2004.3109 * century - 0.42665 * century**2 - 0.041833 * century**3) / 3600
        return (_rotation("z", -z) @ _rotation("y", theta) @ _rotation("z", -zeta)).T
    raise ValueError(f"unknown system {system}")


def convert_sky_coordinates(longitude, latitude, system, new_system):
    """Convert coordinates in degrees between "ICRS", "FK5", "FK4" (B1950), "Galactic", "Ecliptic" (J2000) and "FK5 J2010"."""
    direction = _direction(float(longitude), float(latitude))
    if system == "FK4":
        direction = direction - _E_TERMS + (direction @ _E_TERMS) * direction
        direction /= np.linalg.norm(direction)
    direction = _to_fk5(new_system).T @ _to_fk5(system) @ direction
    if new_system == "FK4":
        mean = direction / np.linalg.norm(direction)
        direction = mean + _E_TERMS - (mean @ _E_TERMS) * mean
    x, y, z = direction / np.linalg.norm(direction)
    return math.degrees(math.atan2(y, x)) % 360, math.degrees(math.asin(z))


def parse_angle(text, unit):
    """Return degrees. The unit of a text with colons is "hour" or "degree"."""
    parts = [float(part) for part in str(text).lstrip("+-").split(":")]
    value = sum(part / 60**index for index, part in enumerate(parts))
    if len(parts) > 1 and unit == "hour":
        value *= 15
    return -value if str(text).startswith("-") else value


def format_sky_coordinates(longitude, latitude, system):
    """Return the texts that can be typed in CARTA: degrees for "Galactic" and "Ecliptic", else hours and degrees with minutes and seconds."""
    if system in ("Galactic", "Ecliptic"):
        return f"{longitude:.8f}", f"{latitude:.8f}"

    def sexagesimal(value, digits):
        seconds = round(abs(value) * 3600, digits)
        width = digits + 3
        return f"{'-' if value < 0 else ''}{int(seconds // 3600)}:{int(seconds // 60 % 60):02d}:{seconds % 60:0{width}.{digits}f}"

    return sexagesimal(longitude / 15, 6), sexagesimal(latitude, 5)


def sky_coordinates_should_be_close(longitude, latitude, expected, tolerance):
    """Compare texts such as "10:00:01.5" and "40:00:00", or "150.1" and "40.0", with a pair in degrees. The tolerance is in arcsec."""
    expected = _direction(*(float(value) for value in expected))
    actual = _direction(parse_angle(longitude, "hour"), parse_angle(latitude, "degree"))
    distance = 2 * math.asin(np.linalg.norm(actual - expected) / 2) / _ARCSEC
    if distance > float(tolerance):
        raise AssertionError(f"{longitude}, {latitude} is {distance:.3f} arcsec away from the expected position")


def get_pixel_at_sky_offset(longitude, latitude, center, pixel_center, scale, rotation=0):
    """Return the position in an image with a SIN projection. ``center`` are the coordinates in degrees of ``pixel_center``, ``scale`` is the
    size of a pixel in arcsec along x and y, and the north is ``rotation`` degrees from the y axis, clockwise."""
    longitude, latitude = float(longitude), float(latitude)
    offset, dec, dec0 = math.radians(longitude - center[0]), math.radians(latitude), math.radians(center[1])
    east = math.cos(dec) * math.sin(offset) / _ARCSEC
    north = (math.sin(dec) * math.cos(dec0) - math.cos(dec) * math.sin(dec0) * math.cos(offset)) / _ARCSEC
    angle = math.radians(float(rotation))
    x = -east * math.cos(angle) + north * math.sin(angle)
    y = east * math.sin(angle) + north * math.cos(angle)
    return pixel_center[0] + x / scale[0], pixel_center[1] + y / scale[1]


# --- motion of the observer --------------------------------------------------------------------------------------------------------


def _solar_velocity(system):
    """Return the velocity in m/s of the sun in FK5 axes, relative to the local standard of rest."""
    if system == "LSRK":
        # 20 km/s to RA 18h and Dec 30 deg (B1900), which is 18:03:50.29, +30:00:16.8 in J2000
        return 20e3 * _direction(270.95954, 30.00467)
    if system == "LSRD":
        return _to_fk5("Galactic") @ np.array([9e3, 12e3, 7e3])
    raise ValueError(f"unknown system {system}")


def _observer_velocity(date, site):
    """Return the velocity in m/s of the observer relative to the sun in FK5 axes, with an error of about 0.05 km/s. The orbit of the
    earth is the ellipse of Meeus (Astronomical Algorithms, chapter 25). The site is the position in m from the center of the earth."""
    time = datetime.fromisoformat(date).replace(tzinfo=timezone.utc)
    days = (time - datetime(2000, 1, 1, 12, tzinfo=timezone.utc)).total_seconds() / 86400
    century = days / 36525
    anomaly = math.radians(357.52911 + 35999.05029 * century)
    eccentricity = 0.016708634 - 0.000042037 * century
    center = 1.914602 * math.sin(anomaly) + 0.019993 * math.sin(2 * anomaly) + 0.000289 * math.sin(3 * anomaly)
    # relative to the equinox of J2000 instead of the date
    longitude = 280.46646 + 36000.76983 * century + center + 180 - 1.396971 * century
    perihelion = 102.93735 + 0.32256 * century
    speed = 2 * math.pi * 1.495978707e11 / (365.256363 * 86400) / math.sqrt(1 - eccentricity**2)
    orbit = speed * (_direction(longitude + 90, 0) + eccentricity * _direction(perihelion + 90, 0))
    sidereal = 280.46061837 + 360.98564736629 * days
    x, y, _ = site
    rotation = 7.292115e-5 * (_rotation("z", sidereal).T @ np.array([-y, x, 0]))
    return _to_fk5("Ecliptic") @ orbit + rotation


def convert_reference_frame(frequency, system, new_system, longitude, latitude, date=None, site=None):
    """Convert a frequency between "LSRK", "LSRD", "BARYCENT" and "TOPOCENT" for a direction in degrees. The barycenter of the solar
    system moves by less than 0.02 km/s relative to the sun, which is neglected."""
    direction = _direction(float(longitude), float(latitude))

    def speed(name):
        if name == "BARYCENT":
            return 0.0
        # the standard of rest moves opposite to the motion of the sun in it
        velocity = _observer_velocity(date, [float(value) for value in site]) if name == "TOPOCENT" else -_solar_velocity(name)
        return float(velocity @ direction)

    # an observer in a frame that moves to the source sees a higher frequency
    ratio = lambda name: math.sqrt((1 + speed(name) / LIGHT_SPEED) / (1 - speed(name) / LIGHT_SPEED))
    return float(frequency) * ratio(new_system) / ratio(system)


# --- time --------------------------------------------------------------------------------------------------------------------------


def get_modified_julian_date(date):
    """Return the MJD of an ISO date and time, in the same time scale."""
    return (datetime.fromisoformat(date) - datetime(1858, 11, 17)).total_seconds() / 86400


def times_should_be_close(labels, expected, seconds):
    """Compare labels such as "2020-06-15T12:00:00.123Z" with ISO times."""
    actual = [datetime.fromisoformat(label.rstrip("Z")) for label in labels]
    expected = [datetime.fromisoformat(time) for time in expected]
    if len(actual) != len(expected) or any(abs((a - b).total_seconds()) > float(seconds) for a, b in zip(actual, expected)):
        raise AssertionError(f"The times are {labels} instead of {[time.isoformat() for time in expected]}")
