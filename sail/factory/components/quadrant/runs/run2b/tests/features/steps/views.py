"""Then steps on the output of read commands."""
import json
import re

from behave import step, use_step_matcher

import world as W
from helpers import COMMANDS

use_step_matcher("re")


def quad_tasks(j, label):
    for q in j["quadrants"]:
        if q["label"].lower() == label.lower():
            return q["tasks"]
    raise AssertionError("no quadrant %s in %s" % (label, j))


def sections(out, headings):
    """Split plain output into blocks by heading lines."""
    res, cur = {}, None
    for l in out.splitlines():
        if l in headings:
            cur = l
            res[cur] = []
        elif cur and l.strip():
            res[cur].append(l)
    return res


def line_with(context, text):
    hits = [l for l in context.w.last.out.splitlines() if text in l]
    assert len(hits) == 1, "expected one line with %r %s" % (text, context.w.last.describe())
    return hits[0]


def listed(context, title):
    return title in context.w.last.out


@step(r"the quadrant important lists C, A and B in that order")
def cab(context):
    pos = [context.w.last.out.find("Task " + n) for n in "CAB"]
    assert -1 not in pos and pos == sorted(pos), context.w.last.describe()
    assert context.w.last.out.find("Important") < pos[0], context.w.last.describe()
    r = context.w.cli("matrix", "Errands", "--json")
    titles = [t["title"] for t in quad_tasks(r.json(), "Important")]
    assert titles == ["Task C", "Task A", "Task B"], titles


@step(r"the tasks of that quadrant come in the order E, D, G, F")
def edgf(context):
    ts = quad_tasks(context.w.last.json(), "Important")
    assert [t["title"] for t in ts] == ["Task E", "Task D", "Task G", "Task F"], ts


@step(r"the task of \"Garden\" is listed before the task of \"Errands\"")
def garden_before(context):
    o = context.w.last.out
    a, b = o.find("Task of Garden"), o.find("Task of Errands")
    assert 0 <= a < b, context.w.last.describe()


@step(r"the line of \"([^\"]+)\" (?:still )?carries the (?:text )?marker `([^`]+)`")
def carries(context, title, marker):
    assert marker in line_with(context, title)


@step(r"the line of \"([^\"]+)\" carries no overdue marker")
def no_marker(context, title):
    assert "overdue" not in line_with(context, title)


@step(r"the output holds no escape sequence")
def no_esc(context):
    assert context.w.last.code == 0, context.w.last.describe()
    assert "\x1b" not in context.w.last.out + context.w.last.err


@step(r"Y is listed before X")
def y_x(context):
    o = context.w.last.out
    assert 0 <= o.find("Task Y") < o.find("Task X"), context.w.last.describe()


@step(r"X carries the marker `\[~\]`")
def x_tilde(context):
    assert "[~]" in line_with(context, "Task X")


@step(r"stdout is one JSON object with `schema` 1 that lists \"Errands\" and then \"Garden\"")
def lists_two(context):
    j = context.w.last.json()
    assert j["schema"] == 1 and [b["id"] for b in j["boards"]] == ["Errands", "Garden"], j


@step(r"neither board is marked hidden")
def neither(context):
    assert all(b["hidden"] is False for b in context.w.last.json()["boards"])


DEFAULT = ["Urgent", "Important", "Follow-up", "Low", "Unsorted"]


@step(r"the output shows each quadrant by its label with its tasks, and an unsorted part with the task without a key")
def each_label(context):
    s = sections(context.w.last.out, DEFAULT)
    assert list(s) == DEFAULT, context.w.last.describe()
    for head, n in zip(DEFAULT, "ABCDE"):
        assert any("Task " + n in l for l in s[head]), (head, context.w.last.out)


@step(r"every task line shows its id")
def ids_shown(context):
    for n in "ABCDE":
        assert context.w.task_id(n) in line_with(context, "Task " + n)


@step(r"the output shows the quadrants of \"Garden\"")
def shows_garden(context):
    r = context.w.last
    assert r.code == 0 and r.out.splitlines()[0] == "Garden", r.describe()
    assert "Garden task" in r.out and "Errand task" not in r.out, r.describe()


@step(r"the list holds the two urgent tasks of \"Errands\" and \"Garden\" only")
def two_urgent(context):
    ts = [t["title"] for q in context.w.last.json()["quadrants"] for t in q["tasks"]]
    assert sorted(ts) == ["Task A", "Task C"], ts


