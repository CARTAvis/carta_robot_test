from multiprocessing import Pool, Event
import json
import os
import re
import shlex
import signal
import statistics
import subprocess
import time
import sys
import xml.etree.ElementTree as ElementTree

if len(sys.argv) == 1:
    config_file = "./config.txt"
elif len(sys.argv) == 2:
    config_file = sys.argv[1]

with open(config_file, "r") as fobj:
    tmp = fobj.readlines()

n_process = int(tmp[0])
custom_robot_flags = tmp[1].strip()

# Each suite has a fixed port. The run order does not depend on the port: see order_ports().
test_suites = {
    3200: "pv_generator.robot",
    3202: "moment_generator.robot",
    3210: "rendering_WebGL2.robot",
    3209: "rendering_non_WebGL2.robot",
    3201: "matching.robot",              
    3220: "popout_image_viewer.robot",
    3203: "spectral_profiler.robot",
    3204: "load_image_basic.robot",
    3205: "catalog_widget.robot",
    3206: "image_viewer.robot",
    3207: "image_fitting.robot",
    3208: "workspace.robot",
    3211: "load_catalog.robot",
    3212: "conversion_spectral.robot",
    3213: "region_carta.robot",
    3214: "spatial_profiler.robot",
    3215: "channel_map_view.robot",
    3216: "conversion_spatial.robot",
    3217: "animator.robot",
    3218: "spectral_line_query.robot",
    3219: "load_image_advanced.robot",
    3221: "histogram_widget.robot",
    3222: "conversion_intensity.robot",
    3223: "statistics_widget.robot",
    3224: "annotation.robot",
    3225: "region_ds9.robot",
    3226: "cube_histogram.robot",
    3227: "region_casa.robot",
    3228: "export_test.robot",                             
    3229: "check_file_info.robot",                                                         
    3230: "file_browser.robot",       
    3231: "stokes_analysis.robot",
    3232: "conversion_time.robot",
    3233: "cursor_info.robot",
    3234: "session.robot",
    3235: "layout.robot",
    3236: "preferences.robot",
    3237: "python_scripting.robot",
    3238: "science_workflows.robot",
    }

RERUN_THRESHOLD = 20.0  # only rerun when the failed percentage is less than 20% to save time

# Durations of the recent runs on this machine, used to start the longest suites first.
# The file is not tracked by git, as timings differ between machines.
DURATION_FILE = "suite_durations.json"
DURATION_HISTORY = 5  # number of recent runs to keep per suite
DURATION_MAX_FAILED = 50.0  # do not record a run with more failures (in percent), e.g. a broken build

# robot options which run only some of the tests, or do not really run them
FILTER_OPTIONS = ("--test", "--task", "--suite", "--include", "--exclude", "--skip", "--rerunfailed",
                  "--rerunfailedsuites", "--exitonfailure", "--exitonerror", "--dryrun")
FILTER_SHORT_OPTIONS = ("-t", "-s", "-i", "-e", "-R", "-S", "-X")

stop_event = None  # set in each worker by init_worker()
builds = None  # set by describe_builds()

def init_worker(event, tested_builds):
    # Workers swallow Ctrl+C. The robot processes still receive SIGINT from the
    # terminal and stop gracefully; the main process coordinates the shutdown.
    # Use a no-op handler rather than SIG_IGN: SIG_IGN would be inherited by the
    # robot child processes, which then could not be stopped with Ctrl+C at all.
    global stop_event, builds
    stop_event = event
    builds = tested_builds
    signal.signal(signal.SIGINT, lambda signum, frame: None)

def run(cmd):
    return subprocess.run(cmd, shell=True).returncode

def run_robot(port, options, console_file):
    # The suites run at the same time, so each one writes to its own console file. In a common console, a result can
    # be next to the name of a test in another suite.
    metadata = " ".join("--metadata %s"%shlex.quote("%s:%s"%(name, text)) for name, text in describe_builds().items())
    run("time robot --variable CARTA_PORT:%d --variable SNAPSHOT_FOLDER:../snapshot %s %s %s ../functional_test/%s > %s 2>&1"%(port, metadata, options, custom_robot_flags, test_suites[port], console_file))

def get_robot_variable(name):
    # the value in the robot flags, or the default in resource.robot
    values = re.findall(r"(?:--variable|-v)[ =]%s:(\S+)"%name, custom_robot_flags)
    if values:
        return values[-1]
    with open("../resource.robot", "r") as fobj:
        found = re.search(r"^\$\{%s\}\s+(\S.*?)\s*$"%name, fobj.read(), re.MULTILINE)
    return found.group(1) if found else ""

def get_output(cmd):
    result = subprocess.run(cmd, capture_output=True, text=True)
    return result.stdout.strip() if result.returncode == 0 else ""

def describe_source(folder):
    git = ["git", "-C", folder]
    commit = get_output(git + ["log", "-1", "--format=%h of %cd", "--date=format-local:%Y-%m-%d %H:%M"])
    if not commit:
        return ""
    branch = get_output(git + ["branch", "--show-current"]) or "no branch"
    changes = " with uncommitted changes" if get_output(git + ["status", "--porcelain", "--untracked-files=no"]) else ""
    return ", source: %s (%s)%s"%(commit, branch, changes)

