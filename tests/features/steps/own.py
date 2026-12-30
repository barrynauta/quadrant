"""Steps of the own scenarios."""
import datetime as dt
import json
import os
import shlex
import shutil
import subprocess
import time

from behave import step, use_step_matcher
from zoneinfo import ZoneInfo

import stint_standin
import world as W

use_step_matcher("re")

X = "7f3k9x2m4q"
FIXTURE = {
    "Errands": ["## This week",
                "- [ ] Draft the trip budget #important (due 2026-12-24) (dur 45m) (added 2026-12-19) <!-- id:7f3k9x2m4q -->",
                "  Compare the two offers first.", "  - [x] Get the train prices", "  - [ ] Ask about the hotel",
                "  link: https://example.org/offer", "  note: Ask before the 23rd.",
                "- [~] Write the release note #urgent (added 2026-12-20) <!-- id:a1b2c3d4e5 -->",
                "- [ ] Pay the invoice #urgent (due 2026-12-18) (added 2026-12-10) <!-- id:m4n5p6q7r8 -->",
                "- [ ] Call the plumber (added 2026-12-20) <!-- id:c2d3e4f5g6 -->"],
    "Garden": ["- [ ] Prune the roses #urgent (due 2026-12-23) (added 2026-12-15) <!-- id:r5s6t7v8w9 -->"],
}


@step(r"the fixture of the CLI examples")
def fixture(context):
    for b, lines in FIXTURE.items():
        context.w.add_board(b, lines)
    context.w.names["X"] = X
    context.w.ready()


@step(r"focus runs with the arguments ?(.*)")
def runs(context, line):
    w = context.w
    w.ready()
    args = [{"TITLE201": "a" * 201, "ZEROS": "0" * 64}.get(a, a) for a in shlex.split(line)]
    w.before = w.snapshot()
    w.last = w.raw(args)


@step(r"nothing was written")
def nothing_written(context):
    assert not context.w.changed(lambda p: p.name != "state.lock" and p.parent.name != "log"), context.w.last.describe()


@step(r"stderr is empty")
def err_empty(context):
    assert context.w.last.err == "", context.w.last.describe()


def error_of(context):
    from helpers import json_error
    return json_error(context.w.last)


@step(r"the JSON error has the class (\w+)")
def err_class(context, cls):
    assert error_of(context)["class"] == cls, context.w.last.describe()


@step(r"the JSON error carries the field (board|matches)")
def err_field(context, name):
    assert error_of(context).get(name), context.w.last.describe()


@step(r"the JSON error has the field value (\w[\w.]*)")
def err_value(context, value):
    e = error_of(context)
    assert e["class"] == "invalid" and e.get("field") == value, context.w.last.describe()


@step(r"focus add reads the description while stdin is a terminal")
def tty_desc(context):
    context.w.before = context.w.snapshot()
    context.w.run_tty(["add", "A task", "--description", "-"], stdin_tty=True)


@step(r"two boards whose titles differ only by case")
def twin_boards(context):
    w = context.w
    w.add_board("Errands")
    w.add_board("Garden")
    w.ready()
    path = w.kb / "boards.json"
    text = path.read_text()
    # Give Garden the title "ERRANDS", whatever shape boards.json has.
    data = json.loads(text)

    def walk(n, key=None):
        if isinstance(n, dict):
            if n.get("title") == "Garden" or (key == "Garden" and "title" in n):
                n["title"] = "ERRANDS"
            for k, v in n.items():
                walk(v, k)
        elif isinstance(n, list):
            for v in n:
                walk(v)
    walk(data)
    if "ERRANDS" not in json.dumps(data):
        context.scenario.skip("the accepted boards.json shape carries no title")
        return
    path.write_text(json.dumps(data))


def check(r, pattern_key, **values):
    text = W.TEXTS[pattern_key]
    for k, v in values.items():
        text = text.replace("{%s}" % k, v)
    assert r.code == 0 and r.out.splitlines()[0] == text, "expected %r %s" % (text, r.describe())


