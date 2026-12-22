"""Given and Then steps about task content."""
import datetime as dt
import json
import re

from behave import step, use_step_matcher

import kbfile as kf

use_step_matcher("re")


def add(context, name, **kw):
    kw.setdefault("title", "Task " + name)
    return context.w.add_task(name, **kw)


def task_lines(context, board="Errands"):
    return [l for l in context.w.bpath(board).read_text().splitlines() if l.startswith("- [")]


def the_json_task(context):
    j = context.w.last.json()
    assert j.get("schema") == 1 and "task" in j, context.w.last.describe()
    return j["task"]


def show(context, name=None, tid=None):
    r = context.w.cli("show", tid or context.w.task_id(name or context.w.current), "--json")
    assert r.code == 0, r.describe()
    return r.json()["task"]


def new_id_of_last(context):
    return the_json_task(context)["id"]


@step(r"(?:" r"the task line on the board holds the token `([^`]+)`|the task line holds `([^`]+)`" r")")
def line_token(context, a=None, b=None):
    tok = a or b
    if context.w.last.args[0] == "add":
        line = task_lines(context)[-1]
    else:
        line = context.w.task_line()
    assert tok in line, "%r not in %r" % (tok, line)


@step(r"the JSON task has `durationMinutes` (\w+)")
def json_dur(context, v):
    assert the_json_task(context)["durationMinutes"] == (None if v == "null" else int(v))


@step(r"the task line holds no `\(dur` token")
def no_dur_tok(context):
    assert "(dur" not in context.w.task_line()


@step(r"the task line still holds `([^`]+)`")
def still_holds(context, tok):
    assert tok in context.w.task_line(), context.w.task_line()


# show, list and JSON

@step(r"the task object holds `id`.*")
def fields14(context):
    fields = "id title description due durationMinutes quadrant state added completedAt board notes links subtasks hash".split()
    assert set(the_json_task(context)) == set(fields), sorted(the_json_task(context))


@step(r"`hash` is `([0-9a-f]+)`")
def hash_is(context, h):
    assert the_json_task(context)["hash"] == h


# X of US-45 and US-40

@step(r"the board \"Errands\" holds the heading `## This week`, a blank line, the prose line `Remember the bins.`, the line `- \[\?\] odd line` and task X")
def prose(context):
    context.w.names["X"] = "7f3k9x2m4q"
    context.w.add_board("Errands", ["## This week", "", "Remember the bins.", "- [?] odd line",
                                    "- [ ] Task X <!-- id:7f3k9x2m4q -->"])
    context.w.current = "X"


@step(r"the heading, the blank line, the prose line and the `- \[\?\]` line are byte for byte as before, in the same place")
def prose_kept(context):
    data = context.w.bpath("Errands").read_bytes()
    assert data.startswith(b"## This week\n\nRemember the bins.\n- [?] odd line\n"), data
    assert b"New title" in data


@step(r"the board \"Errands\" holds the line `- \[\?\] odd line` as its line 4")
def odd4(context):
    context.w.add_board("Errands", ["## This week", "- [ ] Task A <!-- id:aaaaaaaaaa -->", "", "- [?] odd line"])


@step(r"stderr holds one warning line that names the board \"Errands\" and line 4")
def warn4(context):
    lines = context.w.last.err_lines()
    assert len(lines) == 1 and "Errands" in lines[0] and "line 4" in lines[0], context.w.last.describe()


@step(r"the line of X is `([^`]+)`")
def line_is(context, line):
    assert context.w.task_line("X") == line, context.w.task_line("X")


@step(r"task X has the child lines `([^`]+)` and `([^`]+)` in that order")
def children(context, a, b):
    add(context, "X", children=[a.strip(), b.strip()])


@step(r"the child lines of X are `([^`]+)`, `([^`]+)` and `([^`]+)`, in that order")
def children_are(context, a, b, c):
    assert context.w.block("X")[1:] == [a, b, c], context.w.block("X")


