"""Robot Framework library that runs utilities/ocr.py in-process.

Running ocr.py as a subprocess reloads easyocr and its model on every call
(~7 s each). Importing it here keeps one reader per robot process, so only
the first OCR check in a suite pays that cost.
"""
import contextlib
import importlib.util
import io
import os
import shlex
import sys

from robot.api.deco import keyword, library

_ocr_module = None


def _load_ocr_module():
    global _ocr_module
    if _ocr_module is None:
        path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ocr.py")
        spec = importlib.util.spec_from_file_location("carta_ocr", path)
        _ocr_module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(_ocr_module)
    return _ocr_module


@library(scope="GLOBAL", auto_keywords=False)
class OcrLibrary:

    @keyword("Run OCR Check")
    def run_ocr_check(self, arguments):
        """Run ocr.py with ``arguments``, a command-line string parsed as the shell would
        (e.g. ``image.png 1 2 3 4 "Text" --rotation 90``), and return what it prints."""
        ocr = _load_ocr_module()
        argv = shlex.split(arguments)
        out = io.StringIO()
        old_argv = sys.argv
        sys.argv = ["ocr.py"] + argv
        try:
            with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
                ocr.main()
        except SystemExit:
            # ocr.py / argparse exit on errors; their message is already in the output
            pass
        finally:
            sys.argv = old_argv
        return out.getvalue()
