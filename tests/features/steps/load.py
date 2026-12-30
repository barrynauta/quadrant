"""The large data test (load/perf.py)."""
import sys
from pathlib import Path

from behave import step, use_step_matcher

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "load"))
import perf  # noqa: E402

use_step_matcher("re")


@step(r"the performance fixture of ARCHITECTURE section 7 with 10 boards of 500 tasks, on the reference machine of that section")
def full_fixture(context):
    perf.build(context.w)
    context.w.ready()


@step(r"the performance fixture of ARCHITECTURE section 7 with the KB write stand-in, on the reference machine of that section")
def full_fixture_writes(context):
    perf.build(context.w)
    context.w.ready()


@step(r"I run each of `focus boards`, `focus matrix`, `focus home`, `focus list`, `focus show` and `focus completed` 20 times, on the success path \(not the Stint no-answer path, which waits up to 3 seconds by design\)")
def run_reads(context):
    context.perf = perf.reads(context.w)
    perf.report("reads (US-27 AC10)", context.perf)


@step(r"I run each writing command of I2 20 times, on the success path \(not the Stint no-answer path\)")
def run_writes(context):
    cost = perf.standin_start_cost(context.w)
    context.perf = perf.writes(context.w)
    perf.report("writes (US-52 AC13)", context.perf, {"standinStartSeconds": cost})


@step(r"the 95th percentile of each command is under 500 ms")
def under(context):
    perf.check(context.perf)