@step(r"the file of the board \"Errands\" starts with a byte order mark(?: and the hash of the file is noted)?")
def bom(context):
    context.w.default_boards()
    p = context.w.bpath("Errands")
    p.write_bytes(b"\xef\xbb\xbf- [ ] Task A <!-- id:aaaaaaaaaa -->\n")
    context.w.noted = {p: p.read_bytes()}


@step(r"the file is unchanged")
def file_unchanged(context):
    for p, data in context.w.noted.items():
        assert p.read_bytes() == data, p.name
    assert not context.w.board_changes()


def board_entry(context, board):
    j = context.w.last.json()
    hits = [b for b in j["boards"] if b["id"] == board]
    assert hits, "board %s not listed %s" % (board, context.w.last.describe())
    return hits[0]


@step(r"(?:the board )?\"([^\"]+)\" is listed with (?:the )?health `(\w+)`")
def health(context, board, h):
    assert board_entry(context, board)["health"] == h, context.w.last.describe()


@step(r"the file of the board \"Errands\" holds bytes that are not valid UTF-8")
def bad_utf8(context):
    context.w.default_boards()
    context.w.bpath("Errands").write_bytes(b"- [ ] Task \xff\xfe <!-- id:aaaaaaaaaa -->\n")


@step(r"the file of the board \"Errands\" has CRLF line ends and no final newline")
def crlf(context):
    context.w.default_boards()
    context.w.names["X"] = "7f3k9x2m4q"
    context.w.current = "X"
    p = context.w.bpath("Errands")
    p.write_bytes(b"## Head\r\n- [ ] Task X <!-- id:7f3k9x2m4q -->\r\n- [ ] Task A <!-- id:aaaaaaaaaa -->")
    context.crlf = p.read_bytes()


@step(r"every line other than the line of X is byte for byte as before, with CRLF ends")
def crlf_kept(context):
    data = context.w.bpath("Errands").read_bytes()
    lines = data.split(b"\r\n")
    assert len(lines) == 3 and lines[0] == b"## Head" and lines[2] == b"- [ ] Task A <!-- id:aaaaaaaaaa -->", data
    assert b"New title" in lines[1], data


@step(r"the file still has no final newline")
def no_final(context):
    assert not context.w.bpath("Errands").read_bytes().endswith(b"\n")


@step(r"the file of the board \"Errands\" is 21 MB")
def big(context):
    context.w.default_boards()
    with open(context.w.bpath("Errands"), "w") as f:
        chunk = "x" * 1023 + "\n"
        for _ in range(21 * 1024 + 1):
            f.write(chunk)


@step(r"the board \"Errands\" holds 501 tasks")
def many(context):
    context.w.default_boards()
    context.w.bpath("Errands").write_text("".join(
        "- [ ] Item %d <!-- id:%s -->\n" % (i, kf.new_id()) for i in range(501)))


@step(r"the command exits 0 and lists every task")
def lists_all(context):
    r = context.w.last
    assert r.code == 0, r.describe()[:300]
    assert len(re.findall(r"\bItem \d+\b", r.out)) == 501


@step(r"stderr holds one warning line about the capacity of \"Errands\"")
def cap(context):
    lines = context.w.last.err_lines()
    assert len(lines) == 1 and "Errands" in lines[0] and "500" in lines[0], context.w.last.err


@step(r"the backend holds 11 boards")
def eleven(context):
    for i in range(11):
        context.w.add_board("Board%02d" % i)


@step(r"the command exits 0 and lists all 11")
def lists_11(context):
    r = context.w.last
    assert r.code == 0 and all("Board%02d" % i in r.out for i in range(11)), r.describe()


@step(r"stderr holds one warning line about the number of boards")
def warn_boards(context):
    lines = context.w.last.err_lines()
    assert len(lines) == 1 and "11 boards" in lines[0], context.w.last.describe()