@step(r"the list holds exactly the open tasks of \"Errands\" with the key `#important` due before (\S+)")
def filtered(context, date):
    ts = [t["title"] for t in context.w.last.json()["tasks"]]
    assert ts == ["Task A"], ts


@step(r"the output lists 2 tasks and ends with the line `3 more not shown`")
def limited(context):
    lines = context.w.last.out.splitlines()
    assert lines[-1] == "3 more not shown" and sum("Task number" in l for l in lines) == 2, context.w.last.describe()


@step(r"the JSON holds 2 tasks, `truncated` true and `total` 5")
def limited_json(context):
    j = context.w.last.json()
    assert len(j["tasks"]) == 2 and j["truncated"] is True and j["total"] == 5, j


@step(r"the output shows the title \"New title\"")
def shows_new(context):
    r = context.w.last
    assert r.code == 0 and r.out.splitlines()[0] == "New title", r.describe()


def title_due(context, d):
    return "Task due " + d


@step(r"the task due (\S+) is listed and the task due (\S+) is not(?: listed)?")
def listed_not(context, a, b):
    r = context.w.last
    assert r.code == 0 and "Task due " + a in r.out and "Task due " + b not in r.out, r.describe()


@step(r"the task due (\S+) is listed")
def due_listed(context, d):
    assert context.w.last.code == 0 and listed(context, "Task due " + d), context.w.last.describe()


@step(r"the task due (\S+) is not listed")
def due_not(context, d):
    assert context.w.last.code == 0 and not listed(context, "Task due " + d), context.w.last.describe()


@step(r"the last line is `([^`]+)`")
def last_line(context, text):
    assert context.w.last.out.rstrip("\n").splitlines()[-1] == text, context.w.last.describe()


def all_titles(j):
    ts = list(j.get("tasks", []))
    for q in j.get("quadrants", []):
        ts += q["tasks"]
    ts += j.get("unsorted", [])
    return [t["title"] for t in ts]


@step(r"the overdue task and the task without a date are listed")
def over_undated(context):
    assert sorted(all_titles(context.w.last.json())) == ["Task 2026-12-01", "Task undated"]


@step(r"`hiddenCount` is (\d+)")
def hidden_count(context, n):
    assert context.w.last.json()["hiddenCount"] == int(n), context.w.last.describe()


@step(r"the task is not listed")
def not_listed(context):
    r = context.w.last
    assert r.code == 0, r.describe()
    if r.out.startswith("{"):
        assert all_titles(r.json()) == [], r.describe()
    else:
        assert context.w.task_id(context.w.current) not in r.out, r.describe()


@step(r"the task \"Renew the passport\", due (\S+), is on today's day plan from (\S+) to (\S+)")
def passport_day(context, due, a, b):
    context.w.add_task("Renew the passport", title="Renew the passport", due=due)
    context.w.plan("Renew the passport", a, b)


@step(r"the task \"Renew the passport\", due (\S+), was completed at (\S+) (\S+)")
def passport_done(context, due, date, hm):
    context.w.add_task("P", title="Renew the passport", due=due, state="x",
                       done="%sT%s+01:00" % (date, hm))


@step(r"\"([^\"]+)\" is listed from (\S+) to (\S+)")
def listed_from(context, title, a, b):
    assert "%s-%s" % (a, b) in line_with(context, title)


@step(r"\"Renew the passport\" is listed")
def passport_listed(context):
    assert listed(context, "Renew the passport"), context.w.last.describe()


@step(r"both tasks are listed")
def both(context):
    r = context.w.last
    assert r.code == 0, r.describe()
    for n in "AB":
        assert context.w.task_id(n) in r.out, r.describe()


@step(r"no line reports hidden tasks")
def no_hidden_line(context):
    assert "hidden" not in context.w.last.out, context.w.last.describe()


@step(r"the JSON lists the task due (\S+) and has `hiddenCount` (\d+)")
def json_due(context, d, n):
    j = context.w.last.json()
    assert [t["due"] for t in j["tasks"]] == [d] and j["hiddenCount"] == int(n), j


# boards and matrix

@step(r"`focus boards` lists \"Errands\" and \"Garden\"")
def boards_two(context):
    r = context.w.cli("boards")
    assert r.code == 0 and r.out.splitlines() == ["Errands", "Garden"], r.describe()


@step(r"only \"Errands\" and \"Garden\" are listed")
def only_two(context):
    assert context.w.last.out.splitlines() == ["Errands", "Garden"], context.w.last.describe()


