"""Settings, backend, shared state and event log steps (US-25, US-46, US-47)."""
import fcntl
import json
import os
import re
import stat
import subprocess
import threading
import time

from behave import step, use_step_matcher

use_step_matcher("re")


def add(context, name, **kw):
    kw.setdefault("title", "Task " + name)
    return context.w.add_task(name, **kw)


@step(r"stderr holds one line that says to set the backend with `focus backend set`")
def says_set(context):
    r = context.w.last
    assert len(r.err_lines()) == 1 and "focus backend set" in r.err, r.describe()


@step(r"`focus backend --json` shows the backend `kb` and that folder")
def shows_backend(context):
    r = context.w.cli("backend", "--json")
    j = r.json()
    assert r.code == 0 and j["backend"] == "kb" and os.path.realpath(j["folder"]) == str(context.w.kb.resolve()), j


@step(r"`settings.json` holds that path as `kbWriteCommand`")
def holds_path(context):
    assert os.path.realpath(context.w.settings()["kbWriteCommand"]) == os.path.realpath(context.w.kbw_path)


@step(r"`focus add \"Buy milk\" --board Errands` then exits 0 and the KB write stand-in received the write")
def then_add(context):
    context.w.configured = True
    r = context.w.run('focus add "Buy milk" --board Errands')
    assert r.code == 0 and [q for q in context.w.kb_requests() if q["op"] == "add"], r.describe()


@step(r"the command exits 5 with the error class `commandMissing` that names the setting `kbWriteCommand` and says the path is not trusted")
def untrusted(context):
    from helpers import assert_class
    r = context.w.last
    assert r.code == 5, r.describe()
    assert_class(r, "commandMissing")
    assert "kbWriteCommand" in r.err and "others may change it" in r.err, r.describe()


@step(r"`settings.json` holds no backend and no `kbWriteCommand`")
def holds_none(context):
    p = context.w.state / "settings.json"
    if p.exists():
        s = json.loads(p.read_text())
        assert not s.get("backend") and not s.get("kbWriteCommand"), s


# `backend set` scenarios run with no backend: the step must not configure it first.


# US-46

@step(r"`day.json` holds one entry of kind task for X on (\S+) with `startMinute` (\d+)")
def day_entry(context, date, minute):
    data = context.w.day_file()
    assert data and data.get("schema") == 1, data
    hits = []

    def walk(n):
        if isinstance(n, dict):
            if n.get("taskId") == context.w.task_id("X") and "startMinute" in n:
                hits.append(n)
            for v in n.values():
                walk(v)
        elif isinstance(n, list):
            for v in n:
                walk(v)
    walk(data)
    assert len(hits) == 1 and hits[0]["kind"] == "task" and hits[0]["startMinute"] == int(minute), data
    assert date in json.dumps(data), data


@step(r"a second process that reads `day.json` shows X at " + r"(\d\d:\d\d)")
def second(context, hm):
    assert context.w.entry("X")["start"] == hm


class Holder:
    """A test helper process that holds `state.lock` (flock, AD-16)."""

    def __init__(self, w):
        w.state.mkdir(mode=0o700, exist_ok=True)
        self.f = open(w.state / "state.lock", "a+")
        fcntl.flock(self.f, fcntl.LOCK_EX)
        w.cleanups.append(self.release)

    def release(self):
        if not self.f.closed:
            fcntl.flock(self.f, fcntl.LOCK_UN)
            self.f.close()


@step(r"a test helper process holds `state.lock`, writes `pollInterval` 120 to `settings.json` and is released by the test 1 second later")
def helper_settings(context):
    context.w.default_boards()
    context.w.ready()
    context.holder = Holder(context.w)
    context.helper = "settings"


@step(r"I run `focus boards hide Garden` while the helper holds the lock")
def while_held(context):
    w = context.w
    w.before = w.snapshot()
    p = w.spawn(["boards", "hide", "Garden"])
    time.sleep(0.3)
    w.settings_put(pollInterval=120)
    time.sleep(0.7)
    context.holder.release()
    w.last = w.finish(p)