@step(r"the done file of \"Errands\" holds 20,001 tasks")
def done_many(context):
    context.w.default_boards()
    context.w.bpath("Errands", True).write_text("".join(
        "- [x] Old %d (done 2026-01-01T10:00+01:00) <!-- id:%s -->\n" % (i, kf.new_id()) for i in range(20001)))


@step(r"stderr holds one warning line about the done file of \"Errands\"")
def warn_done(context):
    lines = context.w.last.err_lines()
    assert len(lines) == 1 and "done file" in lines[0] and "Errands" in lines[0], context.w.last.describe()


@step(r"the board \"Errands\" holds version 0 lines for tasks X and Y")
def v0xy(context):
    context.w.names.update(X="7f3k9x2m4q", Y="aaaaaaaaaa")
    context.w.current = "X"
    context.y_line = "- [ ] Task Y (added 2026-12-01 via phone) #low <!-- id:aaaaaaaaaa -->"
    context.w.add_board("Errands", ["- [ ] Task X (added 2026-12-01 via phone) #urgent <!-- id:7f3k9x2m4q -->",
                                    context.y_line])


@step(r"the line of X follows the version 1 grammar of I3")
def v1_line(context):
    line = context.w.task_line("X")
    assert re.fullmatch(r"- \[ \] New title( (#[\w-]+|\([^()]*\)))* <!-- id:7f3k9x2m4q -->", line), line
    assert "via phone)" not in line or "(added 2026-12-01 via phone)" not in line, line


@step(r"the line of Y is byte for byte as before")
def y_same(context):
    assert context.w.task_line("Y") == context.y_line


def format_board(context, v, mark):
    context.w.default_boards()
    context.w.bpath("Errands").write_text("<!-- quadrant-board-format: %s -->\n- [ ] Task A%s\n" % (v, mark))


@step(r"the board \"Errands\" starts with `<!-- quadrant-board-format: (\d) -->`")
def fmt(context, v):
    format_board(context, v, " <!-- id:aaaaaaaaaa -->")


@step(r"the board \"Errands\" starts with `<!-- quadrant-board-format: (\d) -->` and holds a task without an id")
def fmt_noid(context, v):
    format_board(context, v, "")


@step(r"the first line is still `([^`]+)`")
def first_line(context, line):
    assert context.w.bpath("Errands").read_text().splitlines()[0] == line
    if "AC_US-45_AC14" in context.scenario.effective_tags:
        assert context.w.last.code == 0, context.w.last.describe()
        assert "- [ ] Buy milk" in context.w.bpath("Errands").read_text()


# US-38

@step(r"the board \"Errands\" holds the line `- \[ \] Water the plants` without an id mark")
def water(context):
    context.w.add_board("Errands", ["- [ ] Water the plants"])


def only_task(context):
    ts = context.w.last.json()["tasks"]
    assert len(ts) == 1, context.w.last.describe()
    return ts[0]


@step(r"the task has an `id` of 10 characters from the I3 id grammar")
def has_id(context):
    t = only_task(context)
    assert t["id"] and kf.ID_RE.fullmatch(t["id"]), t


@step(r"the line in the board file now ends with `<!-- id:<that id> -->`")
def ends_mark(context):
    assert task_lines(context)[0].endswith("<!-- id:%s -->" % only_task(context)["id"])


@step(r"`focus list --json` has given the task \"Water the plants\" its id")
def gave_id(context):
    context.w.add_board("Errands", ["- [ ] Water the plants"])
    r = context.w.cli("list", "--json")
    assert r.code == 0, r.describe()
    context.first_id = r.json()["tasks"][0]["id"]
    assert context.first_id


@step(r"the task has the same id")
def same_id(context):
    assert only_task(context)["id"] == context.first_id


@step(r"the board \"Errands\" holds no task with the id (\w{10})")
def no_such_id(context, tid):
    context.w.default_boards()


@step(r"the task line ends with `<!-- id:(\w{10}) -->`")
def ends_id(context, tid):
    assert task_lines(context)[-1].endswith("<!-- id:%s -->" % tid)