def board_line(out, name):
    hits = [l for l in out.splitlines() if l == name or l.startswith(name + "  ")]
    assert len(hits) == 1, "board %s not listed once: %r" % (name, out)
    return hits[0]


@step(r"all three boards are listed and none is marked `hidden`")
def three_unmarked(context):
    for b in ("Errands", "Garden", "Books"):
        assert "hidden" not in board_line(context.w.last.out, b)


@step(r"`focus boards` (?:still )?marks \"Garden\" as `hidden`")
def marks_hidden(context):
    r = context.w.cli("boards")
    assert "hidden" in board_line(r.out, "Garden"), r.describe()


@step(r"`focus boards` lists \"Garden\" without the `hidden` mark")
def unmarked(context):
    r = context.w.cli("boards")
    assert "hidden" not in board_line(r.out, "Garden"), r.describe()


@step(r"the list holds no task of \"Garden\"")
def none_garden(context):
    ts = [t for q in context.w.last.json()["quadrants"] for t in q["tasks"]]
    assert not [t for t in ts if t["board"] == "Garden"], ts


@step(r"the task is stored on \"Garden\"")
def on_garden(context):
    assert "Prune the roses" in context.w.bpath("Garden").read_text()


@step(r"\"Kitchen\" is listed without the `hidden` mark")
def kitchen(context):
    assert "hidden" not in board_line(context.w.last.out, "Kitchen")


@step(r"`focus day` does not list A")
def day_not_a(context):
    r = context.w.cli("day")
    assert r.code == 0 and context.w.task_id("A") not in r.out, r.describe()


@step(r"the output shows the quadrants by their default labels Urgent, Important, Follow-up and Low, then the unsorted part, each with its task")
def default_labels(context):
    each_label(context)


@step(r"the task is listed under unsorted")
def under_unsorted(context):
    s = sections(context.w.last.out, DEFAULT)
    assert any("Task S" in l for l in s.get("Unsorted", [])), context.w.last.describe()


@step(r"the tasks with the key `#important` are listed under \"Key work\"")
def under_key_work(context):
    s = sections(context.w.last.out, ["Urgent", "Key work", "Follow-up", "Low", "Unsorted"])
    assert any("Task A" in l for l in s.get("Key work", [])), context.w.last.describe()


@step(r"it lists the labels \"Do first\", \"Schedule\", \"Delegate\" and \"Eliminate\", in that order")
def eisen(context):
    j = context.w.last.json()
    assert [q["label"] for q in j["quadrants"]] == ["Do first", "Schedule", "Delegate", "Eliminate"], j


# CLI behaviour

@step(r"no task has the id (\w{10})")
def no_task(context, tid):
    context.w.default_boards()


@step(r"stderr holds one line `\{\"schema\":1,.*`(?: that parses as JSON)?")
def error_line(context):
    r = context.w.last
    lines = r.json_err()
    assert len(lines) == 1 and lines[0]["schema"] == 1, r.describe()
    assert {"class", "message", "taskId"} <= set(lines[0]["error"]), r.describe()


@step(r"tasks with the ids (\w{10}) and (\w{10}) exist")
def two_ids(context, a, b):
    context.w.add_task("X", tid=a, title="Task one")
    context.w.add_task("Y", tid=b, title="Task two")


@step(r"stderr lists both matching ids")
def both_ids(context):
    err = context.w.last.err
    assert "7f3k9x2m4q" in err and "7f3kaa2m4q" in err and len(context.w.last.err_lines()) == 1, err


@step(r"I run each command of I2 with `--help`")
def each_help(context):
    context.helps = {c: context.w.cli(*c.split(), "--help") for c in COMMANDS}


@step(r"each exits 0 and prints its usage on stdout")
def helps_ok(context):
    for c, r in context.helps.items():
        assert r.code == 0 and "USAGE" in r.out and "focus " + c in r.out, (c, r.describe())


@step(r"the command exits 0 and prints the version")
def version(context):
    r = context.w.last
    assert r.code == 0 and re.fullmatch(r"focus \d+(\.\d+)*\S*\n", r.out), r.describe()


def valid_runs(w):
    """Every command of I2 with valid arguments."""
    for n in "ABCD":
        w.add_task(n, title="Task " + n)
    w.ready()
    w.clock("10:00")
    a, b = w.task_id("A"), w.task_id("B")
    return [["boards"], ["boards", "hide", "Garden"], ["boards", "show", "Garden"], ["matrix"], ["home"],
            ["list"], ["show", a], ["add", "Another"], ["edit", a, "--title", "Renamed"],
            ["move", a, "--quadrant", "low"], ["state", a, "in-progress"], ["done", a], ["restore", a],
            ["due", a, "2026-12-30"], ["completed"], ["plan", b, "--at", "10:00"], ["day"],
            ["start", b], ["status"], ["stop"], ["disarm", b], ["unplan", b], ["backend"],
            ["backend", "set", "kb", str(w.kb)], ["log"]]


