# carta_robot_test
This repo contains tests using "robotframework" and "robotframework-seleniumlibrary". 

# Prerequisite
The following packages/libraries/modules need to be installed in your test environment:

* Google Chrome and a chromedriver of the same version (https://googlechromelabs.github.io/chrome-for-testing/)
* Python 3.12 or newer
* robotframework (https://robotframework.org)
* robotframework-seleniumlibrary (https://github.com/robotframework/SeleniumLibrary/)
* numpy (https://numpy.org) and scipy (https://scipy.org)
* Pillow (https://pypi.org/project/Pillow/)
* easyocr (https://github.com/JaidedAI/EasyOCR)
* psutil (https://github.com/giampaolo/psutil)
* convert (ImageMagick; https://imagemagick.org/index.php)
* openssl (https://openssl-library.org)
* (optional) psrecord (https://github.com/astrofrog/psrecord)
* (optional) carta (https://github.com/CARTAvis/carta-python)
* a set of test image data (upon request)

"numpy" and "scipy" calculate the expected values of the science tests. "Pillow", "easyocr" and "convert" are required for the checks of screenshots.

"psutil" stops the processes that a test started, and measures their memory.

"openssl" makes the certificate of the simulated HiPS server in `load_image_advanced.robot`.

"psrecord" is required for CPU and RAM monitoring tests. "carta" is required for the tests of the scripting interface in `py_scripting_test`.

```bash
python3 -m pip install robotframework robotframework-seleniumlibrary numpy scipy Pillow easyocr psutil
```

`python_scripting.robot` does not use an installed "carta", but the source code of carta-python in the folder `CARTA_PYTHON_FOLDER`. Take the version that belongs to the frontend, which is the branch `dev` of carta-python for the branch `dev` of carta-frontend. It needs "requests", and one of the tests needs "astropy":

```bash
python3 -m pip install requests astropy
```

# How to run tests
## Set the paths
The paths are at the top of `resource.robot`. Edit them, or give your own values on the command line with `--variable NAME:value`.

| Variable | Meaning |
| --- | --- |
| `CARTA_BACKEND_EXECUTABLE` | the `carta_backend` executable to test |
| `CARTA_FRONTEND_FOLDER` | the `build` folder of the frontend to test |
| `CARTA_PYTHON_FOLDER` | the folder with the source code of carta-python to test |
| `INITIAL_IMAGE_FOLDER` | the folder with the test images. The images of ASKAP, VLA and MeerKAT are in its subfolders `set_ASKAP`, `set_VLA` and `set_MeerKAT` |
| `DOWNLOAD_FOLDER` | the folder in which Chrome saves files |
| `PYTHON3_EXECUTABLE` | the Python with the packages above |
| `CHROMEDRIVER_PATH` | the chromedriver, in single quotes |
| `CARTA_PORT` | the port of the backend. Two runs at the same time need two ports |
| `N_OMP_THREADS` | the number of threads of the backend |
| `DELAY` | the seconds to wait after each browser command. Use a larger value if the computer is slow |
| `PIXEL_TESTING` | with `False`, the checks of pixels are left out. A test that has such checks is then shown as skipped, not as passed |

## Run one suite or one test
Run it in the main folder of this repo, as the paths of the utilities start there:

```bash
robot functional_test/animator.robot
```

```bash
robot --test "Fit Faint Gaussians" functional_test/image_fitting.robot
```

The results are in `report.html` and `log.html`.

## Run all suites
`parallel_runner/parallel_run.py` runs the suites in `functional_test` at the same time. The first line of its configuration file is the number of processes, and the second line has the options for robot. Without a file name, it reads `config.txt`:

```bash
cd parallel_runner && python3 parallel_run.py config.txt
```

* It first **deletes the results of the last run** in this folder.
* It shows the backend and the frontend under test: the time of the build, and the commit of the source next to it. A build can be older than its source. It also shows the commit of carta-python. These lines are also in the reports.
* It shows one line for each suite when it is finished, with the names of the failed tests. The progress of a suite is in `console_parallel_run_<suite>.log`.
* If less than 20% of the tests fail, it runs the failed tests again. The results are in `report.html` and `report_rerun.html`.

The suites in `py_scripting_test` and `psrecord_test` are not part of this run. Run them one by one:

```bash
robot py_scripting_test/session_management.robot
```

The suites in `py_scripting_test` always use the port 3003, and `test_session_management.py` has the paths of the backend and the frontend. The version of the package "carta" has to match the frontend: carta 1.2.0 does not work with the frontend 6.1.0-dev, which has another name for the settings of the overlay.

# How the expected values are calculated
`functional_test/test-summary.html` lists what each test checks. The expected values of the science tests are calculated in `utilities` from the pixels of the images, without CARTA. Where there is more than one definition, the tests use the one of CARTA:

* **Median moment (moment 3)**: for an even number of channels, it is the mean of the two values in the middle up to 100 channels, and the lower one of the two above that, as in casacore.
* **Median coordinate (moment 4)**: the coordinate at which the sum of the values from the first channel reaches a half of the total, not the coordinate of the median value.
* **Clipping of the render range, e.g. 99%**: the range is from the 1st to the 99th percentile, so 1% is cut at each end and 98% of the pixels are within the range.
* **Smoothing of profiles**: there is no result where the window goes beyond the end of the profile, or has a blank channel. An even boxcar has one more channel on the right side.