@step(r"the JSON task has `id` (\w{10})")
def json_id(context, tid):
    assert the_json_task(context)["id"] == tid


@step(r"the JSON task has an `id` of 10 characters from the I3 id grammar")
def json_new_id(context):
    assert kf.ID_RE.fullmatch(the_json_task(context)["id"] or "")


@step(r"the task line ends with that id mark")
def ends_that(context):
    assert task_lines(context)[-1].endswith("<!-- id:%s -->" % new_id_of_last(context))


@step(r"the only task whose id starts with `7f3k` has the id (\w{10})")
def only_prefix(context, tid):
    add(context, "X", tid=tid)


@step(r"the command exits 0 with the task (\w{10})")
def exits_task(context, tid):
    assert context.w.last.code == 0, context.w.last.describe()
    assert the_json_task(context)["id"] == tid


SAME = "- [ ] Twin task <!-- id:7f3k9x2m4q -->"


def both_boards(context, a, b, newer="Garden"):
    import os
    context.w.add_board("Errands", [a])
    context.w.add_board("Garden", [b])
    context.w.names["X"] = "7f3k9x2m4q"
    now = __import__("time").time()
    for board in ("Errands", "Garden"):
        t = now if board == newer else now - 3600
        os.utime(context.w.bpath(board), (t, t))


@step(r"the id (\w{10}) is open on both \"Errands\" and \"Garden\" after an interrupted move")
def interrupted(context, tid):
    add(context, "X", tid=tid, title="Moved task")
    context.w.add_board("Garden")
    context.w.kbcfg["script"] = {"move": [{"crash": True}, {}]}
    r = context.w.cli("move", tid, "--board", "Garden")
    assert r.code == 5, "setup: the crashed move did not fail " + r.describe()
    assert context.w.kb_requests(), "setup: no move request"


@step(r"the move journal in `day.json` names \"Garden\" as the target")
def journal(context):
    text = json.dumps(context.w.day_file())
    assert "Garden" in text and "7f3k9x2m4q" in text, "no move journal entry in day.json: " + text


@step(r"the task (\w{10}) is listed once, on \"Garden\"")
def once_garden(context, tid):
    ts = [t for t in context.w.last.json()["tasks"] if t["id"] == tid]
    assert len(ts) == 1 and ts[0]["board"] == "Garden", ts


@step(r"the file of \"Errands\" no longer holds it")
def errands_gone(context):
    assert "7f3k9x2m4q" not in context.w.bpath("Errands").read_text()


@step(r"the id (\w{10}) is open on both \"Errands\" and \"Garden\" with different titles")
def differ(context, tid):
    both_boards(context, "- [ ] First title <!-- id:%s -->" % tid, "- [ ] Second title <!-- id:%s -->" % tid)


@step(r"no move journal entry names it, and the file of \"Garden\" was changed last")
def no_journal(context):
    pass


@step(r"the task on \"Errands\" keeps (\w{10})")
def keeps(context, tid):
    ts = [t for t in context.w.last.json()["tasks"] if t["board"] == "Errands"]
    assert [t["id"] for t in ts] == [tid], ts


@step(r"the task on \"Garden\" has a new id")
def garden_new(context):
    ts = [t for t in context.w.last.json()["tasks"] if t["board"] == "Garden"]
    assert len(ts) == 1 and ts[0]["id"] and ts[0]["id"] != "7f3k9x2m4q", ts


@step(r"stderr holds one notice line that names both tasks")
def notice_both(context):
    lines = context.w.last.err_lines()
    ts = context.w.last.json()["tasks"]
    other = [t["id"] for t in ts if t["board"] == "Garden"][0]
    assert len(lines) == 1 and "7f3k9x2m4q" in lines[0] and other in lines[0], context.w.last.describe()