@step(r"each write of the example prints the text of texts.json")
def texts_of_writes(context):
    w = context.w
    check(w.cli("add", "Buy stamps", "--id", "bbbbbbbbbb", "--board", "Errands"), "done.added",
          id="bbbbbbbbbb", board="Errands", title="Buy stamps")
    check(w.cli("add", "Buy stamps", "--id", "bbbbbbbbbb", "--board", "Errands"), "done.addedExisting",
          id="bbbbbbbbbb", board="Errands")
    check(w.cli("edit", X, "--title", "Draft the budget"), "done.edited", id=X, title="Draft the budget")
    check(w.cli("move", X, "--quadrant", "urgent"), "done.movedQuadrant", id=X, quadrant="Urgent")
    check(w.cli("move", X, "--quadrant", "none"), "done.movedUnsorted", id=X)
    check(w.cli("state", X, "in-progress"), "done.state", id=X, state="in_progress")
    check(w.cli("due", X, "tomorrow"), "done.due", id=X, date="2026-12-22")
    check(w.cli("due", X, "--clear-due"), "done.dueCleared", id=X)
    check(w.cli("plan", X, "--at", "14:00", "--length", "30"), "done.planned", id=X, date="2026-12-21",
          start="14:00", end="14:30")
    check(w.cli("start", X), "done.armed", id=X, start="14:00", end="14:30")
    check(w.cli("disarm", X), "done.disarmed", id=X)
    check(w.cli("unplan", X), "done.unplanned", id=X, date="2026-12-21")
    check(w.cli("done", X), "done.completed", id=X, title="Draft the budget")
    check(w.cli("restore", X), "done.restored", id=X, board="Errands", title="Draft the budget")
    check(w.cli("boards", "hide", "Garden"), "done.boardHidden", board="Garden")
    check(w.cli("boards", "hide", "Garden"), "done.boardAlready", board="Garden", state="hidden")
    check(w.cli("boards", "show", "Garden"), "done.boardShown", board="Garden")


@step(r"the plain task view holds the title, the ids, the quadrant label with its key and the numbered subtasks")
def show_view(context):
    out = context.w.last.out
    lines = out.splitlines()
    assert lines[0] == "Draft the trip budget", out
    for part in (X, "Important (#important)", "45m", "2026-12-24", "Compare the two offers first.",
                 "https://example.org/offer", "Ask before the 23rd."):
        assert part in out, (part, out)
    one = [l for l in lines if "Get the train prices" in l]
    two = [l for l in lines if "Ask about the hotel" in l]
    assert one and "1" in one[0] and two and "2" in two[0], out


@step(r"backend, status and log exit 0 and report no backend")
def no_backend_reads(context):
    w = context.w
    r = w.cli("backend")
    assert r.code == 0 and r.out.strip() == W.TEXTS["backend.none"], r.describe()
    r = w.cli("backend", "--json")
    assert r.code == 0 and r.json() == {"schema": 1, "backend": None, "folder": None}, r.describe()
    r = w.cli("status", "--json")
    assert r.code == 0 and r.json()["backend"] is None, r.describe()
    r = w.cli("log", "--json")
    assert r.code == 0 and r.json()["events"] == [], r.describe()


def keys(obj, names):
    missing = set(names.split()) - set(obj)
    assert not missing, "missing fields %s in %s" % (missing, obj)


@step(r"the JSON of boards, matrix, home, completed, day and status holds the documented fields")
def shapes(context):
    w = context.w
    w.ok("plan", X, "--at", "14:00")

    def get(*a):
        r = w.ok(*a, "--json")
        j = r.json()
        assert j["schema"] == 1, j
        return j
    j = get("boards")
    keys(j, "backend boards")
    keys(j["boards"][0], "id title hidden health")
    j = get("matrix", "Errands")
    keys(j, "board quadrants unsorted hiddenCount")
    keys(j["quadrants"][0], "key label tasks")
    assert [q["key"] for q in j["quadrants"]] == ["#urgent", "#important", "#followup", "#low"], j
    j = get("home")
    keys(j, "quadrants hiddenCount")
    assert [q["key"] for q in j["quadrants"]] == ["#urgent", "#important"], j
    j = get("completed")
    assert j["tasks"] == [] and j["hiddenCount"] == 0, j
    j = get("day")
    keys(j, "date calendar events entries")
    keys(j["entries"][0], "entryId kind taskId board title date start end arm state overlaps")
    j = get("status")
    keys(j, "timer backend folder watching events failedLogAppends versions")
    keys(j["timer"], "state phase ends remaining ref from taskId title lastError")


