"""Given steps that write the KB fixture."""
import json
import os

from behave import step, use_step_matcher

import kbfile as kf
import world as W
from helpers import retitle

use_step_matcher("re")

X_ID = "7f3k9x2m4q"
BUDGET = ["- [ ] Draft the trip budget #important (due 2026-12-24) (dur 45m) (added 2026-12-19) <!-- id:7f3k9x2m4q -->",
          "  Compare the two offers first.", "  - [x] Get the train prices",
          "  - [ ] Ask about the hotel", "  link: https://example.org/offer", "  note: Ask before the 23rd."]


def add(context, name, **kw):
    return context.w.add_task(name, **kw)


def ensure(context, name="X", **kw):
    if not context.w.where(name):
        add(context, name, **kw)
    context.w.current = name


def named(context, title, **kw):
    w = context.w
    w.names.setdefault(title, kf.new_id())
    w.add_task(title, title=title, **kw)


@step(r"the test board \"([^\"]+)\" holds, in this file order, open tasks A due (\S+), B without a date and C due (\S+), all with the key `(#\w+)`")
def abc(context, board, a, c, key):
    for n, due in (("A", a), ("B", None), ("C", c)):
        add(context, n, board=board, title="Task " + n, key=key, due=due)


@step(r"the test board \"Errands\" holds, in this file order, open tasks E and D, both due (\S+), then undated tasks G and F, all in one quadrant")
def edgf(context, due):
    for n, d in (("E", due), ("D", due), ("G", None), ("F", None)):
        add(context, n, title="Task " + n, key="#important", due=d)


@step(r"`boards.json` of the test KB lists the board \"Garden\" before the board \"Errands\"")
def garden_first(context):
    context.w.add_board("Garden")
    context.w.add_board("Errands")


@step(r"each board holds one open task due (\S+) with the key `(#\w+)`, a quadrant shown on home")
def each_board(context, due, key):
    for n, b in (("G", "Garden"), ("E", "Errands")):
        add(context, n, board=b, title="Task of " + b, key=key, due=due)


@step(r"the open task \"([^\"]+)\" is due (\d{4}-\d\d-\d\d)")
def open_due(context, title, due):
    named(context, title, key="#important", due=due)


@step(r"the open task \"([^\"]+)\" is due three days before the clock's date")
def due_three(context, title):
    named(context, title, key="#important", due=str(context.w.today() - __import__("datetime").timedelta(days=3)))


@step(r"the board \"Errands\" holds an in-progress task X due (\S+) and before it in the file an open task Y due (\S+), in one quadrant")
def inprog_y(context, xd, yd):
    add(context, "Y", title="Task Y", key="#important", due=yd)
    add(context, "X", title="Task X", key="#important", due=xd, state="~")


@step(r"(?:" r"stdout is not a terminal|the app is closed|no terminal is attached and stdin is closed" r")")
def nothing(context):
    if "AC_US-52_AC6" in context.scenario.effective_tags:  # something that could be coloured
        context.w.add_board("Errands", [
            "- [~] Overdue task #urgent (due 2026-12-18) (added 2026-12-10) <!-- id:dddddddddd -->"])


@step(r"the test board \"Errands\" exists and the clock reads (\S+) (\S+)")
def board_clock(context, date, hm):
    context.w.default_boards()
    context.w.now = context.w.at(date, hm)


@step(r"(?:the test board|the board) \"Errands\" exists")
def board_exists(context):
    context.w.default_boards()


@step(r"the task \"([^\"]+)\" has no duration(?: and is not on the day)?")
def no_dur(context, title):
    named(context, title)
    context.w.current = title


@step(r"the task \"([^\"]+)\" has the duration (\d+) minutes(?: and is not on the day)?")
def has_dur(context, title, minutes):
    named(context, title, dur=int(minutes))
    context.w.current = title


@step(r"the default block setting is (\d+) minutes")
def default_block(context, n):
    context.w.setting_named(int(n), "defaultblock", "default block")


@step(r"a backend is set")
def backend_set(context):
    if "AC_US-52_AC10" in context.scenario.effective_tags:  # tasks to check the shapes and dates on
        context.w.add_board("Errands", [
            "- [ ] Dated task #urgent (due 2026-12-24) (dur 45m) (added 2026-12-19) <!-- id:dddddddddd -->",
            "- [x] Done task #low (added 2026-12-18) (done 2026-12-20T16:00+01:00) <!-- id:eeeeeeeeee -->"])
    context.w.ready()


