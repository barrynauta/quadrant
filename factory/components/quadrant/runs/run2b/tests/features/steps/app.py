"""Scenarios that need the running app: its scheduler (US-30), the compare and
set under `state.lock` (US-31 AC13) and the board watcher (US-32 AC13). The
app is started as a process; only the stand-in requests, the data files and the
CLI are observed. No screen is read."""
import datetime as dt
import fcntl
import json
import os
import shutil
import time

from behave import step, use_step_matcher

import kbfile as kf
import stint_standin
from apprun import AppRun

use_step_matcher("re")

HM = r"(\d\d:\d\d)"
DAY = "2026-12-21"
LEAD = 6  # seconds of the app's clock before the moment a step names
QUIET = 2.5  # seconds after an event before "nothing was sent" is checked


def at(context, hm, seconds=0):
    return context.w.at(DAY, hm) + dt.timedelta(seconds=seconds)


def launch(context, moment):
    """Start the app LEAD seconds before `moment` and let it finish its launch."""
    context.app = AppRun(context.w, moment - dt.timedelta(seconds=LEAD))
    context.app.wait_ready()
    return context.app


def reach(context, moment):
    if not getattr(context, "app", None):
        launch(context, moment)
    context.app.wait_until(moment)
    context.event = moment
    context.app.sync()


def settle(context):
    """Wait until QUIET seconds after the last clock event."""
    app = context.app
    app.wait_until(min(context.event + dt.timedelta(seconds=QUIET), app.now() + dt.timedelta(seconds=5)))
    app.sync()


def starts_for(context, name):
    tid = context.w.task_id(name)
    out = []
    for argv in context.w.requests("start"):
        o, rest = stint_standin.parse_args(argv[1:])
        title = o.get("--title") or " ".join(rest)
        if o.get("--ref") == tid or title == "Task " + name:
            out.append(o)
    return out


def task(context, name):
    if not context.w.where(name):
        context.w.add_task(name, title="Task " + name)


def arm(context, name, a="10:00", b="10:30", armed_at="08:00"):
    task(context, name)
    context.w.arm_task(name, a, b, at=armed_at)
    assert context.w.arm(name) == "armed", "setup: entry of %s is not armed" % name


def status(context, updated="09:59", **st):
    context.w.status_write(updated=context.w.iso(at(context, updated)), **st)


def running_other(context, ends="10:45"):
    status(context, state="running", phase="focus", ends=context.w.iso(at(context, ends)),
           started=context.w.iso(at(context, "09:50")), remaining=1800, task="Other work", **{"from": "otherapp"})


def day_arm(context, name):
    """`arm` of the entry as stored in day.json (the layout patch.py assumes)."""
    tid, data = context.w.task_id(name), context.w.day_file()

    def walk(node):
        if isinstance(node, dict):
            if node.get("taskId") == tid and "arm" in node:
                return node["arm"]
            node = list(node.values())
        if isinstance(node, list):
            for x in node:
                found = walk(x)
                if found:
                    return found
        return None

    return walk(data)


# Stint status at the start

@step(r"the Stint stand-in status shows a timer running, started by another app")
def other_running(context):
    running_other(context)


@step(r"the Stint stand-in status shows a timer in state `paused`, paused by another app")
def other_paused(context):
    status(context, state="paused", phase="focus", remaining=1200, task="Other work", **{"from": "otherapp"})


@step(r"a classic Pomodoro is running in the Stint stand-in")
def classic(context):
    status(context, state="running", phase="focus", ends=context.w.iso(at(context, "10:20")),
           started=context.w.iso(at(context, "09:55")), remaining=1200, **{"from": "quadrant"})


@step(r"the Stint stand-in status shows `running` with `ends` 6 seconds before the clock")
def just_ended(context):
    status(context, state="running", phase="focus", ends=context.w.iso(at(context, "10:00", -6)),
           started=context.w.iso(at(context, "09:35")), remaining=0, task="Other work", **{"from": "otherapp"})


@step(r"the Stint stand-in status shows `paused` with `updated` 11 minutes before the clock, and no Stint process runs")
def stale(context):
    status(context, updated="09:49", state="paused", phase="focus", remaining=1200, task="Other work",
           **{"from": "otherapp"})


# entries

@step(r"task B is armed on today's day plan from " + HM + " to " + HM)
def b_armed_today(context, a, b):
    arm(context, "B", a, b)


@step(r"task B is armed from " + HM + " to " + HM)
def b_armed(context, a, b):
    arm(context, "B", a, b)