@step(r"the command exits 0 after the lock is free")
def free(context):
    assert context.w.last.code == 0, context.w.last.describe()


@step(r"`settings.json` holds `pollInterval` 120 and \"Garden\" in the hidden boards")
def both_kept(context):
    s = context.w.settings()
    assert s.get("pollInterval") == 120, s
    # the key and nesting of the hidden set are not fixed
    assert "Garden" in json.dumps(s), s
    boards = context.w.ok("boards", "--json").json()["boards"]
    assert [b["hidden"] for b in boards if b["id"] == "Garden"] == [True], boards


@step(r"`day.json` holds text that is not JSON")
def bad_day(context):
    context.w.default_boards()
    context.w.ready()
    context.w.state.mkdir(exist_ok=True)
    (context.w.state / "day.json").write_text("this is not json {")


@step(r"the command exits 0 and shows an empty day")
def empty_day(context):
    r = context.w.last
    assert r.code == 0 and "Nothing planned." in r.out, r.describe()


@step(r"the file is renamed to `day.bad-<timestamp>.json`")
def renamed(context):
    bad = list(context.w.state.glob("day.bad-*.json"))
    assert len(bad) == 1 and bad[0].read_text() == "this is not json {", bad


@step(r"`settings.json` has `schema` 2(?: and a backend set)?")
def schema2(context):
    context.w.default_boards()
    context.w.ready()
    context.w.settings_put(schema=2)


@step(r"a test helper process holds `state.lock` until the test releases it after the check")
def helper_hold(context):
    add(context, "X")
    context.w.ready()
    Holder(context.w)


@step(r"the command exits 5 between 2.0 and 3.0 seconds after the start \(a tolerance of 1 second for a loaded machine\), with the error class `busy`")
def busy_time(context):
    from helpers import assert_class
    r = context.w.last
    assert r.code == 5, r.describe()
    assert_class(r, "busy")
    assert 1.95 <= r.seconds <= 3.5, r.seconds


@step(r"the state folder holds 5 files `day.bad-<timestamp>.json`")
def five_bad(context):
    context.w.ready()
    for i in range(1, 6):
        p = context.w.state / ("day.bad-2026120%dT100000.json" % i)
        p.write_text("old %d" % i)
        t = time.time() - (10 - i) * 86400
        os.utime(p, (t, t))


@step(r"the state folder holds 5 `.bad-` files for `day.json`, the oldest one removed")
def five_left(context):
    names = sorted(p.name for p in context.w.state.glob("day.bad-*.json"))
    assert len(names) == 5 and "day.bad-20261201T100000.json" not in names, names


@step(r"`settings.json` holds the unknown field `futureOption` with the value 7")
def future(context):
    context.w.default_boards()
    context.w.ready()
    context.w.settings_put(futureOption=7)


@step(r"`settings.json` still holds `futureOption` 7")
def future_kept(context):
    assert context.w.settings().get("futureOption") == 7, context.w.settings()


@step(r"the file writer seam fails the rename of `day.json`")
def immutable_day(context):
    add(context, "Y")
    context.w.plan("Y", "12:00", "12:30")
    add(context, "X")
    p = context.w.state / "day.json"
    os.chflags(p, stat.UF_IMMUTABLE)
    context.w.cleanups.append(lambda: os.chflags(p, 0))


@step(r"no state folder exists")
def no_state(context):
    context.w.no_backend = True
    context.w.default_boards()
    assert not context.w.state.exists()


@step(r"`settings.json` exists with `schema` 1, the backend `kb` and that folder")
def exists_kb(context):
    s = context.w.settings()
    assert s["schema"] == 1, s
    text = json.dumps(s)
    assert '"kb"' in text and context.w.root.name in text, s


@step(r"`day.json` holds an entry for task X at 10:00")
def entry_x(context):
    context.w.clock("08:00")
    context.w.plan("X", "10:00", "10:30")


