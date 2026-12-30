"""Robot Framework keywords which run the lines of a Python script that uses the package carta-python.

The lines of a test are the ones that a user would write. All lines of a test share their variables. The names of the package, the enums of
``carta.constants``, ``np`` and ``math`` are already imported. The first argument of the library is the folder with the source code of
carta-python, which is used instead of an installed version.
"""
import ast
import math
import os
import socket
import sys
import threading
import time
from enum import Enum

import numpy as np
from robot.api import logger


def _import_carta(folder):
    """Return the names that a script can use."""
    if not os.path.isfile(os.path.join(folder, "carta", "session.py")):
        raise ImportError(f"There is no source code of carta-python in {folder}. See the variable CARTA_PYTHON_FOLDER in resource.robot.")
    if folder not in sys.path:
        sys.path.insert(0, folder)
    import carta
    import carta.constants
    import carta.util

    if os.path.realpath(os.path.dirname(os.path.dirname(carta.__file__))) != os.path.realpath(folder):
        raise ImportError(f"Another version of carta is already imported from {carta.__file__}")
    enums = {name: value for name, value in vars(carta.constants).items() if isinstance(value, type) and issubclass(value, Enum)}
    return {**enums, **{name: getattr(carta, name) for name in carta.__all__}, "Macro": carta.util.Macro}


def _difference(actual, expected, tolerance, place="The value"):
    """Return the first difference between two values, or None. A list is the same as a tuple, and numbers can differ by the tolerance."""
    text = f"{place} is {actual!r} instead of {expected!r}"
    if isinstance(actual, dict) and isinstance(expected, dict):
        if set(actual) != set(expected):
            return text
        pairs = [(actual[key], expected[key], key) for key in expected]
    elif isinstance(actual, (list, tuple, np.ndarray)) and isinstance(expected, (list, tuple, np.ndarray)):
        if len(actual) != len(expected):
            return text
        pairs = [(a, b, index) for index, (a, b) in enumerate(zip(actual, expected))]
    else:
        is_number = [isinstance(value, (int, float, np.number)) and not isinstance(value, (bool, Enum)) for value in (actual, expected)]
        if all(is_number):
            is_same = math.isclose(actual, expected, rel_tol=tolerance, abs_tol=tolerance) or (math.isnan(actual) and math.isnan(expected))
        else:
            is_same = type(actual) is type(expected) and actual == expected
        return None if is_same else text
    return next((found for a, b, key in pairs if (found := _difference(a, b, tolerance, f"{place}[{key!r}]"))), None)


class ScriptingLibrary:
    # each test has its own variables
    ROBOT_LIBRARY_SCOPE = "TEST"

    def __init__(self, folder):
        self._folder = str(folder)
        self._names = None
        self._threads = {}

    def _get_names(self):
        if self._names is None:
            self._names = {"np": np, "math": math, **_import_carta(self._folder)}
        return self._names

    def _run(self, lines):
        """Run the lines, and return the value of the last one if it is an expression."""
        names = self._get_names()
        block = ast.parse("\n".join(lines), "script").body
        last = block.pop() if block and isinstance(block[-1], ast.Expr) else None
        exec(compile(ast.Module(block, []), "script", "exec"), names)
        return eval(compile(ast.Expression(last.value), "script", "eval"), names) if last else None

    def run_script(self, *lines):
        """Run the lines of a script. Return the value of the last line if it is an expression."""
        start = time.monotonic()
        value = self._run(lines)
        logger.info(f"{value!r} after {time.monotonic() - start:.2f} seconds")
        return value

    def script_value_should_be(self, expression, expected, tolerance=1e-6):
        """Compare the values of two expressions in a script. Numbers can be different by the tolerance, which is relative for numbers that
        are larger than one. A list is the same as a tuple."""
        value, expected = self._run([expression]), self._run([str(expected)])
        logger.info(f"{expression} is {value!r}")
        if difference := _difference(value, expected, float(tolerance), expression):
            raise AssertionError(difference)

    def script_should_fail(self, exception, message, *lines):
        """Run the lines, and check the class of the exception and a part of its message. Return the message."""
        expected = self._get_names()[exception]
        try:
            value = self._run(lines)
        except Exception as error:
            text = f"{type(error).__name__}: {error}"
            logger.info(text)
            if not isinstance(error, expected) or str(message).lower() not in str(error).lower():
                raise AssertionError(f'The script should fail with {exception} and "{message}", but it fails with {text}') from error
            return str(error)
        raise AssertionError(f'The script should fail with {exception} and "{message}", but it returns {value!r}')

    def start_script(self, name, *lines):
        """Run the lines in the background. `Wait For Script` gives the result."""
        self._get_names()
        result = {}

        def work():
            start = time.monotonic()
            try:
                result["value"] = self._run(lines)
            except Exception as error:
                result["error"] = error
            result["seconds"] = time.monotonic() - start

        thread = threading.Thread(target=work, name=name, daemon=True)
        self._threads[name] = thread, result
        thread.start()

    def wait_for_script(self, name, timeout=30):
        """Wait until the lines of `Start Script` are done. Return their value and the time in seconds, or raise their exception."""
        thread, result = self._threads.pop(name)
        thread.join(float(timeout))
        if thread.is_alive():
            raise AssertionError(f"The script {name} is still running after {timeout} seconds")
        logger.info(f"{name}: {result}")
        if "error" in result:
            raise result["error"]
        return result["value"], result["seconds"]

    def close_sessions_of_script(self):
        """Close the sessions which the script started itself, so that their browsers and backends stop also after a failed test."""
        names = self._names or {}
        # a session that is still starting has no name yet
        for thread, _ in self._threads.values():
            thread.join(20)
        for name, value in list(names.items()):
            if type(value).__name__ == "Session" and (value._browser or value._backend):
                try:
                    value.close()
                except Exception as error:
                    logger.warn(f"The session {name} could not be closed: {error}")

    @staticmethod
    def port_should_be_closed(port, timeout=5):
        """Check that no program listens to a local port any more."""
        end = time.monotonic() + float(timeout)
        while True:
            with socket.socket() as connection:
                if connection.connect_ex(("localhost", int(port))):
                    return
            if time.monotonic() > end:
                raise AssertionError(f"A program still listens to the port {port}")
            time.sleep(0.2)
