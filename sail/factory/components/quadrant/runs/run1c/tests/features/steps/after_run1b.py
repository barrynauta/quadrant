"""Steps of features/own/after_run1b.feature: the owner decisions FD9 to FD21 after run 1b."""
import json
import os
import re
from pathlib import Path

from behave import step, use_step_matcher

import kbfile as kf
from helpers import pattern_of

use_step_matcher("re")


def add_x(context, **kw):
    kw.setdefault("title", "Task X")
    context.w.add_task("X", **kw)
    context.w.current = "X"


@step(r"the backend is set")
def backend_set(context):
    context.w.ready()


# FD9

@step(r"task X was planned today from 10:00 to 11:00, completed and restored, and the clock reads 09:00")
def planned_done_restored(context):
    context.w.default_boards()
    add_x(context)
    context.w.clock("09:00")
    context.w.plan("X", "10:00", "11:00")
    context.w.ok("done", context.w.task_id("X"))
    context.w.ok("restore", context.w.task_id("X"))


# FD10

@step(r"the Stint program is not at its path and an old Stint status file says idle")
def stint_gone(context):
    context.w.ready()
    Path(context.w.stint_path).unlink()
    context.w.idle()


@step(r"stdout says Stint is not installed")
def not_installed(context):
    r = context.w.last
    assert re.search(pattern_of("status.timer.notInstalled"), r.out), r.describe()


# FD11

@step(r"stdout is the same as the output of `focus add --help`")
def same_help(context):
    want = context.w.cli("add", "--help")
    assert want.code == 0 and context.w.last.out == want.out, context.w.last.describe() + " vs " + want.describe()


# FD13

@step(r"task X is open on \"Errands\" and a done copy of X is in the done file of \"Errands\"")
def open_and_done(context):
    context.w.default_boards()
    context.w.kbcfg["archiveOnComplete"] = True
    add_x(context)
    lines = kf.read_lines(str(context.w.bpath("Errands")))
    a, z = kf.find(lines, context.w.task_id("X"))
    done = kf.apply_fields(lines[a:z], {"state": "done", "completedAt": context.w.iso()})
    p = context.w.bpath("Errands", True)
    old = p.read_text() if p.exists() else ""
    p.write_text(old + "".join(l + "\n" for l in done))


@step(r"the one copy of X is in the done file of \"Errands\"")
def copy_in_done(context):
    assert context.w.task_id("X") in context.w.bpath("Errands", True).read_text()
    assert context.w.task_id("X") not in context.w.bpath("Errands").read_text()


# FD16

def lock(context, path):
    """Make the file unreadable only while the CLI runs: the harness reads every file before and after."""
    context.locked = path
    context.locked_bytes = path.read_bytes()
    orig = context.w.raw

    def raw(*args, **kw):
        os.chmod(path, 0)
        try:
            return orig(*args, **kw)
        finally:
            os.chmod(path, 0o600)
    context.w.raw = raw


def unlock(context):
    os.chmod(context.locked, 0o600)
    return context.locked.read_bytes()


@step(r"task X is planned today and `day.json` cannot be read")
def day_locked(context):
    context.w.default_boards()
    add_x(context)
    context.w.clock("09:00")
    context.w.plan("X", "10:00", "11:00")
    lock(context, context.w.state / "day.json")


@step(r"task X is open on \"Errands\" and the done file of \"Errands\" cannot be read")
def done_locked(context):
    context.w.default_boards()
    context.w.kbcfg["archiveOnComplete"] = True
    add_x(context)
    p = context.w.bpath("Errands", True)
    if not p.exists():
        p.write_text("- [x] Old task <!-- id:aaaaaaaaaa -->\n")
    lock(context, p)
    context.bad_bytes = context.locked_bytes


@step(r"the command exits 5 with a message that names (?:`day.json`|the done file of \"Errands\")")
def exit5_names(context):
    r = context.w.last
    assert r.code == 5 and context.locked.name in r.err, r.describe()


@step(r"`day.json` is byte for byte as before once it can be read again")
def day_same(context):
    assert unlock(context) == context.locked_bytes


@step(r"the done file of \"Errands\" is byte for byte as before once it can be read again")
def done_same_after(context):
    assert unlock(context) == context.locked_bytes


# FD17

@step(r"task X of the board \"Garden\" is planned today and \"Garden\" is hidden")
def garden_hidden(context):
    context.w.default_boards()
    add_x(context, board="Garden")
    context.w.clock("09:00")
    context.w.plan("X", "10:00", "11:00")
    context.w.ok("boards", "hide", "Garden")
    context.day_bytes = (context.w.state / "day.json").read_bytes()


@step(r"the command exits 0 and says the board already was so")
def board_already(context):
    r = context.w.last
    assert r.code == 0 and re.search(pattern_of("done.boardAlready"), r.out), r.describe()


# FD18

@step(r"the board file of \"Errands\" still holds the outside change of X")
def outside_in_source(context):
    assert "edited outside" in context.w.bpath("Errands").read_text(), context.w.last.describe()


# FD19

def set_arm(context, name, arm):
    data = context.w.day_file()
    tid = context.w.task_id(name)

    def walk(node):
        if isinstance(node, list):
            return any(walk(x) for x in node)
        if isinstance(node, dict):
            if node.get("taskId") == tid and "arm" in node:
                node["arm"] = arm
                return True
            return any(walk(v) for v in node.values())
        return False

    assert walk(data), "setup: no entry of %s with an arm field in day.json" % name
    (context.w.state / "day.json").write_text(json.dumps(data))


@step(r"task X is planned from 10:00 to 11:00, the clock reads 10:10, and the entry of X was left in `requested` while Stint shows no timer")
def requested_unseen(context):
    context.w.default_boards()
    add_x(context)
    context.w.clock("09:00")
    context.w.plan("X", "10:00", "11:00")
    set_arm(context, "X", "requested")
    context.w.clock("10:10")
    context.w.idle()


@step(r"the entry of X shows `arm` missed")
def entry_missed(context):
    assert context.w.entry("X")["arm"] == "missed", context.w.entry("X")


@step(r"the Stint stand-in received no start request")
def no_start(context):
    assert not context.w.requests("start"), context.w.requests()
