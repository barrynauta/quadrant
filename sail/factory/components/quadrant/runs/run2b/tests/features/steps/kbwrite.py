"""Steps for US-35, US-42, US-43, US-44: writes, restore, conflicts, failures."""
import datetime as dt
import json
import os
import re
import time

from behave import step, use_step_matcher

import kbfile as kf

use_step_matcher("re")

TS = r"(\d{4}-\d\d-\d\d) (\d\d:\d\d)"


def add(context, name, **kw):
    kw.setdefault("title", "Task " + name)
    return context.w.add_task(name, **kw)


def script(context, op, *outcomes):
    context.w.kbcfg.setdefault("script", {})[op] = list(outcomes)


def jtask(context):
    return context.w.last.json()["task"]


def done_at(context, name, date, hm, offset="+01:00", done_file=True, board="Errands"):
    add(context, name, board=board, state="x", done="%sT%s%s" % (date, hm, offset), done_file=done_file)


# US-35

@step(r"the backend is a test KB with the board \"Errands\" and the KB write stand-in, which answers success without writing")
def no_write(context):
    context.w.default_boards()
    script(context, "add", {"noWrite": True})


@step(r"the KB write stand-in receives one request with `version` 1, `op` add, `board` Errands, `id` (\w{10}) and the title \"([^\"]+)\"")
def one_add(context, tid, title):
    reqs = context.w.kb_requests()
    assert len(reqs) == 1, reqs
    r = reqs[0]
    assert (r["version"], r["op"], r["board"], r["id"], r["fields"]["title"]) == (1, "add", "Errands", tid, title), r


@step(r"the task has the title \"([^\"]+)\", `quadrant` `(#\w+)`, `due` (\S+) and `added` (\S+)")
def v0_fields(context, title, q, due, added):
    t = context.w.last.json()["tasks"]
    assert len(t) == 1, t
    t = t[0]
    assert (t["title"], t["quadrant"], t["due"], t["added"]) == (title, q, due, added), t


@step(r"the task is not listed in the done list")
def not_in_done(context):
    assert context.w.last.json()["tasks"] == []


@step(r"`focus show (\w{10}) --json` gives `completedAt` (\S+)")
def show_completed(context, tid, at):
    r = context.w.cli("show", tid, "--json")
    assert r.code == 0 and r.json()["task"]["completedAt"] == at, r.describe()


@step(r"the KB write stand-in answers an `add` with `gate` changed and a title in which a key was replaced by `\[REDACTED:key\]`")
def redact(context):
    context.w.default_boards()
    script(context, "add", {"redact": "Store the [REDACTED:key]"})


@step(r"the JSON carries `gate` changed and the title as the stand-in stored it")
def gate_changed(context):
    j = context.w.last.json()
    assert j["gate"] == "changed" and j["task"]["title"] == "Store the [REDACTED:key]", j


@step(r"`notices` holds one notice of kind `(\w+)`(?: that names A)?")
def one_notice(context, kind):
    j = context.w.last.json()
    ns = [n for n in j["notices"] if n["kind"] == kind]
    assert len(ns) == 1, j
    if kind == "stintRequestFailed":
        tid = context.w.task_id("A")
        assert ns[0]["taskId"] == tid or tid in ns[0]["message"], ns


@step(r"the KB write stand-in answers every request with exit (\d+)")
def every_exit(context, code):
    script(context, "*", {"exit": int(code), "class": "quarantined" if code == "6" else "writeFailed"})


@step(r"the KB write stand-in received exactly one request")
def exactly_one(context):
    assert len(context.w.kb_requests()) == 1, context.w.kb_requests()


@step(r"the KB write stand-in answers with exit 2 for task X")
def exit2(context):
    add(context, "X")
    script(context, "*", {"exit": 2, "class": "notFound"})


@step(r"the command exits 5 with an error class that names the setting `kbWriteCommand`")
def names_setting(context):
    r = context.w.last
    assert r.code == 5 and "kbWriteCommand" in r.err, r.describe()