@step(r"focus adds a task with (title|description|notes|note length|links|subtasks|duration|link length|subtask length|block of notes) at (\d+)")
def add_limit(context, what, n):
    n = int(n)
    w = context.w
    args, stdin = ["add", "Limit task"], None
    if what == "title":
        args = ["add", "t" * n]
    elif what == "description":
        args += ["--description", "-"]
        stdin = "d" * n
    elif what == "notes":
        for i in range(n):
            args += ["--note", "note %d" % i]
    elif what == "note length":
        args += ["--note", "n" * n]
    elif what == "links":
        for i in range(n):
            args += ["--link", "https://example.org/%d" % i]
    elif what == "subtasks":
        for i in range(n):
            args += ["--subtask", "step %d" % i]
    elif what == "link length":
        args += ["--link", "https://example.org/".ljust(n, "a")]
    elif what == "subtask length":
        args += ["--subtask", "s" * n]
    elif what == "block of notes":  # n notes of 1,000 characters
        for i in range(n):
            args += ["--note", "n" * 1000]
    else:
        args += ["--duration", str(n)]
    context.limit = what, n
    w.before = w.snapshot()
    w.last = w.raw(args + ["--json"], stdin=stdin)


def together(w, commands):
    w.ready()
    start = time.monotonic()
    procs = [w.spawn(c) for c in commands]
    res = [w.finish(p) for p in procs]
    return res, time.monotonic() - start


@step(r"five focus add commands run at the same time")
def five(context):
    context.res, context.took = together(context.w, [["add", "Parallel %d" % i, "--board", "Errands", "--json"]
                                                     for i in range(5)])


@step(r"four focus plan commands run at the same time")
def four(context):
    context.ids = [X, "a1b2c3d4e5", "m4n5p6q7r8", "c2d3e4f5g6"]
    context.res, context.took = together(context.w, [["plan", t, "--at", "1%d:00" % i, "--json"]
                                                     for i, t in enumerate(context.ids)])


@step(r"each ends with 0 or busy within 3 seconds")
def zero_or_busy(context):
    for r in context.res:
        assert r.code == 0 or (r.code == 5 and '"busy"' in r.err), r.describe()
    assert context.took <= 3.5, context.took


@step(r"every task reported as added is on the board once")
def all_there(context):
    text = context.w.bpath("Errands").read_text()
    ok = [r for r in context.res if r.code == 0]
    assert ok, "no writer succeeded"
    for r in ok:
        assert text.count("id:" + r.json()["task"]["id"]) == 1, text


@step(r"every planned task reported as planned is on the day")
def all_planned(context):
    ids = [e["taskId"] for e in context.w.day()["entries"]]
    done = [t for t, r in zip(context.ids, context.res) if r.code == 0]
    assert done and all(ids.count(t) == 1 for t in done), (ids, done)


@step(r"another program replaces the Errands board with one that holds one new task")
def replaced(context):
    tmp = context.w.root / "sync.tmp"
    tmp.write_text("- [ ] From the phone <!-- id:bbbbbbbbbb -->\n")
    os.replace(tmp, context.w.bpath("Errands"))


@step(r"focus list shows the new content only")
def new_only(context):
    j = context.w.ok("list", "--board", "Errands", "--json").json()
    assert [t["title"] for t in j["tasks"]] == ["From the phone"], j


@step(r"another program leaves half a task line at the end of the Errands board")
def half(context):
    with open(context.w.bpath("Errands"), "ab") as f:
        f.write(b"- [")
    context.half = context.w.bpath("Errands").read_bytes()


@step(r"focus matrix Errands answers and the half line stays byte for byte")
def half_kept(context):
    r = context.w.cli("matrix", "Errands")
    assert r.code == 0 and "Draft the trip budget" in r.out, r.describe()
    assert context.w.bpath("Errands").read_bytes() == context.half


@step(r"another program writes \"Errands 2.md\" and \"Errands \(conflicted copy\).md\" next to the boards")
def copies(context):
    for n in ("Errands 2.md", "Errands (conflicted copy).md"):
        shutil.copy(context.w.bpath("Errands"), context.w.kb / n)


@step(r"focus boards lists only the boards of boards.json")
def only_listed(context):
    j = context.w.ok("boards", "--json").json()
    assert [b["id"] for b in j["boards"]] == ["Errands", "Garden"], j


@step(r"the day plan file has schema 2")
def day_newer(context):
    context.w.ok("plan", "m4n5p6q7r8", "--at", "15:00")
    p = context.w.state / "day.json"
    d = json.loads(p.read_text())
    d["schema"] = 2
    p.write_text(json.dumps(d))