@step(r"a test helper process adds an entry for task Y at 11:00 and releases the lock while `focus plan` waits for it")
def helper_y(context):
    w = context.w
    add(context, "Y")
    add(context, "Z")
    p = w.state / "day.json"
    original = p.read_bytes()
    w.plan("Y", "11:00", "11:30")
    context.with_y = p.read_bytes()  # the file as the helper will write it
    p.write_bytes(original)
    context.holder = Holder(w)

    def release():
        time.sleep(0.6)
        tmp = w.state / "day.helper"
        tmp.write_bytes(context.with_y)
        os.replace(tmp, p)
        context.holder.release()
    context.release = threading.Thread(target=release)



@step(r"`day.json` holds the entries of X, Y and Z")
def three_entries(context):
    for n in "XYZ":
        assert context.w.entry(n)


# US-47

@step(r"`focus log --json` lists as its newest event a `write` with `source` `cli:test`, the task id and the task hash")
def newest_write(context):
    r = context.w.cli("log", "--json")
    e = r.json()["events"][0]
    tid = re.search(r"id:(\w{10})", context.w.bpath("Errands").read_text()).group(1)
    t = context.w.cli("show", tid, "--json").json()["task"]
    assert (e["event"], e["source"], e["taskId"], e["hash"]) == ("write", "cli:test", tid, t["hash"]), e


@step(r"no file of the state folder's `log` folder holds \"Private title\"")
def no_private(context):
    files = list((context.w.state / "log").iterdir())
    assert files
    for p in files:
        assert b"Private title" not in p.read_bytes(), p.name


@step(r"the environment variable `FOCUS_SOURCE` is `(\w+)`")
def focus_source(context, v):
    context.w.extra_env["FOCUS_SOURCE"] = v
    add(context, "X")


@step(r"the newest event of `focus log --json` has `source` `(cli:\w+)`(?:, the default label of C13)?")
def newest_source(context, src):
    e = context.w.cli("log", "--json").json()["events"][0]
    assert e["source"] == src, e


@step(r"the newest event has the same `source` as a write made without `--source`")
def same_source(context):
    first = context.w.cli("log", "--json").json()["events"][0]["source"]
    context.w.ok("add", "Plain write")
    second = context.w.cli("log", "--json").json()["events"][0]["source"]
    assert first == second, (first, second)


def event_line(pad=0):
    e = {"t": "2026-12-21T08:00:00+01:00", "event": "write", "source": "cli:cli",
         "taskId": "aaaaaaaaaa", "boardId": "Errands" + "x" * pad, "hash": "0" * 64, "error": None}
    return json.dumps(e, separators=(",", ":")) + "\n"


@step(r"`log/events.jsonl` holds 1,048,500 bytes and `log/events.1.jsonl` exists")
def full_log(context):
    context.w.default_boards()
    context.w.ready()
    d = context.w.state / "log"
    d.mkdir(mode=0o700, exist_ok=True)
    line = event_line()
    total = 1048500
    n = total // len(line) - 1
    rest = total - n * len(line)
    data = line * n + event_line(rest - len(line))
    assert len(data) == total
    (d / "events.jsonl").write_text(data)
    (d / "events.1.jsonl").write_text("EARLIER\n")
    context.old_log = data


@step(r"I run `focus add \"Buy milk\"`, whose event is longer than 76 bytes")
def add_milk(context):
    context.w.run('focus add "Buy milk"')
    assert context.w.last.code == 0, context.w.last.describe()


@step(r"the old `events.jsonl` is now `events.1.jsonl` and the earlier `events.1.jsonl` is gone")
def rotated(context):
    data = (context.w.state / "log" / "events.1.jsonl").read_text()
    assert data.startswith(context.old_log[:200]) and "EARLIER" not in data and len(data) <= 1048576


@step(r"the new `events.jsonl` holds the event of this write")
def new_log(context):
    lines = (context.w.state / "log" / "events.jsonl").read_text().splitlines()
    assert 1 <= len(lines) <= 3 and any(json.loads(l)["event"] == "write" for l in lines), lines


@step(r"the `log` folder of the state folder cannot be written")
def log_ro(context):
    context.w.default_boards()
    context.w.ready()
    d = context.w.state / "log"
    d.mkdir(exist_ok=True)
    for p in d.iterdir():
        p.chmod(0o400)
    d.chmod(0o500)

    def restore():
        d.chmod(0o700)
        for p in d.iterdir():
            p.chmod(0o600)
    context.w.cleanups.append(restore)