@step(r"the id (\w{10}) is on both \"Errands\" and \"Garden\" with identical lines, the file of \"Garden\" changed last, and no journal entry")
def identical(context, tid):
    both_boards(context, SAME, SAME)


@step(r"the task is listed once, on \"Garden\"")
def once_g(context):
    once_garden(context, "7f3k9x2m4q")


@step(r"the board \"Errands\" holds a task without an id")
def without_id(context):
    context.w.add_board("Errands", ["- [ ] Task without id"])


@step(r"the KB write stand-in answers `assignIds` with exit 5 class `busy`")
def assign_busy(context):
    context.w.kbcfg["script"] = {"assignIds": [{"exit": 5, "class": "busy"}]}


@step(r"the command exits 0 and lists the task without an id")
def lists_noid(context):
    assert context.w.last.code == 0, context.w.last.describe()
    assert only_task(context)["id"] is None


@step(r"two programs read the board \"Errands\" with a task without an id at the same moment")
def two_read(context):
    context.w.add_board("Errands", ["- [ ] Task without id"])
    context.w.ready()


@step(r"both give the task an id")
def both_give(context):
    w = context.w
    w.kbcfg["script"] = {"assignIds": [{"delay": 0.5}]}
    w.before = w.snapshot()
    procs = [w.spawn(["list", "--board", "Errands", "--json"]) for _ in range(2)]
    context.both = [w.finish(p) for p in procs]


@step(r"the board holds one id mark for the task")
def one_mark(context):
    assert context.w.bpath("Errands").read_text().count("<!-- id:") == 1


@step(r"both programs then show that same id")
def both_same(context):
    tid = re.search(r"id:(\w{10})", context.w.bpath("Errands").read_text()).group(1)
    for r in context.both:
        assert r.code == 0, r.describe()
    r = context.w.cli("list", "--board", "Errands", "--json")
    assert r.json()["tasks"][0]["id"] == tid
    for r in context.both:
        assert r.json()["tasks"][0]["id"] == tid, r.describe()


@step(r"the board \"Errands\" held task X with the id (\w{10})")
def held(context, tid):
    add(context, "X", tid=tid)
    context.w.ok("list")


@step(r"another program rewrote the line of X without its id mark")
def stripped(context):
    context.w.bpath("Errands").write_text("- [ ] Task X\n")


@step(r"the rewritten line gets a new id")
def new_line_id(context):
    t = only_task(context)
    assert t["id"] and t["id"] != "7f3k9x2m4q", t


@step(r"no task with the id (\w{10}) is listed")
def not_listed_id(context, tid):
    assert tid not in [t["id"] for t in context.w.last.json()["tasks"]]


# US-39

@step(r"the clock reads (\S+) (\S+) and \"Errands\" is the first shown board")
def first_board(context, date, hm):
    context.w.now = context.w.at(date, hm)
    context.w.default_boards()


@step(r"the JSON task has `board` Errands, `quadrant` null, `state` open and `added` (\S+)")
def added_json(context, d):
    t = the_json_task(context)
    assert (t["board"], t["quadrant"], t["state"], t["added"]) == ("Errands", None, "open", d), t


@step(r"the board \"Errands\" ends with a line `(- \[ \] [^`]+)`")
def ends_with(context, line):
    line = line.replace("<id>", new_id_of_last(context))
    assert context.w.bpath("Errands").read_text().splitlines()[-1] == line


@step(r"the clock reads (\S+) (\S+) and the board \"Errands\" exists")
def clock_board(context, date, hm):
    context.w.now = context.w.at(date, hm)
    context.w.default_boards()


@step(r"I run `(focus add [^`]+)` with \"([^\"]+)\" on stdin")
def add_stdin(context, cmd, text):
    context.w.run(cmd, stdin=text + "\n")


@step(r"I run `(focus add [^`]+)` with the stdin lines \"([^\"]+)\" and \"([^\"]+)\"")
def add_stdin2(context, cmd, a, b):
    context.w.run(cmd, stdin=a + "\n" + b + "\n")