@step(r"an unknown field in day.json survives the next plan")
def unknown_day(context):
    w = context.w
    w.ok("plan", X, "--at", "14:00")
    p = w.state / "day.json"
    d = json.loads(p.read_text())
    d["futureDayField"] = 7
    p.write_text(json.dumps(d))
    w.ok("plan", "m4n5p6q7r8", "--at", "15:00")
    assert json.loads(p.read_text()).get("futureDayField") == 7, p.read_text()


@step(r"the KB write stand-in answers exit 3 and focus edits a task with its current hash")
def kb_conflict(context):
    w = context.w
    w.kbcfg["script"] = {"*": [{"exit": 3, "class": "conflict"}]}
    w.before = w.snapshot()
    w.last = w.raw(["edit", X, "--title", "Mine", "--expect", w.task(X)["hash"]])


@step(r"list, add, done, plan and day succeed with the network denied")
def offline(context):
    w = context.w
    profile = "(version 1)(allow default)(deny network*)"
    for args in (["list"], ["add", "Offline task"], ["done", "c2d3e4f5g6"], ["plan", X, "--at", "14:00"], ["day"]):
        w.sync_standins()
        p = subprocess.run(["/usr/bin/sandbox-exec", "-p", profile, W.cli_path(), *args], env=w.env(),
                           cwd=w.home, capture_output=True, timeout=30, stdin=subprocess.DEVNULL)
        assert p.returncode == 0, (args, p.returncode, p.stderr.decode())


@step(r"focus status shows 7800 seconds left for a timer that ends at 03:00\+01:00")
def autumn(context):
    w = context.w
    w.default_boards()
    w.ready()
    # 01:50+02:00 is 23:50Z; 03:00+01:00 is 02:00Z: 2 h 10 min of real time.
    w.status_write(state="running", phase="focus", ends="2026-10-25T03:00:00+01:00", started=w.iso(),
                   remaining=1, **{"from": "otherapp"})
    t = w.ok("status", "--json").json()["timer"]
    assert t["remaining"] == 7800, "remaining must count real time: %s" % t


@step(r"a refusal message with escape codes, line breaks and 300 characters is shown on one clean line of at most 200 characters")
def hostile(context):
    w = context.w
    w.idle()
    w.stint["script"] = {"start": [{"kind": "refuse", "exit": 1,
                                    "message": "\x1b[31mbad\u202e\nsecond line " + "z" * 300}]}
    w.ok("plan", X, "--at", "10:00")
    r = w.cli("start", X)
    assert r.code == 7, r.describe()
    lines = r.err_lines()
    assert len(lines) == 1 and "\x1b" not in r.err and "\u202e" not in r.err, r.describe()
    prefix = "focus: Stint refused: "
    assert lines[0].startswith(prefix) and len(lines[0]) - len(prefix) <= 200, r.describe()


@step(r"a task titled \"([^\"]+)\" starts with the title as one argument")
def option_title(context, title):
    w = context.w
    w.idle()
    w.add_task("B", title=title)
    w.ok("plan", w.task_id("B"), "--at", "10:00")
    w.ok("start", w.task_id("B"))
    argv = w.requests("start")[0]
    assert "--" in argv and argv[argv.index("--") + 1:] == [title], argv


@step(r"focus day shows a Quadrant timer whose end passed (\d+) seconds ago as (running|ended)")
def grace(context, seconds, arm):
    w = context.w
    w.ready()
    w.run_timer("X", "10:00", "11:00")
    w.clock("10:20")
    ends = w.now - dt.timedelta(seconds=int(seconds))
    w.status_write(state="running", phase="focus", ends=w.iso(ends), until=w.iso(ends), remaining=0,
                   started=w.iso(w.at("2026-12-21", "10:00")), ref=X, task="Draft the trip budget",
                   **{"from": "quadrant"})
    j = w.ok("day", "--json").json()
    assert [e["arm"] for e in j["entries"] if e["taskId"] == X] == [arm], j


@step(r"a focus start at 10:57 in the slot 10:00 to 11:00 with Stint v1 sends no request and the entry is missed")
def late_v1(context):
    w = context.w
    w.stint["mode"] = "v1"
    w.ready()
    w.idle()
    w.clock("10:57")
    w.ok("plan", X, "--at", "10:00", "--length", "60")
    w.cli("start", X)  # the specs fix no exit code here
    assert not w.requests("start"), w.requests()
    j = w.ok("day", "--json").json()
    assert [e["arm"] for e in j["entries"] if e["taskId"] == X] == ["missed"], j