@step(r"task (\w) exists")
def task_exists(context, n):
    ensure(context, n, title="Task " + n)


@step(r"tasks X and Y are on the board \"Errands\" and X has the hash H")
def x_y_hash(context):
    add(context, "Y", title="Task Y")
    add(context, "X", title="Task X")
    context.w.H = context.w.task("X")["hash"]


@step(r"task X (?:of the board \"Errands\" )?has the hash H")
def x_hash(context):
    ensure(context, "X", title="Task X")
    context.w.H = context.w.task("X")["hash"]


@step(r"no backend is set(?: in `settings.json`)?")
def no_backend(context):
    context.w.no_backend = True


@step(r"a test KB folder holds `boards.json` with the boards \"Errands\" and \"Garden\"")
def kb_two(context):
    context.w.default_boards()


@step(r"a test folder that holds no `boards.json`")
def folder_no_bj(context):
    (context.w.root / "folder").mkdir()


@step(r"no backend is set and a test KB folder holds `boards.json`(?: with the board \"Errands\")?")
def no_backend_kb(context):
    context.w.no_backend = True
    context.w.add_board("Errands")


@step(r"the KB write stand-in is an executable owned by the test user that others cannot write")
def standin_trusted(context):
    assert os.stat(context.w.kbw_path).st_mode & 0o022 == 0


@step(r"the file given as write command may be written by others")
def standin_untrusted(context):
    os.chmod(context.w.kbw_path, 0o722)


@step(r"the backend is a test KB with the boards \"Errands\" and \"Garden\", in that order in `boards.json`")
def kb_order(context):
    context.w.default_boards()


@step(r"the backend is a test KB with the boards \"Errands\", \"Garden\" and \"Books\" and no board choice saved")
def kb_three(context):
    for b in ("Errands", "Garden", "Books"):
        context.w.add_board(b)


@step(r"the configured quadrants are the defaults: .*")
def defaults_q(context):
    pass


@step(r"the board \"Errands\" holds tasks with each of these keys and one task without a key")
def each_key(context):
    for n, k in (("A", "#urgent"), ("B", "#important"), ("C", "#followup"), ("D", "#low"), ("E", None)):
        add(context, n, title="Task " + n, key=k)


@step(r"the board \"Errands\" is hidden and \"Garden\" is the first shown board")
def errands_hidden(context):
    add(context, "E", title="Errand task", key="#urgent")
    add(context, "G", board="Garden", title="Garden task", key="#urgent")
    context.w.ok("boards", "hide", "Errands")


@step(r"the quadrants urgent and important are shown on home")
def two_home(context):
    context.w.default_boards()


@step(r"the shown boards \"Errands\" and \"Garden\" each hold one urgent and one low task, and the hidden board \"Books\" holds one urgent task")
def home_mix(context):
    for n, b, k in (("A", "Errands", "#urgent"), ("B", "Errands", "#low"), ("C", "Garden", "#urgent"),
                    ("D", "Garden", "#low"), ("E", "Books", "#urgent")):
        add(context, n, board=b, title="Task " + n, key=k)
    context.w.ok("boards", "hide", "Books")


@step(r"the board \"Errands\" holds the six-line block of \"Draft the trip budget\" from the I3 example")
def budget(context):
    context.w.add_board("Errands", BUDGET)
    context.w.names["X"] = X_ID


@step(r"the board \"Errands\" holds open and done tasks in several quadrants, some due before (\S+)")
def mixed(context, date):
    spec = [("A", " ", "#important", "2026-12-22", None), ("B", " ", "#important", date, None),
            ("C", " ", "#important", "2027-02-01", None), ("D", " ", "#urgent", "2026-12-22", None),
            ("E", "x", "#important", "2026-12-22", "2026-12-20T10:00+01:00"),
            ("F", "~", "#important", "2026-12-22", None), ("G", " ", "#important", None, None)]
    for n, s, k, due, done in spec:
        add(context, n, title="Task " + n, state=s, key=k, due=due, done=done)


@step(r"the board \"Errands\" holds (\d+) open tasks")
def n_open(context, n):
    for i in range(int(n)):
        add(context, "t%d" % i, title="Task number %d" % i)


@step(r"another program has changed the title of task X in the board file to \"New title\"")
def outside_title(context):
    ensure(context, "X", title="Old title")
    retitle(context, "X", "New title")