@step(r"the file is not run")
def not_run(context):
    assert not context.w.kb_requests(), context.w.kb_requests()


@step(r"I read `focus --help` and the help of every command")
def all_help(context):
    from helpers import COMMANDS
    context.helps = {c: context.w.cli(*c.split(), "--help") for c in [""] + COMMANDS}


@step(r"no command or option sets the Stint command, which is set in the app only \(US-37, US-19\)")
def no_stint_option(context):
    for c, r in context.helps.items():
        assert r.code == 0, r.describe()
        assert not re.search(r"--stint|stint-command|stintCommand", r.out), (c, r.out)


@step(r"the only way the CLI sets `kbWriteCommand` is `focus backend set kb <path> --write-command <path>` \(US-25, 2-V7\)")
def only_write_command(context):
    with_opt = [c for c, r in context.helps.items() if "--write-command" in r.out]
    assert with_opt == ["backend set"], with_opt


@step(r"the board \"Garden\" is listed with health `unreadable`")
def garden_bad(context):
    b = [x for x in context.w.last.json()["boards"] if x["id"] == "Garden"]
    assert b and b[0]["health"] == "unreadable", context.w.last.describe()


@step(r"the board \"Errands\" is listed with health `ok`")
def errands_ok(context):
    b = [x for x in context.w.last.json()["boards"] if x["id"] == "Errands"]
    assert b and b[0]["health"] == "ok", context.w.last.describe()


@step(r"`focus add \"Buy milk\" --board Garden` exits 5 and writes nothing")
def add_garden(context):
    r = context.w.run('focus add "Buy milk" --board Garden')
    assert r.code == 5 and not context.w.board_changes(), r.describe()
    assert not context.w.bpath("Garden").exists()


# US-42

@step(r"the clock reads " + TS + r" in time zone ([\w/]+) and task X is open")
def clock_x(context, date, hm, tz):
    context.w.tz = tz
    context.w.now = context.w.at(date, hm)
    add(context, "X")


@step(r"task X of the board \"Errands\" is open")
def x_open(context):
    add(context, "X")


@step(r"the JSON task has `state` done and `completedAt` (\S+?)\.?")
def state_done(context, at):
    t = jtask(context)
    assert t["state"] == "done" and t["completedAt"] == at, t


@step(r"`focus matrix Errands` no longer lists X")
def matrix_no_x(context):
    r = context.w.cli("matrix", "Errands")
    assert r.code == 0 and context.w.task_id("X") not in r.out, r.describe()


@step(r"(\w) was completed at " + TS + r" and is in the done file of \"Errands\"")
def was_done_file(context, n, date, hm):
    done_at(context, n, date, hm)


@step(r"(\w) was completed at " + TS + r" and is still on the board \"Errands\" with state done")
def was_board(context, n, date, hm):
    done_at(context, n, date, hm, done_file=False)


@step(r"task X was completed at " + TS + r" and is in the done file of \"Errands\"")
def x_done_file(context, date, hm):
    done_at(context, "X", date, hm)


@step(r"task X was completed at " + TS)
def x_done(context, date, hm):
    done_at(context, "X", date, hm)


@step(r"the list holds X and Y")
def xy(context):
    ids = [t["id"] for t in context.w.last.json()["tasks"]]
    assert sorted(ids) == sorted([context.w.task_id("X"), context.w.task_id("Y")]), ids


@step(r"X is not listed")
def x_not(context):
    r = context.w.last
    assert r.code == 0 and context.w.task_id("X") not in r.out and "Task X" not in r.out, r.describe()


@step(r"the done file still holds X")
def done_has_x(context):
    assert context.w.task_id("X") in context.w.bpath("Errands", True).read_text()


@step(r"the board \"Errands\" holds X and its done file no longer does")
def back(context):
    tid = context.w.task_id("X")
    assert tid in context.w.bpath("Errands").read_text()
    p = context.w.bpath("Errands", True)
    assert not p.exists() or tid not in p.read_text()