def describe_build(path, built_file):
    # The build can be older than the source next to it, so show the time of both. A frontend build does not know its commit.
    if not os.path.exists(built_file):
        return "%s is missing"%built_file
    text = "%s, built %s"%(path, time.strftime("%Y-%m-%d %H:%M", time.localtime(os.path.getmtime(built_file))))
    return text + describe_source(os.path.dirname(os.path.abspath(path)))

def describe_package(folder):
    # python_scripting.robot uses the source code of the package, so there is no build
    return folder + describe_source(folder) if os.path.exists(folder) else "%s is missing"%folder

def describe_builds():
    global builds
    if builds is None:
        backend, frontend = get_robot_variable("CARTA_BACKEND_EXECUTABLE"), get_robot_variable("CARTA_FRONTEND_FOLDER")
        builds = {"Backend": describe_build(backend, backend), "Frontend": describe_build(frontend, os.path.join(frontend, "index.html")),
                  "carta-python": describe_package(get_robot_variable("CARTA_PYTHON_FOLDER"))}
    return builds

def load_durations():
    # return {suite file name: [durations in seconds, oldest first]}
    try:
        with open(DURATION_FILE, "r") as fobj:
            history = json.load(fobj)
        return {suite: [float(value) for value in values] for suite, values in history.items() if values}
    except FileNotFoundError:
        return {}
    except (OSError, ValueError, TypeError, AttributeError) as error:
        print("Ignoring unreadable %s: %s"%(DURATION_FILE, error))
        return {}

def save_durations(new_durations):
    history = load_durations()
    for suite, duration in new_durations.items():
        history[suite] = (history.get(suite, []) + [round(duration, 1)])[-DURATION_HISTORY:]
    # drop suites which were removed or renamed
    history = {suite: history[suite] for suite in sorted(history) if suite in test_suites.values()}
    # write to a temporary file first, so that the history survives an interrupted write
    with open(DURATION_FILE + ".tmp", "w") as fobj:
        json.dump(history, fobj, indent=2)
    os.replace(DURATION_FILE + ".tmp", DURATION_FILE)

def order_ports(history):
    # Longest suites first, by the median of the recent runs. Suites without a record
    # go before all others, in the listed order, as they might be long.
    def expected_duration(port):
        values = history.get(test_suites[port])
        return statistics.median(values) if values else float("inf")
    return sorted(test_suites, key=expected_duration, reverse=True)

def has_test_filter(flags):
    for flag in shlex.split(flags):
        if flag.startswith("--"):
            if flag.split("=")[0].lower() in FILTER_OPTIONS:
                return True
        elif flag.startswith(FILTER_SHORT_OPTIONS):
            return True
    return False

def parse_summary(test_suite_name, output_file=None):
    # return {"pass": 12, "fail": 0, "skip": 0, "failed_tests": [...]}, or None if no usable output
    try:
        root = ElementTree.parse(output_file or "./output_parallel_run_%s.xml"%test_suite_name).getroot()
    except (OSError, ElementTree.ParseError):
        return None
    for stat in root.iterfind("./statistics/total/stat"):
        if stat.text == "All Tests":
            summary = {name: int(stat.get(name)) for name in ("pass", "fail", "skip")}
            summary["failed_tests"] = [test.get("name") for test in root.iter("test") if test.find("status").get("status") == "FAIL"]
            return summary
    return None

def format_summary(test_suite_name, summary, elapsed_time=None):
    text = "%-24s %3d passed, %3d failed, %3d skipped"%(test_suite_name, summary["pass"], summary["fail"], summary["skip"])
    return text if elapsed_time is None else "%s, %5.1f min"%(text, elapsed_time / 60)

def print_result(test_suite_name, summary, elapsed_time, console_file):
    # one call of print, so that the lines of the workers do not mix
    if summary is None:
        print("%-24s no output, see %s"%(test_suite_name, console_file), flush=True)
    else:
        print("\n".join([format_summary(test_suite_name, summary, elapsed_time)] + ["    FAIL %s"%name for name in summary["failed_tests"]]), flush=True)

def test_runner(port):
    # return (summary or None, elapsed time in seconds), or None if skipped
    if stop_event.is_set():
        return None  # interrupted: skip suites that have not started yet
    test_suite_name = test_suites[port][:-6]
    t_suite_start = time.monotonic()
    console_file = "console_parallel_run_%s.log"%test_suite_name
    run_robot(port, "--report report_parallel_run_{0}.html --log log_parallel_run_{0}.html --output output_parallel_run_{0}.xml".format(test_suite_name), console_file)
    summary, elapsed_time = parse_summary(test_suite_name), time.monotonic() - t_suite_start
    print_result(test_suite_name, summary, elapsed_time, console_file)
    return summary, elapsed_time

