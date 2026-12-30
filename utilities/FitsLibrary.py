"""Robot Framework keywords which compute expected values from the images on the disk."""
import gzip
import math
import os
import re
import struct
import urllib.parse
import urllib.request

import numpy as np
from robot.api import logger


def _read_header(file):
    """Return the cards of the primary header as text. The file is read up to the end of the header."""
    header = {}
    while "END" not in header:
        block = file.read(2880).decode("ascii")
        if len(block) < 2880:
            raise ValueError(f"{file.name} has no complete FITS header")
        for card in (block[start : start + 80] for start in range(0, 2880, 80)):
            header.setdefault(card[:8].strip(), card[10:].split("/")[0].strip())
    return header


def _open_fits(path):
    """Return the header and the primary image of a FITS file without reading all of it. The first axis of the array is the last one of
    the file."""
    with open(path, "rb") as file:
        header = _read_header(file)
        if header["BITPIX"] != "-32" or float(header.get("BSCALE", 1)) != 1 or float(header.get("BZERO", 0)) != 0:
            raise ValueError(f"{path} does not have 32-bit float pixels")
        shape = [int(header[f"NAXIS{axis}"]) for axis in range(int(header["NAXIS"]), 0, -1)]
        return header, np.memmap(file, dtype=">f4", mode="r", offset=file.tell(), shape=tuple(shape))


def get_values_in_image(path, expression):
    """Return the list of values that a numpy ``expression`` gives. It can use the pixels as ``image``, in the order of
    polarization (if there is one), channel, y and x, and numpy as ``np``. Example: ``image[15, 25, 10:41]`` is a part of
    the row 25 in the channel 15."""
    return np.asarray(eval(expression, {"image": _open_fits(path)[1], "np": np}), dtype=float).tolist()