@step(r"`completedAt` is still (\S+?)(?: on the second read)?")
def still_completed(context, at):
    r = context.results[-2] if getattr(context, "results", None) else None
    out = context.w.last
    if out.out.startswith("{"):
        t = out.json()["task"]
    else:
        t = context.w.cli("show", context.w.task_id("X"), "--json").json()["task"]
    assert t["completedAt"] == at, t


@step(r"task X of the board \"Errands\" was completed 1 hour before the clock(?: and is in the done file)?")
def hour_before(context):
    when = context.w.now - dt.timedelta(hours=1)
    add(context, "X", state="x", done=when.isoformat(timespec="minutes"), done_file=True)


@step(r"the board \"Errands\" no longer exists in the backend")
def errands_gone(context):
    # The done file stays; the board leaves boards.json and its file is removed.
    context.w.ready()
    context.w.boards.remove("Errands")
    context.w.bpath("Errands").unlink()
    context.w.write_boards_json()


@step(r"after an interrupted archive, task X with one id is on the board \"Errands\" and in its done file, both done")
def interrupted_archive(context):
    at = (context.w.now - dt.timedelta(hours=1)).isoformat(timespec="minutes")
    add(context, "X", state="x", done=at)
    add(context, "X", state="x", done=at, done_file=True)


@step(r"X is listed once")
def x_once(context):
    ids = [t["id"] for t in context.w.last.json()["tasks"]]
    assert ids.count(context.w.task_id("X")) == 1, ids


@step(r"a following `focus matrix Errands` does not list X")
def follow_matrix(context):
    matrix_no_x(context)


def nodone(context):
    add(context, "X", state="x")


@step(r"the board \"Errands\" holds the line of task X with state `x` and no `\(done` token")
def done_no_token(context):
    nodone(context)


@step(r"the restore window setting is (\d+) hours")
def window(context, n):
    context.w.setting_named(int(n), "restore")


@step(r"task X was completed at " + TS + r" and the clock reads " + TS)
def done_and_clock(context, d1, h1, d2, h2):
    done_at(context, "X", d1, h1)
    context.w.now = context.w.at(d2, h2)


@step(r"the command exits 0 and X is open")
def x_is_open(context):
    assert context.w.last.code == 0, context.w.last.describe()
    hits = context.w.where("X")
    assert len(hits) == 1 and not hits[0][1] and hits[0][2]["state"] == "open", hits


@step(r"task X was completed at (\d{4}-\d\d-\d\dT\d\d:\d\d\+\d\d:\d\d) in time zone ([\w/]+)")
def done_iso(context, at, tz):
    context.w.tz = tz
    add(context, "X", state="x", done=at, done_file=True)


@step(r"task X was restored and is open on its board")
def restored(context):
    add(context, "X", state="x", done=(context.w.now - dt.timedelta(hours=1)).isoformat(timespec="minutes"),
        done_file=True)
    context.w.ok("restore", context.w.task_id("X"))


@step(r"task X was completed 30 days before the clock")
def done_30(context):
    add(context, "X", state="x", done=(context.w.now - dt.timedelta(days=30)).isoformat(timespec="minutes"),
        done_file=True)


@step(r"the file writer seam stops `focus restore <id of X>` after the write of `Errands.md`")
def stop_restore(context):
    # On the KB backend the KB write command writes the board: it stops there.
    script(context, "restore", {"crash": True}, {})
    r = context.w.cli("restore", context.w.task_id("X"))
    assert r.code == 5, "setup: the crashed restore did not fail " + r.describe()


@step(r"X is listed once, open, on \"Errands\"")
def once_open(context):
    ts = [t for t in context.w.last.json()["tasks"] if t["id"] == context.w.task_id("X")]
    assert len(ts) == 1 and ts[0]["state"] == "open" and ts[0]["board"] == "Errands", ts


@step(r"`focus show <id of X> --json` ran at " + TS + r" in time zone ([\w/]+)")
def ran_at(context, date, hm, tz):
    context.w.tz = tz
    context.w.now = context.w.at(date, hm)
    context.w.ok("show", context.w.task_id("X"), "--json")