def rerun_runner(port):
    if stop_event.is_set():
        return None
    test_suite_name = test_suites[port][:-6]
    t_suite_start = time.monotonic()
    console_file = "console_parallel_run_%s_rerun.log"%test_suite_name
    output_file = "output_parallel_run_%s_rerun.xml"%test_suite_name
    run_robot(port, "--rerunfailed output_parallel_run_{0}.xml --report report_parallel_run_{0}_rerun.html --log log_parallel_run_{0}_rerun.html --output {1}".format(test_suite_name, output_file), console_file)
    summary = parse_summary(test_suite_name, output_file)
    print_result(test_suite_name, summary, time.monotonic() - t_suite_start, console_file)
    if os.path.exists(output_file):
        return test_suite_name
    return None

def parallel_map(func, ports, n, event):
    """Run func over ports in a pool. Returns (results, interrupted).

    First Ctrl+C: robot finishes its current test and writes its output, no new
    suites are started, and we wait for the running ones. Second Ctrl+C: the
    robot processes stop immediately and the pool is terminated.
    """
    with Pool(n, initializer=init_worker, initargs=(event, describe_builds())) as p:
        async_result = p.map_async(func, ports, chunksize=1)
        try:
            return async_result.get(), False
        except KeyboardInterrupt:
            event.set()
            print("\n\nCtrl+C received: letting running suites finish their current test and write output. "
                  "No new suites will start. Press Ctrl+C again to force quit.\n", flush=True)
        try:
            return async_result.get(), True
        except KeyboardInterrupt:
            print("\n\nSecond Ctrl+C received: force quitting.\n", flush=True)
            p.terminate()
            p.join()
            sys.exit(130)

def combine_reports(output_files, output, log, report):
    output_files = [f for f in output_files if os.path.exists(f)]
    if not output_files:
        print("\nNo robot output to combine.")
        return
    run("rebot --outputdir . --output %s -l %s -r %s %s"%(output, log, report, " ".join(output_files)))
    run("open %s"%report)

if __name__ == '__main__':
    t_start = time.time()
    run("rm -rf run_* *.png *.xml *.html console_parallel_run_*.log")
    run("cp -r ../utilities .")
    stop_event = Event()
    for name, text in describe_builds().items():
        print("%s: %s"%(name, text))
    print("Running %d suites with %d processes. A line is shown for each suite when it is finished. The progress is in console_parallel_run_*.log\n"%(len(test_suites), n_process), flush=True)
    ports = order_ports(load_durations())
    results, interrupted = parallel_map(test_runner, ports, n_process, stop_event)
    # drop suites skipped or without output
    results = [(port, *result) for port, result in zip(ports, results) if result is not None and result[0] is not None]

    # collect failed suites to rerun, and count the tests
    rerun_suites = [test_suites[port][:-6] for port, summary, _ in results if summary["fail"] > 0]
    total_skipped = sum(summary["skip"] for _, summary, _ in results)
    total_failed = sum(summary["fail"] for _, summary, _ in results)
    total_tests = total_failed + sum(summary["pass"] for _, summary, _ in results)

    test_failed_percentage = total_failed / total_tests * 100.0 if total_tests > 0 else 0.0
    print(f"\nTotal tests: {total_tests}, Failed tests: {total_failed}, Failed percentage: {test_failed_percentage:.2f}%, Skipped tests: {total_skipped}")

    # record durations to order the next run, unless they do not represent a full run
    if interrupted:
        print("Suite durations not recorded: the run was interrupted.")
    elif has_test_filter(custom_robot_flags):
        print("Suite durations not recorded: the robot flags select only some of the tests.")
    elif total_tests == 0 or test_failed_percentage > DURATION_MAX_FAILED:
        print("Suite durations not recorded: no results or too many failed tests.")
    else:
        save_durations({test_suites[port]: duration for port, _, duration in results})

    # combine test reports
    combine_reports(["output_parallel_run_%s.xml"%value[:-6] for value in test_suites.values()],
                    "output.xml", "log.html", "report.html")
    t_middle = time.time()
    print(f"\nElapsed time for parallel run: {(t_middle - t_start) / 60.0} mins...")

    # rerun failed tests
    if interrupted:
        print("\nRun was interrupted, skip rerun.")
    elif len(rerun_suites) != 0 and test_failed_percentage < RERUN_THRESHOLD:  # only rerun when there are failed tests and the failed percentage is below the threshold to save time
        # rerun each failed suite in parallel on its original port
        print(f"\nRerun the failed tests of {len(rerun_suites)} suites...", flush=True)
        rerun_ports = [port for port, value in test_suites.items() if value[:-6] in rerun_suites]
        rerun_done, _ = parallel_map(rerun_runner, rerun_ports, min(n_process, len(rerun_ports)), stop_event)
        combine_reports(["output_parallel_run_%s_rerun.xml"%name for name in rerun_done if name is not None],
                        "output_rerun.xml", "log_rerun.html", "report_rerun.html")
    elif test_failed_percentage >= RERUN_THRESHOLD:
        print(f"\nFailed percentage is higher than {RERUN_THRESHOLD}%, skip rerun to save time.")

    t_end = time.time()
    print(f"\nTotal elapsed time: {(t_end - t_start) / 60.0} mins. Check report.html (and report_rerun.html) to see the test results.")