@step(r"`focus show <id> --json` returns `quadrant` `#important`.*")
def show_all(context):
    t = show(context, tid=new_id_of_last(context))
    assert t["quadrant"] == "#important" and t["due"] == "2026-12-22" and t["durationMinutes"] == 45, t
    assert t["description"] == ["Leave before nine"] and t["notes"] == ["window seat"], t
    assert t["links"] == ["https://example.org/trains"], t
    assert t["subtasks"] == [{"text": "Compare prices", "done": False}], t


@step(r"the board holds the task line followed by the child lines .*")
def child_lines(context):
    lines = context.w.bpath("Errands").read_text().splitlines()
    i = [n for n, l in enumerate(lines) if "Book the train" in l][0]
    assert lines[i + 1:] == ["  Leave before nine", "  - [ ] Compare prices",
                             "  link: https://example.org/trains", "  note: window seat"], lines


@step(r"the board \"Errands\" already holds the task (\w{10}) added by an earlier `([^`]+)`")
def already(context, tid, cmd):
    context.w.default_boards()
    r = context.w.run(cmd)
    assert r.code == 0, r.describe()


@step(r"the command exits 0 with the stored task")
def stored(context):
    assert context.w.last.code == 0, context.w.last.describe()
    assert the_json_task(context)["title"] == "Book the train"


@step(r"the board holds one task with the id (\w{10})")
def one_with(context, tid):
    assert sum(1 for l in task_lines(context) if tid in l) == 1


@step(r"I run `focus add` with a title of (\d+) characters")
def add_long(context, n):
    context.w.ready()
    context.w.before = context.w.snapshot()
    context.w.last = context.w.raw(["add", "a" * int(n)])


@step(r"I run `focus add` with a title that holds a line break")
def add_break(context):
    context.w.ready()
    context.w.before = context.w.snapshot()
    context.w.last = context.w.raw(["add", "two\nlines"])


@step(r"I run `focus add` with a title that holds the escape character U\+001B")
def add_esc(context):
    context.w.ready()
    context.w.before = context.w.snapshot()
    context.w.last = context.w.raw(["add", "red \x1b[31m title"])


@step(r"I run `focus add \"Read the docs\"` with 51 `--note` options")
def add_notes(context):
    context.w.ready()
    context.w.before = context.w.snapshot()
    args = ["add", "Read the docs"]
    for i in range(51):
        args += ["--note", "n%d" % i]
    context.w.last = context.w.raw(args)


@step(r"the board \"Errands\" holds 3 task lines")
def three_lines(context):
    for n in "ABC":
        add(context, n)


@step(r"the board holds 4 task lines")
def four_lines(context):
    assert len(task_lines(context)) == 4, task_lines(context)


@step(r"`focus show <id> --json` returns the task with `quadrant` null")
def q_null(context):
    tid = re.search(r"Plan the party.*id:(\w{10})", context.w.bpath("Errands").read_text()).group(1)
    assert show(context, tid=tid)["quadrant"] is None


@step(r"the JSON task has the title \"([^\"]+)\" and `due` null")
def title_due_null(context, title):
    t = the_json_task(context)
    assert t["title"] == title and t["due"] is None, t


@step(r"the task line holds the escaped token `([^`]+)`")
def escaped(context, tok):
    assert tok in task_lines(context)[-1], task_lines(context)[-1]


@step(r"`focus show <id> --json` returns the title \"([^\"]+)\" and `quadrant` null")
def show_title(context, title):
    tid = re.search(r"id:(\w{10})", task_lines(context)[-1]).group(1)
    t = show(context, tid=tid)
    assert t["title"] == title and t["quadrant"] is None, t


@step(r"no configured quadrant has the key `#someday`")
def no_someday(context):
    context.w.default_boards()


@step(r"the KB backend with the KB write stand-in")
def kb_backend(context):
    context.w.default_boards()