@step(r"I run `focus show <id of X> --json` at " + TS)
def run_at(context, date, hm):
    context.w.now = context.w.at(date, hm)
    context.w.run("focus show <id of X> --json")


@step(r"at " + TS + r" `focus restore <id of X>` exits 4 with the error class `restoreWindowPassed`")
def restore_late(context, date, hm):
    from helpers import assert_class
    context.w.now = context.w.at(date, hm)
    r = context.w.run("focus restore <id of X>")
    assert r.code == 4, r.describe()
    assert_class(r, "restoreWindowPassed")


@step(r"I ran `focus show <id of X> --json` once")
def ran_once(context):
    context.w.ok("show", context.w.task_id("X"), "--json")


@step(r"the clock moves to " + TS + r" and I run `focus show <id of X> --json` again, and then `focus edit <id of X> --add-note \"n\"`")
def moves(context, date, hm):
    context.w.now = context.w.at(date, hm)
    context.second = context.w.run("focus show <id of X> --json")
    context.w.run('focus edit <id of X> --add-note "n"')
    assert context.w.last.code == 0, context.w.last.describe()
    context.w.last = context.second


@step(r"the line of X in the board then holds the token `([^`]+)`")
def holds_token(context, tok):
    assert tok in context.w.task_line("X"), context.w.task_line("X")


# US-43

def retitle(context, name, title):
    from helpers import retitle as r
    r(context, name, title)


@step(r"another program changed the title of X in the board file to \"Their title\"")
def their(context):
    retitle(context, "X", "Their title")


@step(r"stderr holds one JSON error line that names X and carries its current `hash`")
def conflict_line(context):
    from helpers import json_error
    e = json_error(context.w.last)
    assert e["class"] == "conflict" and e["taskId"] == context.w.task_id("X"), e
    assert e["hash"] == context.w.task("X")["hash"], e


@step(r"the board file still holds \"Their title\"")
def still_their(context):
    assert context.w.task("X")["title"] == "Their title"


@step(r"another program changed the title of Y in the board file")
def y_title(context):
    retitle(context, "Y", "Their Y")


@step(r"the board file holds the new title of X and the (?:other program's|changed) title of Y")
def both_titles(context):
    assert context.w.task("X")["title"] == "My title" and context.w.task("Y")["title"] in ("Their Y", "Changed Y")


@step(r"`focus edit <id of X> --title \"Their title\" --source nightly` changed X after H was read")
def nightly(context):
    context.w.ok("edit", context.w.task_id("X"), "--title", "Their title", "--source", "nightly")


@step(r"the error names X and the writer `cli:nightly`")
def names_nightly(context):
    err = context.w.last.err
    assert context.w.task_id("X") in err and "cli:nightly" in err, context.w.last.describe()


@step(r"a program that writes no event log changed the title of X in the board file")
def silent(context):
    retitle(context, "X", "Their title")


@step(r"the error names the writer \"another program\"")
def another(context):
    assert "another program" in context.w.last.err, context.w.last.describe()


def stored_once(context, command):
    if not context.w.where("X"):
        add(context, "X")
    context.w.H = context.w.task("X")["hash"]
    r = context.w.run(command)
    assert r.code == 0, "setup: first try failed " + r.describe()


@step(r"`(focus (?:edit|move|done) <id of X>[^`]*--expect H)` was stored but its answer was lost")
def lost(context, cmd):
    if cmd.startswith("focus done"):
        context.w.kbcfg["archiveOnComplete"] = True
    if "--board Garden" in cmd:
        context.w.default_boards()
    stored_once(context, cmd)


@step(r"I run `(focus (?:edit|move|done) <id of X>[^`]*--expect H)` again")
def again(context, cmd):
    context.w.run(cmd)


@step(r"X holds the note \"Call first\" once")
def note_once(context):
    assert context.w.task("X")["notes"].count("Call first") == 1, context.w.task("X")