@step(r"the command exits 0 and the task is stored")
def stored(context):
    assert context.w.last.code == 0, context.w.last.describe()
    assert "Buy milk" in context.w.bpath("Errands").read_text()


@step(r"`focus status --json` reports 1 failed event log append")
def one_failed(context):
    j = context.w.cli("status", "--json").json()
    assert j["failedLogAppends"] == 1, j


@step(r"the event log holds 10 events")
def ten(context):
    context.w.default_boards()
    for i in range(10):
        context.w.ok("add", "Event %d" % i, "--source", "n%d" % i)


@step(r"the JSON lists the 2 newest events, newest first")
def two_newest(context):
    ev = context.w.last.json()["events"]
    assert [e["source"] for e in ev] == ["cli:n9", "cli:n8"], ev


@step(r"the shared contract suite and the CLI criteria have run on their test folders")
def ran_suite(context):
    add(context, "X")
    for args in (["add", "Task one", "--note", "n"], ["edit", context.w.task_id("X"), "--title", "T"],
                 ["plan", context.w.task_id("X"), "--at", "10:00"], ["start", context.w.task_id("X")],
                 ["stop"], ["done", context.w.task_id("X")]):
        context.w.ok(*args)


@step(r"the credential scan runs over `settings.json`, the event log and the backend files")
def scan(context):
    pat = re.compile(rb"(AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY|sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{30,}"
                     rb"|Bearer [A-Za-z0-9._-]{20,}|\"(password|secret|token|apiKey)\"\s*:)", re.I)
    files = [context.w.state / "settings.json", *(context.w.state / "log").iterdir(), *context.w.kb.iterdir()]
    context.found = [(p.name, m.group(0)) for p in files if p.is_file() for m in pat.finditer(p.read_bytes())]


@step(r"it finds no credential pattern")
def nothing_found(context):
    assert not context.found, context.found


@step(r"calendar access is refused")
def cal_refused(context):
    context.w.calendar = "refused"


@step(r"that event holds no task text")
def no_text(context):
    e = [e for e in context.w.log_events() if e["event"] == "permissionRefused"][0]
    assert set(e) <= {"t", "event", "source", "taskId", "boardId", "hash", "error"}, e


@step(r"a test KB folder and a KB write stand-in file with a path that holds a user name")
def user_path(context):
    import shutil
    d = context.w.root / "jdoe-home"
    d.mkdir(mode=0o700)
    shutil.copy(context.w.kbw_path, d / "kb-write")
    context.w.kbw_path = str(d / "kb-write")
    context.w.no_backend = True
    context.w.add_board("Errands")


@step(r"I run `focus backend set kb <test KB folder> --write-command <that path>` and then `focus log --json`")
def set_and_log(context):
    context.w.run("focus backend set kb <test KB folder> --write-command <that path>")
    assert context.w.last.code == 0, context.w.last.describe()
    context.w.run("focus log --json")


@step(r"the log holds a `backendSwitched` event and a `commandPathSet` event that names the setting `kbWriteCommand`")
def two_events(context):
    ev = context.w.last.json()["events"]
    assert [e for e in ev if e["event"] == "backendSwitched"], ev
    cp = [e for e in ev if e["event"] == "commandPathSet"]
    assert cp and "kbWriteCommand" in json.dumps(cp), ev


@step(r"no event and no log file holds the path text")
def no_path(context):
    for p in (context.w.state / "log").iterdir():
        t = p.read_text()
        assert "jdoe-home" not in t, t


@step(r"stderr holds one JSON error line with the class `(\w+)`")
def json_class_line(context, cls):
    from helpers import json_error
    assert json_error(context.w.last)["class"] == cls, context.w.last.describe()


@step(r"the command exits 4 with an error that says no board is shown and `--board` names one")
def no_shown(context):
    r = context.w.last
    assert r.code == 4 and "No board is shown" in r.err and "--board" in r.err, r.describe()