@step(r"task A was armed at " + HM + " and task B at " + HM + ", both for the slot from " + HM + " to " + HM)
def two_armed(context, first, second, a, b):
    arm(context, "A", a, b, armed_at=first)
    arm(context, "B", a, b, armed_at=second)


@step(r"the entry of task B from " + HM + " to " + HM + " is waiting on a running timer")
def b_waiting(context, a, b):
    """Arm now; the app makes the entry wait when it starts (in the When step)."""
    running_other(context)
    arm(context, "B", a, b)
    context.must_wait = True


@step(r"the Stint stand-in status still shows that timer running")
def still_running(context):
    st = json.loads(context.w.status_file.read_text())
    assert st["state"] == "running", st


# the clock

@step(r"the fake clock reaches (?:\d{4}-\d\d-\d\d )?" + HM)
def clock_reaches(context, hm):
    moment = at(context, hm)
    if getattr(context, "must_wait", False):
        launch(context, moment)
        context.app.eventually(lambda: assert_day_arm(context, "B", "waiting"), limit=3)
    reach(context, moment)


def assert_day_arm(context, name, want):
    got = day_arm(context, name)
    assert got == want, "day.json has arm %s for %s, expected %s" % (got, name, want)


@step(r"the Stint stand-in status turns idle while the fake clock reads " + HM)
def turns_idle(context, hm):
    moment = at(context, hm)
    launch(context, moment)
    context.app.eventually(lambda: assert_day_arm(context, "B", "waiting"), limit=3)
    context.app.wait_until(moment)
    assert not starts_for(context, "B"), context.w.requests()
    context.app.sync()
    context.w.sync_standins()
    context.w.idle()
    context.event = context.app.now()


# outcomes

@step(r"the Stint stand-in receives no start request for (\w)")
def no_start_for(context, n):
    settle(context)
    assert not starts_for(context, n), context.w.requests()


def got_start(context, name, limit=5.0):
    def check():
        assert starts_for(context, name), "no start request for %s: %s" % (name, context.w.requests())

    context.app.eventually(check, limit)
    return starts_for(context, name)


@step(r"the Stint stand-in receives a start request for (\w)")
def a_start(context, n):
    got_start(context, n)


@step(r"within (\d+) seconds of fake time the Stint stand-in receives one start request for (\w) with `--until` at "
      + HM + " and `--break-until` at " + HM)
def one_start_in_time(context, secs, n, u, b):
    reqs = got_start(context, n, limit=int(secs) + 1)
    assert len(reqs) == 1, context.w.requests()
    logged = [r for r in context.w.jsonl("stint-requests.jsonl") if r["argv"][:1] == ["start"]]
    delay = (dt.datetime.fromisoformat(logged[-1]["t"]) - context.event).total_seconds()
    assert delay <= int(secs) + 1, "the request came %.0f s later" % delay
    assert dt.datetime.fromisoformat(reqs[0]["--until"]) == at(context, u), reqs
    assert dt.datetime.fromisoformat(reqs[0]["--break-until"]) == at(context, b), reqs


@step(r"the timer counts as ended")
def counts_ended(context):
    """Not visible by itself: the next step's start request shows it."""
    context.app.alive()


@step(r"no notice is raised for (\w)")
def no_notice(context, n):
    """The app's notice list has no CLI view; a failed or missed entry would
    also log an event naming the task (I13)."""
    context.app.alive()
    tid = context.w.task_id(n)
    bad = [e for e in context.w.log_events()
           if e.get("taskId") == tid and e.get("event") in ("slotMissed", "stintRequestFailed")]
    assert not bad, bad


@step(r"the first start request is for (\w)")
def first_start(context, n):
    got_start(context, n)
    first = context.w.requests("start")[0]
    o, _ = stint_standin.parse_args(first[1:])
    assert o.get("--ref") == context.w.task_id(n) or o.get("--title") == "Task " + n, context.w.requests()


@step(r"after the Stint stand-in accepts it, the Stint stand-in receives no start request for (\w) while the timer of (\w) runs")
def no_second(context, n, running):
    context.app.eventually(lambda: assert_day_arm(context, running, "running"))
    settle(context)
    assert not starts_for(context, n), context.w.requests()


@step(r"the timer counts as no timer and the Stint stand-in receives one start request for (\w)")
def stale_start(context, n):
    got_start(context, n)
    settle(context)
    assert len(starts_for(context, n)) == 1, context.w.requests()


