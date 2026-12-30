"""Robot Framework keywords for catalog files with known positions and values."""
import math
from xml.etree import ElementTree
from xml.sax.saxutils import escape, quoteattr

import numpy as np

from ConversionLibrary import convert_sky_coordinates
from FitsLibrary import get_coordinates_at_position

_FITS_TYPES = {"double": ("D", ">f8"), "float": ("E", ">f4"), "long": ("K", ">i8"), "int": ("J", ">i4"), "short": ("I", ">i2")}


def _split_field(field):
    """Return the name, the data type and the unit of a field such as "flux float mJy". The unit is optional."""
    name, kind, *unit = field.split(" ")
    return name, kind, unit[0] if unit else ""


def get_votable(fields, rows, system="ICRS", name="table"):
    """Return the text of a VOTable. Each field is "name type unit", with the data types of VOTable. No system is written if it is empty."""
    lines = ['<?xml version="1.0"?>', '<VOTABLE version="1.3" xmlns="http://www.ivoa.net/xml/VOTable/v1.3">', '<RESOURCE ID="r" name="test">']
    if system:
        lines.append(f'<COOSYS ID="system" system="{system}"/>')
    lines.append(f"<TABLE name={quoteattr(name)}><DESCRIPTION>Description of {escape(name)}</DESCRIPTION>")
    for field in fields:
        column, kind, unit = _split_field(field)
        size = ' arraysize="*"' if kind == "char" else ""
        lines.append(f"<FIELD name={quoteattr(column)} datatype={quoteattr(kind)}{size} unit={quoteattr(unit)}>")
        lines.append(f"<DESCRIPTION>Description of {escape(column)}</DESCRIPTION></FIELD>")
    lines.append("<DATA><TABLEDATA>")
    lines += ["<TR>" + "".join(f"<TD>{escape(str(value))}</TD>" for value in row) + "</TR>" for row in rows]
    lines.append("</TABLEDATA></DATA></TABLE></RESOURCE></VOTABLE>")
    return "\n".join(lines)


def create_votable(path, fields, rows, system="ICRS"):
    """Write the VOTable of "Get Votable" to a file."""
    with open(path, "w", encoding="utf-8") as file:
        file.write(get_votable(fields, rows, system))


def read_votable(path, *names):
    """Return a list with the numbers in the columns with these ``names`` for each row of a VOTable."""
    rows, fields = [], []
    for _, element in ElementTree.iterparse(path):
        tag = element.tag.rpartition("}")[2]
        if tag == "FIELD":
            fields.append(element.get("name"))
        elif tag == "TR":
            rows.append([float(element[fields.index(name)].text) for name in names])
            element.clear()
    return rows


def create_fits_table(path, fields, rows):
    """Create a FITS file with a binary table. The fields are as in "Get Votable"."""
    columns, cards = [], {}
    for index, field in enumerate(fields, 1):
        name, kind, unit = _split_field(field)
        if kind == "char":
            width = max(len(row[index - 1]) for row in rows)
            form, dtype = f"{width}A", f"S{width}"
        else:
            form, dtype = _FITS_TYPES[kind]
        columns.append((f"column{index}", dtype))
        cards |= {f"TTYPE{index}": f"'{name:8}'", f"TFORM{index}": f"'{form:8}'"}
        if unit:
            cards[f"TUNIT{index}"] = f"'{unit:8}'"
    table = np.array([tuple(row) for row in rows], dtype=columns)
    primary = {"SIMPLE": "T", "BITPIX": 8, "NAXIS": 0, "EXTEND": "T"}
    extension = {"XTENSION": "'BINTABLE'", "BITPIX": 8, "NAXIS": 2, "NAXIS1": table.itemsize, "NAXIS2": len(rows), "PCOUNT": 0, "GCOUNT": 1}
    extension |= {"TFIELDS": len(fields), **cards}
    with open(path, "wb") as file:
        for header in (primary, extension):
            texts = {key: value if str(value).startswith("'") else f"{value:>20}" for key, value in header.items()}
            text = "".join(f"{f'{key:8}= {value}':80}" for key, value in texts.items()) + f"{'END':80}"
            file.write(text.ljust(-(-len(text) // 2880) * 2880).encode("ascii"))
        file.write(table.tobytes())
        file.write(bytes(-table.nbytes % 2880))


def get_sky_positions(image, positions, system="ICRS"):
    """Return the longitudes and latitudes in degrees of a list of pixel positions in an ICRS image. The system is one of
    "Convert Sky Coordinates"."""
    return [convert_sky_coordinates(*get_coordinates_at_position(image, x, y), "ICRS", system) for x, y in positions]


def format_angle(degrees, style):
    """Return an angle as a text. The style "h:m:s", "hms" or "h m s" gives hours, and "d:m:s", "dms" or "d m s" degrees."""
    value = round(abs(degrees) / (15 if style[0] == "h" else 1) * 3600, 5)
    parts = f"{int(value // 3600):02d}", f"{int(value // 60 % 60):02d}", f"{value % 60:08.5f}"
    sign = "-" if degrees < 0 else ""
    if style in ("hms", "dms"):
        return sign + "".join(part + letter for part, letter in zip(parts, style))
    return sign + style[1].join(parts)


def get_linear_scale(values, minimum, maximum, new_minimum, new_maximum):
    """Map the range of the values linearly to a new one. Values outside of the range get its limits."""
    minimum, maximum, new_minimum, new_maximum = (float(value) for value in (minimum, maximum, new_minimum, new_maximum))
    fractions = np.clip((np.asarray(values, dtype=float) - minimum) / (maximum - minimum), 0, 1)
    return (new_minimum + fractions * (new_maximum - new_minimum)).tolist()


def get_ellipse_box(major, minor, angle):
    """Return the width and the height of the box around an ellipse. The angle of the major axis is from the y axis."""
    sin, cos = math.sin(math.radians(angle)), math.cos(math.radians(angle))
    return math.hypot(major * sin, minor * cos), math.hypot(major * cos, minor * sin)


def get_column_statistics(values):
    """Return the texts that CARTA shows for a column: count, valid count, mean, rms, stddev, min and max."""
    values = np.asarray(values, dtype=float)
    valid = values[~np.isnan(values)]
    numbers = valid.mean(), math.sqrt((valid**2).mean()), valid.std(), valid.min(), valid.max()
    texts = [_format_exponential(number) for number in numbers]
    return "count: {}, valid count: {}, mean: {}, rms: {}, stddev: {}, min: {}, max: {}".format(len(values), len(valid), *texts)


def _format_exponential(number):
    mantissa, exponent = f"{number:.4e}".split("e")
    return f"{mantissa}e{int(exponent):+d}"