def get_block_averages(path, size, *expressions):
    """Return the averages of numpy ``expressions`` in blocks of ``size`` x ``size`` pixels, as in `Get Values In Image`. Each item is the
    center x and y of a block, and one average for each expression. The blocks with a blank pixel are left out."""
    size, names = int(size), {"image": _open_fits(path)[1], "np": np}
    planes = [np.asarray(eval(expression, names), dtype=float) for expression in expressions]
    rows, columns = (length // size for length in planes[0].shape)
    blocks = [plane[: rows * size, : columns * size].reshape(rows, size, columns, size).mean(axis=(1, 3)) for plane in planes]
    return [
        (x * size + (size - 1) / 2, y * size + (size - 1) / 2, *(float(block[y, x]) for block in blocks))
        for y in range(rows)
        for x in range(columns)
        if all(np.isfinite(block[y, x]) for block in blocks)
    ]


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


def get_matched_channel(path, other_path, channel, spectral_type):
    """Return the channel of the cube ``other_path`` that is matched to the ``channel`` of the cube ``path``. Both have a frequency axis.

    With "Radio velocity" and "Optical velocity" the ratio of the frequency to the rest frequency is the same in both cubes. With
    "Frequency" and the wavelengths the frequency is the same. The first or the last channel is used outside the cube."""
    headers = []
    for name in (path, other_path):
        with open(name, "rb") as file:
            headers.append(_read_header(file))
    header, other = headers
    if not all("FREQ" in h["CTYPE3"] for h in headers):
        raise ValueError("both cubes need a frequency axis")
    last = int(other["NAXIS3"]) - 1
    if spectral_type == "Channel":
        return min(int(channel), last)
    frequency = float(header["CRVAL3"]) + float(header["CDELT3"]) * (int(channel) + 1 - float(header["CRPIX3"]))
    if spectral_type in ("Radio velocity", "Optical velocity"):
        frequency *= float(other["RESTFRQ"]) / float(header["RESTFRQ"])
    elif spectral_type not in ("Frequency", "Vacuum wavelength", "Air wavelength"):
        raise ValueError(f"unknown spectral type {spectral_type}")
    matched = (frequency - float(other["CRVAL3"])) / float(other["CDELT3"]) + float(other["CRPIX3"]) - 1
    if abs(matched % 1 - 0.5) < 0.02:
        raise ValueError(f"the matched channel {matched} is too close to the middle of two channels for a test")
    return int(min(max(round(matched), 0), last))


# the rotation from FK5 (J2000) to Galactic coordinates
_POLE_RA, _POLE_DEC, _POLE_LONGITUDE = np.radians([192.85948, 27.12825, 122.93192])


def _rotation(axis, angle):
    cos, sin = np.cos(angle), np.sin(angle)
    return np.array([[cos, sin, 0], [-sin, cos, 0], [0, 0, 1]] if axis == "z" else [[cos, 0, -sin], [0, 1, 0], [sin, 0, cos]])


_TO_GALACTIC = _rotation("z", np.pi - _POLE_LONGITUDE) @ _rotation("y", np.pi / 2 - _POLE_DEC) @ _rotation("z", _POLE_RA)


def _read_miriad_header(path):
    """Return the header of a MIRIAD image with the angles in degrees, as in a FITS file."""
    with open(os.path.join(path, "header"), "rb") as file:
        content = file.read()
    header, start = {}, 0
    while start < len(content):
        # the name and the size of the item, which starts with its type
        name, size = content[start : start + 12].split(b"\0")[0].decode(), content[start + 15]
        kind, value = struct.unpack(">i", content[start + 16 : start + 20])[0], content[start + 20 : start + 16 + size]
        # the types are 1: text, 2: integer, 4: float and 5: double, which starts after 4 empty bytes
        form = {2: ">i", 4: ">f", 5: ">4xd"}.get(kind)
        value = struct.unpack(form, value[: struct.calcsize(form)])[0] if form else value.decode("latin-1").strip()
        is_angle = name in ("crval1", "crval2", "cdelt1", "cdelt2", "bmaj", "bmin")
        header[name.upper()] = str(math.degrees(value) if is_angle else value)
        start += -(-(16 + size) // 16) * 16
    return header


def _get_header(path):
    """Return the header of the primary image of a FITS file, or the one of a MIRIAD image."""
    if os.path.isdir(path):
        return _read_miriad_header(path)
    with open(path, "rb") as file:
        return _read_header(file)


class _SkyImage:
    """The sky coordinates of an image with a SIN or TAN projection, and without rotation in the header."""

    def __init__(self, path):
        header = _get_header(path)
        get = lambda name, default=None: float(header.get(name, default))
        self.projection = header["CTYPE1"].strip("' ")[-3:]
        if self.projection not in ("SIN", "TAN") or any(get(name, 0) for name in ("PC1_2", "PC2_1", "PC01_02", "PC02_01", "CROTA2")):
            raise ValueError(f"the coordinates of {path} are not supported")
        self.is_galactic = "GLON" in header["CTYPE1"]
        self.pixel = np.array([get("CRPIX1"), get("CRPIX2")]) - 1
        self.width = np.radians([get("CDELT1"), get("CDELT2")])
        longitude, latitude = np.radians([get("CRVAL1"), get("CRVAL2")])
        # the axes in the tangent plane to the east and the north, and the one to the center
        self.axes = np.array(
            [
                [-np.sin(longitude), np.cos(longitude), 0],
                [-np.sin(latitude) * np.cos(longitude), -np.sin(latitude) * np.sin(longitude), np.cos(latitude)],
                [np.cos(latitude) * np.cos(longitude), np.cos(latitude) * np.sin(longitude), np.sin(latitude)],
            ]
        )

    def to_sky(self, x, y):
        east, north = (np.array([x, y]) - self.pixel) * self.width
        center = 1 if self.projection == "TAN" else np.sqrt(1 - east**2 - north**2)
        direction = np.array([east, north, center]) @ self.axes
        direction /= np.linalg.norm(direction)
        return direction @ _TO_GALACTIC if self.is_galactic else direction

    def to_pixel(self, direction):
        east, north, center = self.axes @ (_TO_GALACTIC @ direction if self.is_galactic else direction)
        if self.projection == "TAN":
            east, north = east / center, north / center
        return np.array([east, north]) / self.width + self.pixel


def get_matched_position(path, other_path, x, y):
    """Return the position in the image ``other_path`` at the same sky coordinates as the pixel ``x``, ``y`` of the image ``path``,
    then the length of a pixel of ``path`` in ``other_path``, and the angle of the x axis of ``path`` in degrees."""
    image, other = _SkyImage(path), _SkyImage(other_path)
    x, y = float(x), float(y)
    position = other.to_pixel(image.to_sky(x, y))
    step = (other.to_pixel(image.to_sky(x + 1, y)) - other.to_pixel(image.to_sky(x - 1, y))) / 2
    return float(position[0]), float(position[1]), float(np.hypot(*step)), float(np.degrees(np.arctan2(step[1], step[0])))


def get_position_at_coordinates(path, longitude, latitude):
    """Return the position in the image at the sky coordinates, which are in the coordinate system of the image. They are in degrees, or
    like "17:56:21.3" in hours and "-21:57:22" in degrees."""
    angles = []
    for text, unit in ((str(longitude), 15), (str(latitude), 1)):
        parts = [float(part) for part in text.lstrip("-").split(":")]
        value = sum(part / 60**index for index, part in enumerate(parts)) * (unit if len(parts) > 1 else 1)
        angles.append(math.radians(-value if text.startswith("-") else value))
    (longitude, latitude), image = angles, _SkyImage(path)
    direction = np.array([math.cos(latitude) * math.cos(longitude), math.cos(latitude) * math.sin(longitude), math.sin(latitude)])
    return tuple(float(value) for value in image.to_pixel(direction @ _TO_GALACTIC if image.is_galactic else direction))


def _to_native_sphere(projection, x, y):
    """Return the native longitude and latitude in degrees at the projected coordinates in degrees (Calabretta & Greisen 2002)."""
    if projection in ("TAN", "SIN", "ZEA", "ARC", "STG"):
        radius = math.radians(math.hypot(x, y))
        distance = {
            "TAN": lambda: math.atan(radius),
            "SIN": lambda: math.asin(radius),
            "ZEA": lambda: 2 * math.asin(radius / 2),
            "ARC": lambda: radius,
            "STG": lambda: 2 * math.atan(radius / 2),
        }[projection]()
        return math.degrees(math.atan2(x, -y)), 90 - math.degrees(distance)
    if projection == "CAR":
        return x, y
    if projection == "SFL":
        return x / math.cos(math.radians(y)), y
    if projection == "MOL":
        angle = math.asin(math.radians(y) / math.sqrt(2))
        return math.pi * x / (2 * math.sqrt(2) * math.cos(angle)), math.degrees(math.asin((2 * angle + math.sin(2 * angle)) / math.pi))
    if projection == "AIT":
        u, v = math.radians(x), math.radians(y)
        z = math.sqrt(1 - (u / 4) ** 2 - (v / 2) ** 2)
        return 2 * math.degrees(math.atan2(z * u / 2, 2 * z**2 - 1)), math.degrees(math.asin(v * z))
    if projection == "HPX":
        # HEALPix with H = 4 and K = 3
        if abs(y) <= 45:
            return x, math.degrees(math.asin(y / 67.5))
        sigma = 2 - abs(y) / 45
        center = -180 + (2 * math.floor((x + 180) / 90) + 1) * 45
        return center + (x - center) / sigma, math.copysign(math.degrees(math.asin(1 - sigma**2 / 3)), y)
    raise ValueError(f"the projection {projection} is not supported")


def _get_coordinates_in_any_projection(header, x, y):
    """The general version of ``_SkyImage.to_sky``, with a rotation in the header. It returns degrees."""
    get = lambda name, default: float(header.get(name, default))
    longitude, latitude = get("CRVAL1", 0), get("CRVAL2", 0)
    widths = get("CDELT1", 1), get("CDELT2", 1)
    if "CROTA2" in header:
        cos, sin = math.cos(math.radians(get("CROTA2", 0))), math.sin(math.radians(get("CROTA2", 0)))
        matrix = [[cos, -sin * widths[1] / widths[0]], [sin * widths[0] / widths[1], cos]]
    else:
        matrix = [[get("PC1_1", 1), get("PC1_2", 0)], [get("PC2_1", 0), get("PC2_2", 1)]]
    x, y = np.array(matrix) @ [float(x) + 1 - get("CRPIX1", 1), float(y) + 1 - get("CRPIX2", 1)] * widths
    projection = header["CTYPE1"].strip("' ")[-3:]
    if projection == "NCP":
        # the projection of an east-west interferometer
        u, v, center = math.radians(x), math.radians(y), math.radians(latitude)
        offset = math.atan2(u, math.cos(center) - v * math.sin(center))
        new_latitude = math.copysign(math.acos((math.cos(center) - v * math.sin(center)) / math.cos(offset)), center)
        return (longitude + math.degrees(offset)) % 360, math.degrees(new_latitude)
    phi, theta = _to_native_sphere(projection, x, y)
    # the coordinates of the native pole, and its native longitude, with the defaults of LONPOLE and LATPOLE
    if projection in ("TAN", "SIN", "ZEA", "ARC", "STG"):
        pole_longitude, pole_latitude, pole_phi = longitude, latitude, 0 if latitude >= 90 else 180
    elif latitude >= 0:
        pole_longitude, pole_latitude, pole_phi = longitude + 180, 90 - latitude, 0
    else:
        pole_longitude, pole_latitude, pole_phi = longitude, 90 + latitude, 180
    phi, theta, pole = math.radians(phi - pole_phi), math.radians(theta), math.radians(pole_latitude)
    new_latitude = math.asin(max(-1, min(1, math.sin(theta) * math.sin(pole) + math.cos(theta) * math.cos(pole) * math.cos(phi))))
    offset = math.atan2(-math.cos(theta) * math.sin(phi), math.sin(theta) * math.cos(pole) - math.cos(theta) * math.sin(pole) * math.cos(phi))
    return (pole_longitude + math.degrees(offset)) % 360, math.degrees(new_latitude)


def get_coordinates_at_position(path, x, y):
    """Return the longitude and the latitude in degrees at a position, in the coordinate system of the image. The projection can also be ZEA,
    ARC, STG, NCP, CAR, SFL, MOL, AIT or HPX."""
    header = _get_header(path)
    if header["CTYPE1"].strip("' ")[-3:] not in ("SIN", "TAN") or any(float(header.get(name, 0)) for name in ("PC1_2", "PC2_1", "CROTA2")):
        return _get_coordinates_in_any_projection(header, x, y)
    image = _SkyImage(path)
    direction = image.to_sky(float(x), float(y))
    x, y, z = _TO_GALACTIC @ direction if image.is_galactic else direction
    return math.degrees(math.atan2(y, x)) % 360, math.degrees(math.asin(z))


# the data types of FITS files for BITPIX
_TYPES = {8: "u1", 16: ">i2", 32: ">i4", 64: ">i8", -32: ">f4", -64: ">f8"}


def _read_hdu(path, hdu):
    """Return the pixels of an HDU without scaling them. The file can be compressed with gzip."""
    with gzip.open(path) if str(path).endswith(".gz") else open(path, "rb") as file:
        for index in range(int(hdu) + 1):
            header = _read_header(file)
            shape = [int(header[f"NAXIS{axis}"]) for axis in range(int(header["NAXIS"]), 0, -1)]
            kind = np.dtype(_TYPES[int(header["BITPIX"])])
            size = kind.itemsize * int(header.get("GCOUNT", 1)) * (int(header.get("PCOUNT", 0)) + math.prod(shape)) if shape else 0
            if index < int(hdu):
                file.seek(-(-size // 2880) * 2880, 1)
        if float(header.get("BSCALE", 1)) != 1 or float(header.get("BZERO", 0)) != 0:
            raise ValueError(f"The pixels of {path} are scaled")
        if str(path).endswith(".gz"):
            return np.frombuffer(file.read(size), dtype=kind).reshape(shape)
        return np.memmap(file, dtype=kind, mode="r", offset=file.tell(), shape=tuple(shape))


def _read_casa_array(path, is_mask=False):
    """Return the array of a CASA table with one array in tiles, such as the pixels of an image or its mask. The first axis is the last
    one of the image. The file "table.f0" has the shapes of the array and of a tile, and "table.f0_TSM0" has the tiles."""
    with open(os.path.join(path, "table.f0"), "rb") as file:
        description = file.read()
    if b"TiledCellStMan" not in description:
        raise ValueError(f"{path} does not have the pixels in tiles")
    shapes = []
    for match in re.finditer(rb"\0\0\0\x09IPosition\0\0\0\x01", description):
        (length,) = struct.unpack_from(">i", description, match.end())
        shapes.append(struct.unpack_from(f">{length}i", description, match.end() + 4))
    shape, tile = shapes[-2:]
    is_big_endian = description[description.index(b"TiledStMan\0\0\0\x02") + 14]
    size = math.prod(tile)
    tiles = np.fromfile(os.path.join(path, "table.f0_TSM0"), dtype="u1" if is_mask else (">f4" if is_big_endian else "<f4"))
    if is_mask:
        # each tile starts with a new byte
        tiles = np.unpackbits(tiles.reshape(-1, -(-size // 8)), axis=1, bitorder="little")[:, :size].astype(bool)
    numbers = [-(-length // width) for length, width in zip(shape, tile)]
    # the first axis of the image changes first in the file, for the tiles and for the pixels in a tile
    grid = tiles.reshape(*numbers[::-1], *tile[::-1])
    n_axes = len(shape)
    array = grid.transpose([axis for pair in zip(range(n_axes), range(n_axes, 2 * n_axes)) for axis in pair])
    array = array.reshape([number * width for number, width in zip(numbers[::-1], tile[::-1])])
    return array[tuple(slice(length) for length in shape[::-1])]


def _read_casa_image(path):
    """Return the pixels of a CASA image. The ones outside of the mask are NaN."""
    pixels, mask = _read_casa_array(path), os.path.join(path, "mask0")
    return np.where(_read_casa_array(mask, is_mask=True), pixels, np.nan) if os.path.isdir(mask) else pixels


def get_values_at_positions(positions, expression, **files):
    """Return the values of a numpy ``expression`` at a list of positions x and y. The expression gives a two-dimensional image. It can
    use each file by its name, without the axes that have only one pixel, and numpy as ``np``. A file is a FITS file or a CASA image. The
    number of an HDU can follow the path. Example: ``a[5] + b`` with ``a=/path/cube.fits`` and ``b=/path/image.fits[1]``."""
    plane = _calculate_plane(expression, files)
    return [float(plane[int(y), int(x)]) for x, y in positions]


def _calculate_plane(expression, files):
    images = {}
    for name, path in files.items():
        path, _, hdu = path.partition("[")
        images[name] = (_read_casa_image(path) if os.path.isdir(path) else _read_hdu(path, hdu.rstrip("]") or 0)).squeeze()
    with np.errstate(all="ignore"):
        plane = eval(expression, {"np": np, **images})
    if np.ndim(plane) != 2:
        raise ValueError(f"{expression} has {np.ndim(plane)} axes instead of 2")
    return plane


def get_statistics_of_pixels(expression, unit, flux_factor=None, flux_unit="Jy", **files):
    """Return the statistics of a two-dimensional image or a part of it as the arguments of "Statistics Should Be". The numpy ``expression``
    and the ``files`` are the ones of `Get Values At Positions`. Blank pixels are left out. The flux density is only in the list if there is a
    ``flux_factor``, which is the ratio of the flux density to the sum."""
    pixels = np.asarray(_calculate_plane(expression, files), dtype=float)
    pixels = pixels[np.isfinite(pixels)]
    values = {"Sum": pixels.sum(), "Mean": pixels.mean(), "StdDev": pixels.std(ddof=1), "Min": pixels.min(), "Max": pixels.max()}
    texts = [f"NumPixels={pixels.size} pixel(s)"] + [f"{name}={value:.12e} {unit}" for name, value in values.items()]
    if flux_factor is not None:
        texts.append(f"FluxDensity={values['Sum'] * float(flux_factor):.12e} {flux_unit}")
    return texts


def numbers_should_be_close(actual, expected, tolerance=1e-5):
    """Compare two lists of numbers with a relative tolerance. NaN only matches NaN."""
    actual, expected = np.asarray(actual, dtype=float), np.asarray(expected, dtype=float)
    if actual.shape != expected.shape or not np.isclose(actual, expected, rtol=float(tolerance), atol=0, equal_nan=True).all():
        raise AssertionError(f"The values are {actual.tolist()} instead of {expected.tolist()}")


def create_fits_file(path, bitpix, expression, *shape, **header):
    """Create a FITS file from a numpy ``expression``. It can use the pixel indices ``x`` and ``y`` of the first two axes. The shape is
    in the order of the FITS axes. BSCALE and BZERO are only written in the header. HISTORY is a list of lines."""
    shape = [int(size) for size in shape]
    indices = np.indices(shape[::-1])
    names = {"np": np, "x": indices[-1], "y": indices[-2] if len(shape) > 1 else 0}
    pixels = np.broadcast_to(eval(expression, names), shape[::-1]).astype(_TYPES[int(bitpix)])
    history = "".join(f"{f'HISTORY {line}':80}" for line in header.pop("HISTORY", []))
    cards = {"SIMPLE": "T", "BITPIX": bitpix, "NAXIS": len(shape), **{f"NAXIS{i}": size for i, size in enumerate(shape, 1)}, **header}
    _write_fits(path, pixels, cards, history)


def _write_fits(path, pixels, cards, history=""):
    # a text starts in the column 11. The backend does not find the sky axes if there are spaces in front of it
    fields = {key: str(value) if str(value).startswith("'") else f"{value:>20}" for key, value in cards.items()}
    text = "".join(f"{f'{key:8}= {value}':80}" for key, value in fields.items()) + history + f"{'END':80}"
    with open(path, "wb") as file:
        file.write(text.ljust(-(-len(text) // 2880) * 2880).encode("ascii"))
        file.write(pixels.tobytes())
        file.write(bytes(-pixels.nbytes % 2880))


def create_sub_band_image(path, cube, first, last):
    """Average the channels from ``first`` to ``last`` of Stokes I. The axes of the ``cube`` are x, y, polarization and frequency. Blank channels
    are left out, and the image has the mean frequency of the others. Return this frequency in Hz."""
    header, image = _open_fits(cube)
    channels = np.arange(int(first), int(last) + 1)
    planes = np.asarray(image[channels, 0], dtype=float)
    is_used = np.isfinite(planes).any(axis=(1, 2))
    frequency = float(header["CRVAL4"]) + float(header["CDELT4"]) * float((channels[is_used] + 1 - float(header["CRPIX4"])).mean())
    pixels = planes[is_used].mean(axis=0)[None].astype(">f4")
    cards = {"SIMPLE": "T", "BITPIX": -32, "NAXIS": 3, "NAXIS1": pixels.shape[2], "NAXIS2": pixels.shape[1], "NAXIS3": 1}
    cards.update({name: header[name] for name in ("BUNIT", "RADESYS", "SPECSYS", "RESTFRQ", "LONPOLE", "LATPOLE")})
    cards.update({f"{name}{axis}": header[f"{name}{axis}"] for name in ("CTYPE", "CRVAL", "CRPIX", "CDELT", "CUNIT") for axis in (1, 2)})
    cards.update({"CTYPE3": "'FREQ    '", "CRVAL3": f"{frequency:.12g}", "CRPIX3": 1.0, "CDELT3": header["CDELT4"], "CUNIT3": "'Hz      '"})
    _write_fits(path, pixels, cards)
    return frequency


def append_beam_table(path, beams):
    """Append the table "BEAMS" to a FITS file. ``beams`` has a list of (major axis, minor axis, position angle) in arcsec and degrees for each
    polarization, with one beam for each channel. The header of the file needs ``CASAMBM=T``."""
    rows = [(*beam, channel, pol) for pol, channels in enumerate(beams) for channel, beam in enumerate(channels)]
    table = np.array(rows, dtype=[("BMAJ", ">f4"), ("BMIN", ">f4"), ("BPA", ">f4"), ("CHAN", ">i4"), ("POL", ">i4")])
    cards = {"XTENSION": "'BINTABLE'", "BITPIX": 8, "NAXIS": 2, "NAXIS1": table.itemsize, "NAXIS2": len(table), "PCOUNT": 0, "GCOUNT": 1, "TFIELDS": 5}
    for index, (name, form, unit) in enumerate((("BMAJ", "1E", "arcsec"), ("BMIN", "1E", "arcsec"), ("BPA", "1E", "deg"), ("CHAN", "1J", ""), ("POL", "1J", "")), 1):
        cards.update({f"TTYPE{index}": f"'{name:8}'", f"TFORM{index}": f"'{form:8}'"})
        if unit:
            cards[f"TUNIT{index}"] = f"'{unit:8}'"
    cards.update({"EXTNAME": "'BEAMS   '", "NCHAN": len(beams[0]), "NPOL": len(beams)})
    text = "".join(f"{f'{key:8}= {value if isinstance(value, str) else str(value).rjust(20)}':80}" for key, value in cards.items()) + f"{'END':80}"
    with open(path, "ab") as file:
        file.write(text.ljust(-(-len(text) // 2880) * 2880).encode("ascii"))
        file.write(table.tobytes().ljust(-(-table.nbytes // 2880) * 2880, bytes(1)))


def download_hips_image(path, **parameters):
    """Get an image directly from the service that CARTA uses. Return whether the service answers."""
    url = "https://alasky.cds.unistra.fr/hips-image-services/hips2fits?" + urllib.parse.urlencode({**parameters, "format": "fits"})
    try:
        with urllib.request.urlopen(url, timeout=20) as response, open(path, "wb") as file:
            file.write(response.read())
    except OSError as error:
        logger.info(f"The HiPS service does not answer: {error}")
        return False
    return True


def get_clip_levels_of_image(path, *percentiles):
    """Return the percentiles of the pixels, and the width of a bin of the histogram that CARTA uses to calculate them."""
    pixels = _read_hdu(path, 0)
    bins = max(2, math.isqrt(pixels.size))
    pixels = pixels[np.isfinite(pixels)]
    return np.percentile(pixels, [float(value) for value in percentiles]).tolist(), float((pixels.max() - pixels.min()) / bins)