@step(r"a sticky notice of kind `stintStatusStale` is raised")
def stale_notice(context):
    """The app's notice list is a screen (step 60). Here the core's notice is
    read through the CLI, on the same stale status (COMMANDS 0.3)."""
    context.app.eventually(lambda: assert_day_arm(context, "B", "running"))
    kept = context.w.status_file.read_text()
    context.app.stop()
    keep_now = context.w.now
    context.w.clock("10:00")
    stale(context)
    real, copy = context.w.state, context.w.root / "state-probe"
    shutil.copytree(real, copy)  # a read may settle states: the real folder stays as the app left it
    context.w.state = copy
    seen = []
    try:
        for cmd in (["day", "--json"], ["status", "--json"]):
            r = context.w.cli(*cmd)
            assert r.code == 0, r.describe()
            seen.append(r.err + r.out)
    finally:
        context.w.state = real
    context.w.status_file.write_text(kept)
    context.w.now = keep_now
    assert any("stintStatusStale" in s for s in seen), seen


# US-31 AC13

@step(r"the CLI disarms the entry of (\w) between the moment the app reads it and the moment the app applies its transition armed to requested")
def disarm_between(context, n):
    context.racer = n  # done in the When step, while the app runs


@step(r"the app applies its transition under `state.lock`")
def apply_under_lock(context):
    n, moment = context.racer, at(context, "10:00")
    launch(context, moment)
    context.app.wait_until(moment - dt.timedelta(seconds=1.5))
    fd = os.open(context.w.state / "state.lock", os.O_RDWR | os.O_CREAT, 0o600)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX)
        # The app reaches the slot start and waits for the lock (at most 2 s).
        context.app.wait_until(moment + dt.timedelta(seconds=0.9))
        data, tid = context.w.day_file(), context.w.task_id(n)

        def walk(node):
            if isinstance(node, dict):
                if node.get("taskId") == tid and "arm" in node:
                    node["arm"] = "unarmed"
                node = list(node.values())
            if isinstance(node, list):
                for x in node:
                    walk(x)

        walk(data)
        tmp = context.w.state / "day.json.tmp"
        tmp.write_text(json.dumps(data))
        os.chmod(tmp, 0o600)
        os.replace(tmp, context.w.state / "day.json")
    finally:
        os.close(fd)
    context.event = context.app.now()


@step(r"the transition is not applied, because the entry is no longer armed")
def not_applied(context):
    settle(context)
    assert_day_arm(context, context.racer, "unarmed")


@step(r"the core re-reads `day.json` and plans again")
def replans(context):
    """Not visible by itself: the app is still running and left the entry as the
    CLI wrote it."""
    context.app.alive()
    assert_day_arm(context, context.racer, "unarmed")


# US-32 AC13

@step(r"the Stint stand-in runs the timer Quadrant started for task (\w), which is on today's day plan")
def timer_on_plan(context, n):
    task(context, n)
    context.w.run_timer(n, "10:00", "11:00")
    context.moved = n


@step(r"another program moves (\w) to the done file of its board")
def moved_to_done(context, n):
    context.app = AppRun(context.w, at(context, "10:05"))
    context.app.wait_ready()
    time.sleep(1.0)
    assert not context.w.requests("stop"), "setup: a stop before the outside change"
    board = context.w.where(n)[0][0]
    path, tid = context.w.bpath(board), context.w.task_id(n)
    lines = kf.read_lines(str(path))
    a, b = kf.find(lines, tid)[:2]
    block = lines[a:b]
    block[0] = block[0].replace("- [ ]", "- [x]", 1).replace(" <!-- id:", " (done 21 Dec 2026) <!-- id:", 1)
    done = context.w.bpath(board, True)
    old = done.read_bytes() if done.exists() else b""
    done.write_bytes(old + "".join(block).encode())
    path.write_bytes("".join(lines[:a] + lines[b:]).encode())


@step(r"the core reloads the board")
def reloads(context):
    def check():
        assert context.w.requests("stop"), context.w.requests()

    context.app.eventually(check)


@step(r"the entry of (\w) shows no `arm` state")
def no_arm(context, n):
    def check():
        es = context.w.entries(n)
        assert len(es) == 1 and es[0].get("state") == "done", es
        assert es[0].get("arm") in (None, "unarmed"), es

    context.app.eventually(check)


# FD19, FD20 with the app (own/after_run2.feature)

@step(r"task X was left in `requested` for 10:00 to 11:00 while Stint shows no timer, and task B is armed from 10:30 to 11:00")
def stuck_and_armed(context):
    from helpers import set_arm
    task(context, "X")
    context.w.idle()
    context.w.clock("09:00")
    context.w.plan("X", "10:00", "11:00")
    arm(context, "B", "10:30", "11:00", armed_at="09:05")
    set_arm(context, "X", "requested")


@step(r"the app runs while the clock reaches " + HM)
def app_reaches(context, hm):
    reach(context, at(context, hm))