@step(r"the KB write stand-in receives the title \"--help\" inside its JSON request")
def got_help(context):
    reqs = [r for r in context.w.kb_requests() if r["op"] == "add"]
    assert reqs and reqs[-1]["fields"]["title"] == "--help", context.w.kb_requests()
    assert "--help" not in reqs[-1]["argv"], reqs[-1]["argv"]


# US-40

@step(r"the JSON task has the title \"([^\"]+)\" and a new `hash`")
def new_hash(context, title):
    t = the_json_task(context)
    assert t["title"] == title and t["hash"] != context.w.H, t


@step(r"only the line of X changed in the board file")
def only_line(context):
    p = context.w.bpath("Errands")
    before = context.w.before[str(p)].decode().splitlines()
    after = p.read_text().splitlines()
    diff = [(a, b) for a, b in zip(before, after) if a != b]
    assert len(before) == len(after) and len(diff) == 1 and "Pay the rent" in diff[0][1], diff


@step(r"task X has a due date, notes, links and subtasks")
def full_x(context):
    add(context, "X", due="2026-12-30", children=["Keep this line", "- [ ] One",
                                                   "link: https://example.org/a", "note: n"])


@step(r"the JSON task has `due` null and empty `notes`, `links` and `subtasks`")
def cleared(context):
    t = the_json_task(context)
    assert t["due"] is None and t["notes"] == [] and t["links"] == [] and t["subtasks"] == [], t


@step(r"the board holds the line of X without a `\(due` token and without child lines other than description lines")
def cleared_board(context):
    blk = context.w.block("X")
    assert "(due" not in blk[0] and blk[1:] == ["  Keep this line"], blk


@step(r"task X (?:has no quadrant key|is open|exists)")
def open_x(context):
    add(context, "X")


@step(r"the line of X carries `(#[\w-]+)`")
def carries(context, key):
    assert key in context.w.task_line("X").split(), context.w.task_line("X")


@step(r"`focus matrix Errands` lists X under (?:the quadrant )?(\w+)")
def matrix_under(context, quad):
    r = context.w.cli("matrix", "Errands", "--json")
    assert r.code == 0, r.describe()
    j = r.json()
    tid = context.w.task_id("X")
    if quad == "unsorted":
        ids = [t["id"] for t in j["unsorted"]]
    else:
        ids = [t["id"] for q in j["quadrants"] if q["label"].lower() == quad for t in q["tasks"]]
    assert tid in ids, j


@step(r"task X carries the key `#important`")
def carries_important(context):
    add(context, "X", key="#important")


@step(r"the line of X carries no key token")
def no_key(context):
    assert not re.search(r" #[\w-]+", context.w.task_line("X")), context.w.task_line("X")


@step(r"task X with the id (\w{10}) is on the board \"Errands\"")
def x_id(context, tid):
    add(context, "X", tid=tid)


@step(r"`focus list --board Garden --json` lists X with the id (\w{10})")
def garden_list(context, tid):
    r = context.w.cli("list", "--board", "Garden", "--json")
    assert [t["id"] for t in r.json()["tasks"]] == [tid], r.describe()


@step(r"the file of \"Errands\" no longer holds X")
def errands_no_x(context):
    assert context.w.task_id("X") not in context.w.bpath("Errands").read_text()


@step(r"the line of X starts with `(- \[.\])`")
def starts(context, s):
    assert context.w.task_line("X").startswith(s), context.w.task_line("X")


@step(r"the command exits 0 and the line of X starts with `(- \[.\])`")
def exits_starts(context, s):
    assert context.w.last.code == 0, context.w.last.describe()
    starts(context, s)


@step(r"the JSON task has `state` (\w+)")
def json_state(context, s):
    assert the_json_task(context)["state"] == s, the_json_task(context)


@step(r"`focus matrix Errands` shows X with the marker `\[~\]`")
def marker(context):
    r = context.w.cli("matrix", "Errands")
    line = [l for l in r.out.splitlines() if context.w.task_id("X") in l]
    assert line and "[~]" in line[0], r.describe()