@step(r"(?:" r"the backend holds no board \"Nosuch\"|the backend has no board \"Nosuch\"" r")")
def no_nosuch(context):
    context.w.default_boards()


@step(r"the board \"Errands\" holds open tasks due (\S+) and (\S+)(?: with the key `#urgent`)?")
def two_due(context, a, b):
    add(context, "A", title="Task due " + a, key="#important", due=a)
    add(context, "B", title="Task due " + b, key="#important", due=b)


@step(r"the board \"Errands\" holds open tasks with the key `#urgent`, a quadrant shown on home, due (\S+) and (\S+)")
def two_due_urgent(context, a, b):
    add(context, "A", title="Task due " + a, key="#urgent", due=a)
    add(context, "B", title="Task due " + b, key="#urgent", due=b)


@step(r"the board \"Errands\" holds an open task due (\S+), an open task without a date and an open task due (\S+)")
def three_due(context, a, b):
    for n, d in (("A", a), ("B", None), ("C", b)):
        add(context, n, title="Task %s" % (d or "undated"), key="#important", due=d)


@step(r"the board \"Errands\" holds an open task due (\d{4}-\d\d-\d\d)")
def one_due(context, d):
    add(context, "A", title="Task due " + d, key="#important", due=d)


@step(r"the board \"Errands\" holds an in-progress task due (\S+)")
def inprog_due(context, d):
    add(context, "A", title="Task due " + d, key="#important", due=d, state="~")


@step(r"the board \"Errands\" holds an open task due (\S+) and an open task without a date")
def overdue_undated(context, d):
    add(context, "A", title="Task due " + d, key="#important", due=d)
    add(context, "B", title="Task undated", key="#important")


@step(r"the saved horizon setting is next month")
def horizon(context):
    pass  # next month (30 days) is the default, ARCHITECTURE 6.12


@step(r"the board \"Garden\" is shown and the hash of its file is noted")
def garden_noted(context):
    add(context, "G", board="Garden", title="Garden task", key="#urgent")
    note = {context.w.bpath("Garden"): context.w.bpath("Garden").read_bytes()}
    context.w.noted = note


@step(r"the board \"Garden\" is hidden(?: and holds an urgent task)?")
def garden_hidden(context):
    add(context, "G", board="Garden", title="Garden task", key="#urgent")
    context.w.ok("boards", "hide", "Garden")


@step(r"the hidden set of the KB backend holds \"Garden\"")
def hidden_set(context):
    context.w.default_boards()
    context.w.ok("boards", "hide", "Garden")


@step(r"a new board \"Kitchen\" is added to `boards.json`")
def kitchen_added(context):
    context.w.add_board("Kitchen")


@step(r"every board of the backend is hidden")
def all_hidden(context):
    context.w.default_boards()
    for b in context.w.boards:
        context.w.ok("boards", "hide", b)


@step(r"a test KB whose `boards.json` lists \"Errands\" and \"Garden\", and whose folder also holds `Notes.md`")
def notes_md(context):
    context.w.default_boards()
    (context.w.kb / "Notes.md").write_text("- [ ] A note, not a board\n")


@step(r"the board \"Errands\" holds the version 0 line `([^`]+)`")
def v0_line(context, line):
    context.w.add_board("Errands", [line])


@step(r"the done file of \"Errands\" holds the version 0 line `([^`]+)`")
def v0_done(context, line):
    context.w.default_boards()
    context.w.bpath("Errands", True).write_text(line + "\n")


