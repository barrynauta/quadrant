"""Steps of the patch round scenarios (features/own/patch_round.feature):
integrity after an interrupted write, files that cannot be read, a stop that is
retried, a repeated done and an entry left in `requested`."""
import json
import re

from behave import step, use_step_matcher

import kbfile as kf
from helpers import pattern_of

use_step_matcher("re")

OUTSIDE = "edited outside"


def add_x(context, **kw):
    kw.setdefault("title", "Task X")
    context.w.add_task("X", **kw)
    context.w.current = "X"


def script(context, op, *seq):
    context.w.kbcfg.setdefault("script", {})[op] = list(seq)


def kb_text(context):
    return "".join(p.read_text(errors="replace") for p in sorted(context.w.kb.glob("*.md")))


# interrupted two step writes

@step(r"task X is on the board \"Errands\" and the KB write command stops `focus move` after it wrote the target")
def move_stopped(context):
    context.w.default_boards()
    add_x(context)
    script(context, "move", {"crash": True}, {})
    r = context.w.cli("move", context.w.task_id("X"), "--board", "Garden")
    assert r.code == 5, "setup: the stopped move did not fail " + r.describe()
    assert context.w.kb_requests(), "setup: no move request reached the KB write command"


@step(r"task X is on the board \"Errands\" and the KB write command stops `focus done` after it wrote the done file")
def done_stopped(context):
    context.w.default_boards()
    context.w.kbcfg["archiveOnComplete"] = True
    add_x(context)
    script(context, "complete", {"crash": True}, {})
    r = context.w.cli("done", context.w.task_id("X"))
    assert r.code == 5, "setup: the stopped done did not fail " + r.describe()
    assert context.w.kb_requests(), "setup: no complete request reached the KB write command"


@step(r"another program changes the title of X on \"Errands\" to \"([^\"]+)\"")
def outside_title(context, title):
    p = context.w.bpath("Errands")
    lines = kf.read_lines(str(p))
    a, z = kf.find(lines, context.w.task_id("X"))
    lines[a:z] = kf.apply_fields(lines[a:z], {"title": title})
    kf.write_atomic(str(p), lines)


@step(r"the outside change of X is not lost")
def outside_kept(context):
    r = context.w.last
    kept = OUTSIDE in kb_text(context)
    refused = r.code == 3 and OUTSIDE in context.w.bpath("Errands").read_text()
    assert kept or refused, "the outside edit is gone and the command did not report a conflict " + r.describe()


@step(r"X is stored once in the board files and the done file")
def stored_once(context):
    n = kb_text(context).count(context.w.task_id("X"))
    assert n == 1, "expected one copy of X, found %d" % n


# files that exist but cannot be read

@step(r"`settings.json` holds text that is not JSON")
def bad_settings(context):
    context.w.ready()
    context.bad_bytes = b"not json at all {"
    (context.w.state / "settings.json").write_bytes(context.bad_bytes)


@step(r"the old `settings.json` is kept as `settings.bad-<timestamp>.json` with its bytes")
def settings_kept(context):
    bad = list(context.w.state.glob("settings.bad-*.json"))
    assert len(bad) == 1 and bad[0].read_bytes() == context.bad_bytes, (bad, context.w.last.describe())
    assert re.search(pattern_of("notice.stateReset.settings"), context.w.last.err), context.w.last.describe()


@step(r"the done file of \"Errands\" holds bytes that are not valid UTF-8 and task X is open on \"Errands\"")
def bad_done(context):
    context.w.default_boards()
    context.w.kbcfg["archiveOnComplete"] = True
    add_x(context)
    context.bad_bytes = b"- [x] Old task \xff\xfe <!-- id:aaaaaaaaaa -->\n"
    context.w.bpath("Errands", True).write_bytes(context.bad_bytes)
    context.w.before = context.w.snapshot()


@step(r"the done file of \"Errands\" is byte for byte as before")
def done_same(context):
    assert context.w.bpath("Errands", True).read_bytes() == context.bad_bytes, context.w.last.describe()


@step(r"X is still open on \"Errands\"")
def x_open(context):
    hits = [h for h in context.w.where("X") if not h[1]]
    assert len(hits) == 1 and hits[0][2]["state"] == "open", hits


# a stop that is retried

@step(r"the Stint stand-in runs the timer Quadrant started for task X and fails the first stop request, then accepts")
def x_first_stop_fails(context):
    context.w.default_boards()
    add_x(context)
    context.w.run_timer("X", "10:00", "11:00")
    context.w.stint["script"]["stop"] = [{"kind": "fail", "exit": 1, "message": "stop failed"}, {}]


@step(r"another app has started its own timer after the timer of X ended")
def other_app(context):
    context.w.other_timer()


@step(r"the Stint stand-in received exactly one stop request in all")
def one_stop_all(context):
    n = len(context.w.requests("stop"))
    assert n == 1, "expected the one failed stop, got %d: %s" % (n, context.w.requests())


@step(r"`focus status --json` still shows the timer of the other app, running and without a task")
def other_still(context):
    t = context.w.cli("status", "--json").json()["timer"]
    assert t["state"] == "running" and t["taskId"] is None, t


# done on a task that is already done

@step(r"task X runs a timer that Quadrant started, and another program has marked X done on its board")
def x_running_done_outside(context):
    context.w.default_boards()
    add_x(context)
    context.w.run_timer("X", "10:00", "11:00")
    p = context.w.bpath("Errands")
    lines = kf.read_lines(str(p))
    a, z = kf.find(lines, context.w.task_id("X"))
    lines[a:z] = kf.apply_fields(lines[a:z], {"state": "done", "completedAt": context.w.iso()})
    kf.write_atomic(str(p), lines)


@step(r"the command exits 0 and says the task was already completed")
def already_completed(context):
    r = context.w.last
    assert r.code == 0 and re.search(pattern_of("done.alreadyCompleted"), r.out), r.describe()


@step(r"the timer of X no longer shows and the entry of X is marked done with no `arm` state")
def timer_gone_entry_done(context):
    t = context.w.cli("status", "--json").json()["timer"]
    assert t["state"] == "idle", t
    assert context.w.requests("stop"), "no stop request reached Stint"
    e = context.w.entry("X")
    assert e["state"] == "done" and e.get("arm") in (None, "unarmed"), e


# an entry left in `requested`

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


@step(r"task X is planned from 10:00 to 11:00, the clock reads 10:10, and the entry of X was left in `requested` while Stint runs the timer of X")
def requested_adopted(context):
    context.w.default_boards()
    add_x(context)
    context.w.clock("09:00")
    context.w.plan("X", "10:00", "11:00")
    set_arm(context, "X", "requested")
    context.w.clock("10:10")
    context.w.status_write(state="running", phase="focus", ends=context.w.iso(context.w.at("2026-12-21", "10:55")),
                           started=context.w.iso(context.w.at("2026-12-21", "10:05")), remaining=2700,
                           task="Task X", ref=context.w.task_id("X"), **{"from": "quadrant"})


@step(r"the entry of X shows `arm` running")
def entry_running(context):
    assert context.w.entry("X")["arm"] == "running", context.w.entry("X")