@step(r"task X is in progress")
def in_progress(context):
    add(context, "X", state="~")


@step(r"task X is due (\d{4}-\d\d-\d\d)")
def x_due(context, d):
    add(context, "X", due=d)


@step(r"the clock reads (\S+) (\S+) and task X is due (\S+)")
def x_due_clock(context, date, hm, d):
    context.w.now = context.w.at(date, hm)
    add(context, "X", due=d)


@step(r"the line of X carries `\(due ([\d-]+)\)`")
def carries_due(context, d):
    assert "(due %s)" % d in context.w.task_line("X"), context.w.task_line("X")


@step(r"the line of X carries no `\(due` token")
def no_due(context):
    assert "(due" not in context.w.task_line("X")


@step(r"task X has the subtasks \"One\" and \"Two\", both open")
def two_sub(context):
    add(context, "X", children=["- [ ] One", "- [ ] Two"])


@step(r"the child line `  - \[x\] Two` is in the board file")
def two_ticked(context):
    assert "  - [x] Two" in context.w.block("X")


@step(r"the subtask \"One\" stays open")
def one_open(context):
    assert "  - [ ] One" in context.w.block("X")


@step(r"task X has 2 subtasks")
def two_any(context):
    add(context, "X", children=["- [ ] One", "- [ ] Two"])


@step(r"I run `focus edit <id of X>` with a title that holds a line break")
def edit_break(context):
    context.w.ready()
    context.w.before = context.w.snapshot()
    context.w.last = context.w.raw(["edit", context.w.task_id("X"), "--title", "two\nlines"])


@step(r"task X has the note \"Ask first\"")
def ask_first(context):
    add(context, "X", children=["note: Ask first"])


@step(r"the child lines of X hold `  note: Ask first` and then `  note: Bring the receipt`")
def notes_order(context):
    assert context.w.block("X")[1:] == ["  note: Ask first", "  note: Bring the receipt"], context.w.block("X")


@step(r"task X has the subtasks \"One\", ticked, and \"Two\", open, and no link")
def one_ticked(context):
    add(context, "X", children=["- [x] One", "- [ ] Two"])


@step(r"the child lines of X hold `  - \[ \] One`, `  - \[ \] Two` and `  - \[ \] Three` in that order")
def three_subs(context):
    subs = [l for l in context.w.block("X") if l.startswith("  - [")]
    assert subs == ["  - [ ] One", "  - [ ] Two", "  - [ ] Three"], subs


@step(r"the child lines of X hold `  link: https://example.org/a`")
def has_link(context):
    assert "  link: https://example.org/a" in context.w.block("X")


# US-41

@step(r"the list holds exactly \"Kitchen\", \"Bikes\" and \"Choir\", in that order")
def three_named(context):
    assert [b["title"] for b in context.w.last.json()["boards"]] == ["Kitchen", "Bikes", "Choir"]


@step(r"the line of S is unchanged and still carries `#someday`")
def s_same(context):
    assert context.w.task_line("S") == "- [ ] Task S #someday <!-- id:ssssssssss -->"
    assert context.w.last.code == 0, context.w.last.describe()
    assert "Fix the tap" in context.w.kb.joinpath("Kitchen.md").read_text(), context.w.last.describe()


@step(r"the JSON task has `quadrant` `(#\w+)`")
def json_quad(context, q):
    assert the_json_task(context)["quadrant"] == q


@step(r"the line of X still holds `#low` in its place")
def low_stays(context):
    assert context.w.task_line("X").startswith("- [ ] Fix the gate #low #urgent"), context.w.task_line("X")


@step(r"I run `(focus list --board Errands --json)` again")
def list_again(context, cmd):
    context.w.run(cmd)


@step(r"the command exits 0 and the JSON task has `state` open")
def exit_open(context):
    assert context.w.last.code == 0 and the_json_task(context)["state"] == "open", context.w.last.describe()