@step(r"a test KB under git with one commit that holds the board \"Errands\" with 3 tasks")
def git_kb(context):
    import subprocess
    for n in "ABC":
        add(context, n, title="Task " + n)
    context.w.ready()
    env = dict(context.w.env(), GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1")

    def git(*a):
        subprocess.run(["git", "-C", str(context.w.kb), "-c", "user.name=t", "-c", "user.email=t@example.org", *a],
                       check=True, capture_output=True, env=env)
    git("init", "-q")
    git("add", "-A")
    git("commit", "-q", "-m", "fixture")
    context.git = git


@step(r"the board file is then overwritten with an empty file")
def empty_board(context):
    context.w.bpath("Errands").write_text("")


@step(r"the file is restored with `git checkout` of the last commit")
def git_restore(context):
    context.git("checkout", "HEAD", "--", "Errands.md")


@step(r"`focus list --board Errands` lists the same 3 tasks with the same ids")
def same_three(context):
    r = context.w.cli("list", "--board", "Errands")
    assert r.code == 0, r.describe()
    for n in "ABC":
        assert context.w.task_id(n) in r.out and "Task " + n in r.out, r.describe()


@step(r"`kbWriteCommand` in `settings.json` points to a file that others may write")
def kbw_writable(context):
    context.w.ready()
    __import__("os").chmod(context.w.kbw_path, 0o722)


@step(r"a test KB was set up and read once")
def read_once(context):
    context.w.ok("boards")


@step(r"its `boards.json` is then replaced by text that is not valid JSON")
def bad_bj(context):
    (context.w.kb / "boards.json").write_text("{ this is not json")


@step(r"a test KB whose `boards.json` lists the boards \"Errands\" and \"Garden\"")
def kb_listed(context):
    context.w.default_boards()


@step(r"the file of \"Garden\" is deleted")
def garden_deleted(context):
    context.w.ready()
    context.w.bpath("Garden").unlink()


@step(r"a test KB whose `boards.json` lists the invented boards \"Kitchen\", \"Bikes\" and \"Choir\", in that order")
def invented(context):
    for b in ("Kitchen", "Bikes", "Choir"):
        context.w.add_board(b)


@step(r"`settings.json` holds no quadrant setting")
def no_quadrants(context):
    context.w.add_board("Kitchen")
    context.w.ready()
    assert "quadrants" not in context.w.settings() or len(context.w.settings()["quadrants"]) == 4


@step(r"the board \"Kitchen\" holds tasks with the keys .* and one task without a key")
def kitchen_keys(context):
    for n, k in (("A", "#urgent"), ("B", "#important"), ("C", "#followup"), ("D", "#low"), ("E", None)):
        add(context, n, board="Kitchen", title="Task " + n, key=k)


@step(r"the configured quadrants are urgent, important, follow-up and low")
def four_q(context):
    pass


@step(r"the board \"Kitchen\" holds a task with the key `#someday` and the hash of the file is noted")
def someday_noted(context):
    add(context, "S", board="Kitchen", title="Task S", key="#someday")
    note_path = context.w.bpath("Kitchen")
    context.w.noted = {note_path: note_path.read_bytes()}


@step(r"the board \"Kitchen\" holds task S with the key `#someday`, which is not configured, and task T")
def s_and_t(context):
    add(context, "S", board="Kitchen", title="Task S", key="#someday")
    add(context, "T", board="Kitchen", title="Task T")


def quadrant(key, label, order, home):
    return {"key": key, "label": label, "order": order, "onHome": home}


def put_quadrants(w, wanted):
    """The shape of `quadrants` is not fixed (6.12 says key, label, on home). Keep
    the field names of a list the build wrote itself; else use the guess above."""
    old = w.settings().get("quadrants")
    if isinstance(old, list) and old and isinstance(old[0], dict):
        wanted = [{k: q.get(k, old[0][k]) for k in old[0]} for q in wanted]
    w.settings_put(quadrants=wanted)


@step(r"the quadrant with the key `#important` has the label \"Key work\" in `settings.json`, and the hash of every board file is noted")
def key_work(context):
    add(context, "A", board="Kitchen", title="Task A", key="#important")
    context.w.ready()
    put_quadrants(context.w, [quadrant("#urgent", "Urgent", 1, True), quadrant("#important", "Key work", 2, True),
                                      quadrant("#followup", "Follow-up", 3, False), quadrant("#low", "Low", 4, False)])
    context.w.noted = {p: p.read_bytes() for p in context.w.kb.glob("*.md")}


@step(r"settings.json holds the quadrants of the Eisenhower preset and the hash of every board file is noted")
def eisenhower(context):
    add(context, "A", title="Task A", key="#do")
    context.w.ready()
    put_quadrants(context.w, [quadrant("#do", "Do first", 1, True), quadrant("#schedule", "Schedule", 2, True),
                                      quadrant("#delegate", "Delegate", 3, True), quadrant("#eliminate", "Eliminate", 4, True)])
    context.w.noted = {p: p.read_bytes() for p in context.w.kb.glob("*.md")}


@step(r"task X has the line `([^`]+)`")
def x_line(context, line):
    context.w.add_board("Errands", [line])
    context.w.names["X"] = X_ID
    context.w.current = "X"