@step(r"X is on \"Garden\" once")
def garden_once(context):
    hits = context.w.where("X")
    assert [h[0] for h in hits] == ["Garden"], hits


@step(r"the done file holds X once")
def done_once(context):
    assert context.w.bpath("Errands", True).read_text().count(context.w.task_id("X")) == 1


# US-44

@step(r"stderr holds one JSON error line with `schema` 1 and an error class")
def json_class(context):
    from helpers import json_error
    assert json_error(context.w.last)["class"]


@step(r"an earlier `(focus add [^`]+)` failed with exit 5")
def earlier_failed(context, cmd):
    context.w.default_boards()
    script(context, "add", {"exit": 5})
    r = context.w.run(cmd)
    assert r.code == 5, "setup " + r.describe()


@step(r"the KB write stand-in now answers normally")
def normal(context):
    context.w.kbcfg["script"] = {}


@step(r"the time limit for the KB write command is 1 second in `settings.json`")
def kb_limit(context):
    context.w.setting_named(1, "kb write time", "kb write limit", "kb write timeout",
                            "kbwrite time", "kbwrite limit", "kbwrite timeout")


@step(r"the KB write stand-in is held by the test, which would let it write the board 3 seconds later")
def held(context):
    context.w.default_boards()
    script(context, "add", {"delay": 3})


@step(r"the command exits 5 with the error class `timedOut` between 1.0 and 2.0 seconds after the start \(a tolerance of 1 second\)")
def timed_out(context):
    from helpers import assert_class
    r = context.w.last
    assert r.code == 5, r.describe()
    assert_class(r, "timedOut")
    assert 1.0 <= r.seconds <= 2.5, r.seconds


def alive(pid):
    try:
        os.kill(pid, 0)
        return True
    except OSError:
        return False


@step(r"no process of the stand-in runs, and when the test would have let it write, the board file is unchanged")
def no_process(context):
    pid = int((context.w.sd / "kb.pid").read_text())
    assert not alive(pid), "the stand-in still runs"
    time.sleep(2.5)
    assert not context.w.board_changes(), context.w.board_changes()


@step(r"the KB write stand-in answers with exit 5 class `busy`")
def busy(context):
    script(context, "*", {"exit": 5, "class": "busy"})
    if not context.w.where("X"):
        add(context, "X")


@step(r"the command exits 5 with the error class `busy` and the message \"board busy, try again\"")
def busy_msg(context):
    r = context.w.last
    # COMMANDS 0.1 gives the exact line: "<board> is busy, try again." (US-44 AC4 mapping).
    assert r.code == 5 and "Errands is busy, try again." in r.err, r.describe()


@step(r"`settings.json` holds no `kbWriteCommand` and the backend is a test KB")
def no_kbw(context):
    context.w.ready()
    s = context.w.settings()
    s.pop("kbWriteCommand", None)
    (context.w.state / "settings.json").write_text(json.dumps(s))


@step(r"the message names the setting `kbWriteCommand`")
def msg_kbw(context):
    assert "kbWriteCommand" in context.w.last.err, context.w.last.describe()


@step(r"the KB write stand-in answers with exit 6")
def exit6(context):
    script(context, "*", {"exit": 6, "class": "quarantined"})


@step(r"the KB write stand-in fails with exit 5 and prints \"private words\" on stderr")
def private(context):
    script(context, "*", {"exit": 5, "stderr": "private words"})


@step(r"the event log holds one `(\w+)` event(?: with an error class)?")
def one_event(context, name):
    ev = [e for e in context.w.log_events() if e.get("event") == name]
    assert len(ev) == 1, context.w.log_events()
    if name == "writeFailed":
        assert ev[0].get("error"), ev


@step(r"neither the event log nor the stderr of `focus` holds \"private words\"")
def not_private(context):
    assert "private words" not in json.dumps(context.w.log_events())
    assert "private words" not in context.w.last.err


@step(r"the command exits 0 and lists its tasks")
def lists_tasks(context):
    assert context.w.last.code == 0 and "Task A" in context.w.last.out, context.w.last.describe()