@step(r"I run every command of I2 with valid arguments and no `--description -`")
def run_all(context):
    import subprocess
    w = context.w
    context.all = []
    for args in valid_runs(w):
        w.sync_standins()
        # stdin is an open pipe that never gets data: a command that reads it hangs.
        p = subprocess.Popen([W.cli_path(), *args], env=w.env(), cwd=w.home, stdin=subprocess.PIPE,
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        try:
            p.wait(timeout=8)
        except subprocess.TimeoutExpired:
            p.kill()
            raise AssertionError("focus %s waited for input" % " ".join(args))
        out, err = p.communicate()
        context.all.append((args, p.returncode, out.decode(), err.decode()))


@step(r"each command ends without reading stdin and without a question")
def no_question(context):
    for args, code, out, err in context.all:
        assert code == 0, (args, code, err)
        assert not out.rstrip().endswith("?") and "[y/n]" not in out.lower(), (args, out)


@step(r"stdout is a terminal and the environment variable `NO_COLOR` is set")
def tty_nocolor(context):
    context.tty_env = {"NO_COLOR": "1"}
    context.w.add_task("A", title="Task A", key="#urgent", due="2026-12-01", state="~")


@step(r"stdout is a terminal")
def tty(context):
    context.tty_env = {}
    context.w.add_task("A", title="Task A", key="#urgent", due="2026-12-01", state="~")


@step(r"stdout is one JSON object with `schema` 1 and `hiddenCount`")
def json_schema(context):
    j = context.w.last.json()
    assert j["schema"] == 1 and "hiddenCount" in j, j


@step(r"every task object holds exactly the fields .*")
def exact_fields(context):
    fields = "id title description due durationMinutes quadrant state added completedAt board notes links subtasks hash".split()
    ts = context.w.last.json()["tasks"]
    assert ts, "no task to check: " + context.w.last.describe()
    for t in ts:
        assert set(t) == set(fields), sorted(t)


@step(r"dates are `YYYY-MM-DD` and `completedAt` is ISO 8601 with offset")
def formats(context):
    for t in context.w.last.json()["tasks"]:
        for k in ("due", "added"):
            assert t[k] is None or re.fullmatch(r"\d{4}-\d\d-\d\d", t[k]), t
        c = t["completedAt"]
        assert c is None or re.fullmatch(r"\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d[+-]\d\d:\d\d", c), t
    # open tasks have no completion time: complete one and read its value back
    tid = context.w.last.json()["tasks"][0]["id"]
    context.w.ok("done", tid)
    seen = []

    def walk(node):
        if isinstance(node, dict):
            if node.get("id") == tid and "completedAt" in node:
                seen.append(node["completedAt"])
            node = list(node.values())
        if isinstance(node, list):
            for x in node:
                walk(x)

    walk(context.w.ok("completed", "--json").json())
    assert seen and re.fullmatch(r"\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d[+-]\d\d:\d\d", seen[0] or ""), seen


@step(r"the JSON carries `gate`, `notices` and `effects`")
def carries_gate(context):
    j = context.w.last.json()
    assert j["schema"] == 1 and j["gate"] in ("unchanged", "changed"), j
    assert isinstance(j["notices"], list) and isinstance(j["effects"], list), j


@step(r"task X is open and the clock reads (\S+) (\S+)")
def open_at(context, date, hm):
    context.w.now = context.w.at(date, hm)
    context.w.add_task("X", title="Task X")


@step(r"I run `focus done <id of X>` twice, the second time at (\S+)")
def done_twice(context, hm):
    context.first = context.w.run("focus done <id of X>")
    context.w.clock(hm)
    context.w.run("focus done <id of X>")


@step(r"both runs exit 0")
def both_zero(context):
    assert context.first.code == 0 and context.w.last.code == 0, context.w.last.describe()


@step(r"`completedAt` is (\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\+\d\d:\d\d)")
def completed_is(context, v):
    r = context.w.last
    if r.out.startswith("{"):
        t = r.json()["task"]
    else:
        t = context.w.cli("show", context.w.task_id("X"), "--json").json()["task"]
    assert t["completedAt"] == v, t