@step(r"an armed entry moved to now with focus plan waits and no start request is sent")
def armed_waits(context):
    w = context.w
    w.ready()
    w.idle()
    w.clock("08:00")
    w.ok("plan", X, "--at", "14:00")
    w.ok("start", X)
    w.clock("10:05")
    w.other_timer()
    w.ok("plan", X, "--at", "10:00")
    assert not w.requests("start"), w.requests()
    j = w.ok("day", "--json").json()
    assert [e["arm"] for e in j["entries"] if e["taskId"] == X] == ["waiting"], j


@step(r"(\d+) hours pass and the time zone of the Mac is changed to (\S+)")
def later_elsewhere(context, hours, zone):
    w = context.w
    w.tz = zone
    w.now = (w.now + dt.timedelta(hours=int(hours))).astimezone(ZoneInfo(zone))


@step(r"boards.json does not parse")
def broken_boards(context):
    context.w.ready()
    (context.w.kb / "boards.json").write_text("{ not json")


@step(r"the KB write stand-in answers exit (\d) with class (\w+)")
def kb_fails(context, code, cls):
    context.w.kbcfg["script"] = {"*": [{"exit": int(code), "class": cls}]}


@step(r"the task reads back with the whole value")
def whole_value(context):
    what, n = context.limit
    t = context.w.ok("show", context.w.last.json()["task"]["id"], "--json").json()["task"]
    if what == "title":
        assert t["title"] == "t" * n, t
    elif what == "description":
        assert "".join(t["description"]) == "d" * n, len("".join(t["description"]))
    elif what == "notes":
        assert t["notes"] == ["note %d" % i for i in range(n)], t["notes"]
    elif what == "note length":
        assert t["notes"] == ["n" * n], t["notes"]
    elif what == "links":
        assert t["links"] == ["https://example.org/%d" % i for i in range(n)], t["links"]
    elif what == "link length":
        assert t["links"] == ["https://example.org/".ljust(n, "a")], t["links"]
    elif what == "subtasks":
        assert [x["text"] for x in t["subtasks"]] == ["step %d" % i for i in range(n)], t["subtasks"]
    elif what == "subtask length":
        assert [x["text"] for x in t["subtasks"]] == ["s" * n], t["subtasks"]
    else:
        assert t["durationMinutes"] == n, t


@step(r"a write with a source of (\d+) characters is logged as (\S+)")
def long_source(context, n, source):
    w = context.w
    name = "s" * int(n)
    w.ok("add", "Source task", "--source", name)
    j = w.ok("log", "--json").json()
    want = source.replace("NAME", name)
    assert j["events"][0]["source"] == want, j["events"][0]


@step(r"stdout holds the help or the version")
def help_or_version(context):
    assert context.w.last.out.strip(), context.w.last.describe()


@step(r"the command is refused as an id that is too short, and nothing is printed on stdout")
def short_prefix(context):
    r = context.w.last
    assert r.code in (1, 2) and r.out == "" and r.err_lines(), r.describe()


@step(r"task X is planned from 14:00 to 14:30 and the state folder is read only")
def read_only_state(context):
    w = context.w
    w.default_boards()
    w.add_task("X", title="Task X")
    w.plan("X", "14:00", "14:30")
    context.kept = {n: (w.state / n).read_bytes() for n in ("day.json", "settings.json")}
    orig = w.raw

    def raw(*args, **kw):  # read only while the CLI runs
        os.chmod(w.state, 0o500)
        try:
            return orig(*args, **kw)
        finally:
            os.chmod(w.state, 0o700)
    w.raw = raw


@step(r"the command exits 5 and `(day.json|settings.json)` is kept as it was")
def state_kept(context, name):
    r = context.w.last
    assert r.code == 5 and r.err_lines(), r.describe()
    assert (context.w.state / name).read_bytes() == context.kept[name], name


@step(r"the boards of `boards.json` are \"Garden\" and then \"Errands\"")
def reversed_boards(context):
    context.w.add_board("Garden")
    context.w.add_board("Errands")


@step(r"the JSON lists \"Garden\" and then \"Errands\"")
def garden_first(context):
    got = [b["id"] for b in context.w.last.json()["boards"]]
    assert got == ["Garden", "Errands"], got


@step(r"task X is open on \"Errands\" for the short id check")
def short_task(context):
    context.w.default_boards()
    context.w.add_task("X", title="Task X", tid="7f3k9x2m4q")


@step(r"focus show gets the first three characters of the id of X")
def show_short(context):
    context.w.run("focus show " + context.w.task_id("X")[:3])
