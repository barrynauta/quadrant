"""Steps of features/own/after_run1b.feature: the owner decisions FD9 to FD21 after run 1b."""
from helpers import set_arm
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

def entry_facts(context):
    e = context.w.entry("X")
    return (e.get("state"), e.get("start"), e.get("end"), e.get("arm"))


@step(r"the entry of X is still the done entry, unchanged")
def still_done(context):
    assert entry_facts(context) == context.done_entry, (entry_facts(context), context.done_entry)


@step(r"task X was planned today from 10:00 to 11:00, completed and restored, and the clock reads 09:00")
def planned_done_restored(context):
    context.w.default_boards()
    add_x(context)
    context.w.clock("09:00")
    context.w.plan("X", "10:00", "11:00")
    context.w.ok("done", context.w.task_id("X"))
    context.done_entry = entry_facts(context)
    assert context.done_entry[0] == "done", context.done_entry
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
    context.w.kbcfg["keepDoneCopy"] = True
    context.done_at = context.w.iso(context.w.at("2026-12-20", "17:45"))
    done = kf.apply_fields(lines[a:z], {"state": "done", "title": "Task X done copy", "completedAt": context.done_at})
    p = context.w.bpath("Errands", True)
    old = p.read_text() if p.exists() else ""
    p.write_text(old + "".join(l + "\n" for l in done))


@step(r"the one copy of X is in the done file of \"Errands\"")
def copy_in_done(context):
    text = context.w.bpath("Errands", True).read_text()
    assert context.w.task_id("X") in text
    assert "Task X done copy" in text and "2026-12-20T17:45" in text, "the done copy did not survive: " + text
    assert context.w.task_id("X") not in context.w.bpath("Errands").read_text()


@step(r"`focus list` does not show X as open and `focus completed` shows the done copy of X once")
def reads_done_copy(context):
    tid = context.w.task_id("X")

    def hits(node):
        if isinstance(node, dict):
            own = [node] if node.get("id") == tid else []
            return own + [x for v in node.values() for x in hits(v)]
        return [x for v in node for x in hits(v)] if isinstance(node, list) else []

    listed = hits(context.w.ok("list", "--json").json())
    assert len(listed) <= 1 and all(t.get("state") == "done" for t in listed), listed
    done = hits(context.w.ok("completed", "--json").json())
    assert len(done) == 1 and done[0]["title"] == "Task X done copy", done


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


@step(r"the command exits 5 with a message that names (?:`day.json`|`settings.json`|the done file of \"Errands\")")
def exit5_names(context):
    r = context.w.last
    assert r.code == 5 and context.locked.name in r.err, r.describe()


@step(r"`day.json` is byte for byte as before once it can be read again")
def day_same(context):
    assert unlock(context) == context.locked_bytes


@step(r"the done file of \"Errands\" is byte for byte as before once it can be read again")
def done_same_after(context):
    assert unlock(context) == context.locked_bytes


# FD16, settings

@step(r"`settings.json` cannot be read")
def settings_locked(context):
    context.w.default_boards()
    context.w.ready()
    lock(context, context.w.state / "settings.json")


@step(r"`settings.json` is byte for byte as before once it can be read again")
def settings_same(context):
    assert unlock(context) == context.locked_bytes


# FD17

@step(r"task X of the board \"Garden\" is planned today and \"Garden\" is hidden")
def garden_hidden(context):
    context.w.default_boards()
    add_x(context, board="Garden")
    context.w.clock("09:00")
    context.w.plan("X", "10:00", "11:00")
    context.w.ok("boards", "hide", "Garden")
    context.w.plan("X", "14:00", "14:30")  # the CLI may plan a task of a hidden board (FOC-R98)
    assert context.w.entries("X"), "setup: X is not on the day"
    context.day_bytes = (context.w.state / "day.json").read_bytes()


@step(r"the command exits 0 and says the board already was so")
def board_already(context):
    r = context.w.last
    assert r.code == 0 and re.search(pattern_of("done.boardAlready"), r.out), r.describe()


# FD18

@step(r"the command exits 0 or 3")
def exits_0_or_3(context):
    assert context.w.last.code in (0, 3), context.w.last.describe()


@step(r"the outside change of X is kept, on \"Errands\" when the command exits 3")
def outside_kept(context):
    """FD22: a retry on the KB backend may succeed when the edit is kept."""
    if context.w.last.code == 3:
        assert "edited outside" in context.w.bpath("Errands").read_text(), context.w.last.describe()
    else:
        kept = [p.name for p in context.w.kb.glob("*.md") if "edited outside" in p.read_text()]
        assert kept, "the outside change is in no board or done file " + context.w.last.describe()


# FD19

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
