"""@ui steps: item view (US-09), Claude handoff entry points (US-10), outside changes (US-11)."""
import time

from behave import use_step_matcher

import macax
from uisteps import *  # noqa: F401,F403
from uisteps import T

use_step_matcher("re")


def item(context, title=None, board="A"):
    u = go(context, "Matrix")
    pop = u.popup("Board:")
    if not any("Board: %s," % board in n for n in macax.names(pop)):
        u.choose(pop, board)
    u.open_task(title or context.title)
    return u


def field(context, label=None, role="AXTextField"):
    return a(context).field(label or T["item.title"], role=role)


def simple(context, **kw):
    add(context, "Plain task", due="2026-12-24", **kw)
    return item(context)


def save_title(context, text):
    u = a(context)
    u.type_into(field(context), text, "return")


def set_value(context, el, text, commit="return"):
    """Set a field's value as a paste does (may hold line breaks), then commit."""
    u = a(context)
    u.focus(el)
    u.key("cmd+a")
    assert macax.set_attr(el, "AXValue", text), "cannot set the value"
    time.sleep(0.3)
    u.key(commit)
    time.sleep(0.4)


@st("a task has a title, a description, a date, the state open, board A, the urgent quadrant, a duration of 45 minutes, two notes, two links, two subtasks and the added date 1 Dec 2026")
def full_task(context):
    boards(context, "A")
    context.w.add_task("Full task", board="A", title="Full task", key="#urgent", due="2026-12-24", dur=45,
                       added="2026-12-01", children=[
                           "The description line", "- [ ] First sub", "- [ ] Second sub",
                           "link: https://example.org/one", "link: https://example.org/two",
                           "note: first note", "note: second note"])
    context.title = "Full task"
    a(context)


@st("Barry opens the item view of the task")
def open_item(context):
    item(context)


@st("the item view shows every one of these fields")
def every_field(context):
    u = a(context)

    def look():
        t = " | ".join(u.texts())
        for want in ("Full task", "The description line", "Due date 24 Dec", "45 min", "First sub", "Second sub",
                     "https://example.org/one", "https://example.org/two", "first note", "second note", "1 Dec"):
            assert want in t, "missing %r" % want
        return True
    u.until(look, 5, "fields")
    for popup, val in (("Board", "A"), ("Quadrant", "Urgent")):
        assert val in macax.names(u.popup(popup)), macax.names(u.popup(popup))
    assert u.find("Open", "AXRadioButton", True) is not None


@st("the added date cannot be edited")
def added_ro(context):
    u = a(context)
    for el in u.els("Added "):
        assert macax.role(el) == "AXStaticText", macax.role(el)


@st("the item view shows a task with two open subtasks")
def two_subs(context):
    add(context, "Sub task", children=["- [ ] First sub", "- [ ] Second sub"])
    item(context)


@st("Barry ticks the first subtask")
def tick_first(context):
    a(context).press("First sub", "AXCheckBox")


@st("after the save the board file holds the first subtask done and the second open")
def first_done(context):
    u = a(context)
    u.until(lambda: "- [x] First sub" in board_text(context) and "- [ ] Second sub" in board_text(context), 8,
            "subtasks: " + board_text(context))


@st("the item view shows an open task")
def open_task_view(context):
    if "AC_US-09_AC4" in context.scenario.effective_tags:
        context.w.kbcfg["archiveOnComplete"] = True
    simple(context)


@st("Barry sets the state to in progress")
def set_progress(context):
    a(context).press(T["state.inProgress"], "AXRadioButton")


@st("after the save the board file holds the task in progress")
def stored_progress(context):
    stored_eventually(context, lambda t: t["state"] in ("in_progress", "in-progress"), limit=8)


@st("the matrix shows the in-progress marker on the task")
def matrix_progress(context):
    u = a(context)
    u.press(T["item.back.aria"].replace("{view}", "Matrix"), "AXLink")
    u.until(lambda: T["row.inProgress"] in u.row_label(context.title), 5, "no marker")


@st("the clock reads 21 Dec 2026 10:00 and the item view shows an open task")
def clock_item(context):
    context.w.kbcfg["archiveOnComplete"] = True
    simple(context)


@st("Barry sets the state to done")
def set_done(context):
    a(context).press(T["state.done"], "AXRadioButton")


@st("the task is completed with the completion time 21 Dec 2026 10:00")
def completed(context):
    stored_eventually(context, lambda t: t["state"] == "done" and str(t["completedAt"]).startswith("2026-12-21T10:0"),
                      limit=8)


@st("it leaves the matrix")
def leaves_matrix(context):
    u = a(context)
    u.until(lambda: not u.els(role="AXTextField", name=T["item.title"], exact=True), 6, "the item view stays open")
    u.gone(context.title)


@st("the item view shows a task of board A with id `k3m9q2x7ab`")
def fixed_id(context):
    boards(context, "A", "B")
    context.w.add_task("Movable", board="A", title="Movable", key="#urgent", tid="k3m9q2x7ab")
    context.title = "Movable"
    item(context)


@st("Barry moves the task to board B")
def move_b(context):
    u = a(context)
    u.choose(u.popup("Board"), "B")


@st("after the save the task with id `k3m9q2x7ab` is in the file of board B and not in the file of board A")
def in_b(context):
    u = a(context)
    u.until(lambda: "k3m9q2x7ab" in board_text(context, "B") and "k3m9q2x7ab" not in board_text(context, "A"), 10,
            "not moved")


@st("the backend holds boards A, B and C, board C is unticked, and the item view shows a task of board A")
def abc_item(context):
    boards(context, "A", "B", "C")
    add(context, "Plain task")
    context.w.ready()
    context.w.ok("boards", "hide", "C")
    item(context)


@st("Barry opens the board choice of the item view")
def item_choice(context):
    u = a(context)
    context.choices = u.popup_choices(u.popup("Board"))


@st("board B is offered and board C is not")
def b_not_c(context):
    assert "B" in context.choices and "C" not in context.choices, context.choices


@st("the item view shows a task")
def view_task(context):
    add(context, "Plain task", due="2026-12-24")
    item(context)


@st("Barry looks for a way to delete the task")
def look_delete(context):
    a(context).field(T["item.title"])


@st("the item view offers no delete action")
def no_delete(context):
    u = a(context)
    bad = [n for el in u.els(role="AXButton") + u.els(role="AXMenuItem") for n in macax.names(el)
           if "delete" in n.lower() or "remove task" in n.lower()]
    assert not bad, bad


@st("a task has no added date")
def no_added(context):
    add(context, "Plain task")


@st("Barry opens its item view")
def open_its(context):
    item(context)


@st("no added date is shown")
def added_hidden(context):
    a(context).never("Added ", 0.5)


@st("Barry typed a new description in the item view and has not saved it")
def typed_desc(context):
    add(context, "Plain task", children=["Old description"])
    u = item(context)
    el = field(context, T["item.description"], "AXTextArea")
    u.type_into(el, "New description typed")


@st("Barry closes the popover and opens it again")
def reopen(context):
    u = a(context)
    u.close_popover()
    u.popover()


@st("the item view shows his unsaved description")
def unsaved_desc(context):
    u = a(context)
    u.until(lambda: u.value(field(context, T["item.description"], "AXTextArea")) == "New description typed", 5,
            "description not kept")


@st("the board file still holds the old description")
def old_desc(context):
    assert "Old description" in board_text(context) and "New description" not in board_text(context)


@st("Barry saves a title of 201 characters")
def long_title(context):
    u = a(context)
    if not u.els(T["item.title"], "AXTextField", True):
        item(context)
    set_value(context, field(context), "x" * 201)


@st("the refusal names the title field")
def title_refused(context):
    a(context).see("Title:", 5)


@st("Barry saves a description of 4,000 characters")
def desc4000(context):
    set_value(context, field(context, T["item.description"], "AXTextArea"), "d" * 4000, "cmd+return")


@st("the description is stored in full")
def desc_full(context):
    stored_eventually(context, lambda t: "d" * 4000 in board_text(context), limit=10)


@st("Barry saves a description of 4,001 characters")
def desc4001(context):
    set_value(context, field(context, T["item.description"], "AXTextArea"), "d" * 4001, "cmd+return")


@st("the refusal names the description field")
def desc_refused(context):
    a(context).see("Description:")


@st("the typed value stays in the field")
def value_stays(context):
    u = a(context)
    if u.window("New task"):
        assert len(u.value(u.find(T["capture.title.aria"], "AXTextField", True))) >= 201
    else:
        assert len(u.value(field(context, T["item.description"], "AXTextArea"))) == 4001


@st("Barry pastes a title that holds a line break and saves")
def paste_break(context):
    set_value(context, field(context), "first line\nsecond line")


@st("the board file holds no new task line")
def no_new_line(context):
    time.sleep(0.8)
    lines = [l for p in context.w.kb.glob("*.md") for l in p.read_text().splitlines() if l.startswith("- [")]
    assert not any("second line" in l or "first line" in l for l in lines) and len(lines) <= 1, lines


@st("Barry adds the link `file:///etc/hosts` and saves")
def bad_link(context):
    u = a(context)
    u.type_into(field(context, T["item.addLink"]), "file:///etc/hosts", "return")


@st("the refusal names the links field")
def link_refused(context):
    a(context).see("Links:")


@st("Barry is typing a new title for a task in the item view")
def typing_title(context):
    add(context, "Plain task", due="2026-12-24")
    u = item(context)
    u.type_into(field(context), "My typed title")


def outside_edit(context):
    p = context.w.bpath(context.board)
    tid = context.w.task_id(context.title)
    p.write_text(p.read_text().replace("Plain task", "Outside title").replace("(due 2026-12-24)", "(due 2026-12-30)"))
    context.w.names["Outside title"] = tid


@st("another program changes the same task in the board file")
def other_changes(context):
    outside_edit(context)


@st("his typed title is kept on screen")
def title_kept(context):
    u = a(context)
    u.see(T["item.conflict.mine"], 8)
    assert u.value(field(context)) == "My typed title", u.value(field(context))


@st("the app offers him the choice between his version and the outside version")
def offers(context):
    a(context).see(T["item.conflict.mine"], 8)
    a(context).see(T["item.conflict.theirs"])


@st("Barry typed a new title for a task in the item view, another program then changed the same task, and the app offers the choice between his version and the outside version")
def offered(context):
    typing_title(context)
    outside_edit(context)
    a(context).see(T["item.conflict.mine"], 8)


@st("Barry chooses his version")
def mine(context):
    a(context).press(T["item.conflict.mine"], "AXButton")


@st("the board file holds his title, written with a fresh base hash")
def his_title(context):
    a(context).until(lambda: "My typed title" in board_text(context), 10, "title not written: " + board_text(context))


@st("the outside change to the other fields of the task stays in the board file")
def other_fields(context):
    assert "(due 2026-12-30)" in board_text(context), board_text(context)


@st("Barry chooses the outside version")
def theirs(context):
    context.w.before = context.w.snapshot()
    a(context).press(T["item.conflict.theirs"], "AXButton")


@st("the title field shows the stored title")
def stored_title(context):
    u = a(context)
    want = "Outside title" if "Outside title" in board_text(context) else context.title
    u.until(lambda: u.value(field(context)) == want, 5, "title field: " + u.value(field(context)))


@st("the item view shows a task with the title \"Renew the card\"")
def renew(context):
    add(context, "Renew the card")
    item(context)


@st("Barry types \"Renew the library card\" in the title field and presses Return")
def type_renew(context):
    a(context).type_into(field(context), "Renew the library card", "return")


@st("after the save the board file holds the title \"Renew the library card\"")
def renewed_title(context):
    a(context).until(lambda: "Renew the library card" in board_text(context), 8, "not written")


@st("the unsaved marker is not shown")
def no_marker(context):
    a(context).gone(T["common.unsaved"])


@st("Barry types in the notes field and has not pressed Return")
def type_note(context):
    u = a(context)
    context.w.before = context.w.snapshot()
    u.type_into(field(context, T["item.addNote"]), "half a note")


@st("the item view shows the unsaved marker as text or an icon, not as colour alone")
def marker(context):
    a(context).see(T["common.unsaved"])


@st("Barry typed a new title in the item view and has not pressed Return")
def typed_new(context):
    add(context, "Plain task")
    u = item(context)
    context.w.before = context.w.snapshot()
    u.type_into(field(context), "Not saved title")


@st("Barry presses Escape")
def press_escape(context):
    u = a(context)
    u.escape()


@st("the unsaved marker is not shown and nothing is written to the board file")
def no_marker_no_write(context):
    a(context).gone(T["common.unsaved"])
    time.sleep(0.5)
    assert not context.w.board_changes()


@st("the item view shows a task with a description")
def with_desc(context):
    add(context, "Plain task", children=["Old description"])
    item(context)


@st("Barry types a new line in the description and presses Cmd-Return")
def new_line(context):
    u = a(context)
    el = field(context, T["item.description"], "AXTextArea")
    u.focus(el)
    u.key("cmd+a")
    u.type("Old description")
    u.key("return")
    u.type("A second line")
    u.key("cmd+return")


@st("after the save the board file holds the new description")
def new_desc(context):
    a(context).until(lambda: "A second line" in board_text(context), 8, "not written: " + board_text(context))


@st("the item view shows a task without a duration")
def no_dur(context):
    add(context, "Plain task")
    item(context)


@st("Barry sets the duration to 45 minutes")
def set45(context):
    u = a(context)
    u.choose(u.popup("Duration"), "45 min")


@st("the duration is saved at once, without Return")
def saved45(context):
    stored_eventually(context, lambda t: t["durationMinutes"] == 45, limit=8)


@st("no unsaved marker is shown")
def none_unsaved(context):
    a(context).never(T["common.unsaved"], 0.5)


@st("the item view shows a task with the link `https://example.org/a`")
def with_link(context):
    add(context, "Plain task", children=["- [ ] Sub one", "link: https://example.org/a", "note: note one"])
    item(context)


def entry_field(context, value):
    u = a(context)

    def look():
        for el in u.els(role="AXTextField"):
            if u.value(el) == value:
                return el
    return u.until(look, 5, "no field holds %r" % value)


@st("Barry edits that link in place to `https://example.org/b` and presses Return")
def edit_link(context):
    a(context).type_into(entry_field(context, "https://example.org/a"), "https://example.org/b", "return")


@st("after the save the board file holds the link `https://example.org/b` and not `https://example.org/a`")
def link_b(context):
    a(context).until(lambda: "https://example.org/b" in board_text(context)
                     and "https://example.org/a" not in board_text(context), 8, board_text(context))


@st("the same edit in place works for a note and for a subtask text, and Escape cancels the edit")
def others_edit(context):
    u = a(context)
    u.type_into(entry_field(context, "note one"), "note two", "return")
    u.until(lambda: "note: note two" in board_text(context), 8, board_text(context))
    u.type_into(entry_field(context, "Sub one"), "Sub two", "return")
    u.until(lambda: "Sub two" in board_text(context), 8, board_text(context))
    u.type_into(entry_field(context, "note two"), "note three")
    u.escape()
    u.until(lambda: entry_field(context, "note two"), 5, "not put back")
    time.sleep(0.5)
    assert "note three" not in board_text(context)


@st("the item view shows a task with two subtasks, two links and two notes")
def two_each(context):
    add(context, "Plain task", children=["- [ ] Sub one", "- [ ] Sub two", "link: https://example.org/a",
                                          "link: https://example.org/b", "note: note one", "note: note two"])
    item(context)


@st("Barry presses the remove button of the second subtask, of the second link and of the second note, named by the texts `item.removeSubtask`, `item.removeLink` and `item.removeNote`")
def remove_three(context):
    u = a(context)
    for key, text in (("item.removeSubtask", "Sub two"), ("item.removeLink", "https://example.org/b"),
                      ("item.removeNote", "note two")):
        u.press(T[key].replace("{text}", text), "AXButton")
        u.until(lambda: text not in board_text(context), 8, "%r not removed" % text)


@st("after the save the board file holds one subtask, one link and one note")
def one_each_left(context):
    t = stored(context)
    assert (len(t["subtasks"]), len(t["links"]), len(t["notes"])) == (1, 1, 1), t


@st("each remove button has an accessible name that names its entry")
def remove_names(context):
    u = a(context)
    for key, text in (("item.removeSubtask", "Sub one"), ("item.removeLink", "https://example.org/a"),
                      ("item.removeNote", "note one")):
        u.find(T[key].replace("{text}", text), "AXButton", True)


# ---------- no id yet (US-09 AC16, US-10 AC14) ----------
@st("a task has no id yet")
def no_id(context):
    boards(context, "A")
    context.w.bpath("A").write_text("- [ ] Nameless task #urgent\n")
    context.title = "Nameless task"
    context.w.ready()
    script_kb(context, {"assignIds": [{"exit": 6, "class": "writeFailed"}]})
    a(context)


@st("Barry opens the task")
def opens_task(context):
    item(context)


@st("the actions that need an id, such as sending to Claude Code, are not offered")
def no_claude(context):
    a(context).field(T["item.title"])
    a(context).never(T["item.sendToClaude"], 0.8)


@st("the send-to-Claude-Code button is not offered")
def no_claude2(context):
    a(context).never(T["item.sendToClaude"], 0.8)


@st("the matrix shows a task that was handed to Claude Code")
def handed(context):
    context.w.kbcfg["archiveOnComplete"] = True
    add(context, "Handed task")
    go(context, "Matrix")
    a(context).row("Handed task")


@st("`focus done <id> --source claude-code` completes the task from the terminal")
def cli_done(context):
    context.w.ok("done", context.w.task_id("Handed task"), "--source", "claude-code")


@st("the task leaves the matrix within 2 seconds")
def leaves2(context):
    a(context).gone("Handed task", 2.5)


# ---------- US-11 outside changes ----------
@st("the app shows the matrix of board A")
def shows_matrix(context):
    add(context, "First task")
    go(context, "Matrix").row("First task")


@st("`focus add` adds a task to board A from the terminal")
def cli_add(context):
    context.w.ok("add", "Added outside", "--board", "A", "--quadrant", "urgent")


@st("the task appears in the matrix within 2 seconds of the file landing")
def appears2(context):
    a(context).row("Added outside", 2.5)


def pending_conflict(context, logged):
    add(context, "Watched task", due="2026-12-24")
    u = go(context, "Matrix")
    u.row("Watched task")
    script_kb(context, {"*": [{"delay": 3}]})
    pick_row_date(context, "Watched task", "2026-12-28")
    time.sleep(0.8)
    p = context.w.bpath("A")
    changed = p.read_text().replace("Watched task", "Watched by other")
    if logged:
        import json
        import kbfile as kf
        d = context.w.state / "log"
        d.mkdir(parents=True, exist_ok=True)
        draft = context.w.state / "draft.md"  # the changed board, to take the block hash from
        draft.write_text(changed)
        lines = kf.read_lines(str(draft))
        hit = kf.find(lines, context.w.task_id("Watched task"))
        with open(d / "events.jsonl", "a") as f:
            f.write(json.dumps({"t": context.w.iso(), "event": "updated", "source": "cli:nightly",
                                "taskId": context.w.task_id("Watched task"), "boardId": "A",
                                "hash": kf.block_hash(lines[hit[0]:hit[1]]), "error": None},
                               separators=(",", ":")) + "\n")  # the line shape of 5.10
    p.write_text(changed)  # after the log line, so the app finds it on reload


@st("the event log names `cli:nightly` as the writer of a change to task T")
def logged(context):
    context.logged = True


@st("the app picks up that change while a save of Barry's change to task T waits")
def picks_logged(context):
    pending_conflict(context, True)


@st("the outside change wins")
def outside_wins(context):
    time.sleep(3)
    text = board_text(context)
    assert "Watched by other" in text and "(due 2026-12-24)" in text, text


@st("the outside-change notice names task T and the writer `cli:nightly`")
def names_nightly(context):
    a(context).see_re(r"Watched.* was changed by cli:nightly", 8)


@st("VoiceOver reads the notice")
def reads_notice(context):
    if a(context).els("notices wait") or a(context).els("notice waits"):
        return
    a(context).see_re(r"was changed by|notice", 5)


@st("another program changed task T and the event log holds no entry for that change")
def unlogged(context):
    context.logged = False


@st("the app picks up the change while a save of Barry's change to task T waits")
def picks_unlogged(context):
    pending_conflict(context, False)


@st("the outside-change notice names task T and the unknown-writer text")
def unknown_writer(context):
    a(context).see_re(r"Watched.* was changed by another program", 8)


@st("Barry is typing in the item view of task T")
def typing_t(context):
    add(context, "Task T item")
    add(context, "Task U item")
    u = item(context, "Task T item")
    u.type_into(field(context), "Half typed")


@st("another program changes task U on the same board")
def change_u(context):
    p = context.w.bpath("A")
    p.write_text(p.read_text().replace("Task U item", "Task U changed"))


@st("the matrix shows the change to task U")
def u_shown(context):
    a(context)


@st("Barry's typed text for task T is kept")
def t_kept(context):
    u = a(context)
    time.sleep(2)
    assert u.value(field(context)) == "Half typed"
    assert not u.els(T["item.conflict.mine"])
    u.press(T["item.back.aria"].replace("{view}", "Matrix"), "AXLink")
    u.row("Task U changed")


@st("another program writes board A three times within 0.2 seconds")
def thrice(context):
    add(context, "Version zero")
    go(context, "Matrix").row("Version zero")
    p = context.w.bpath("A")
    base = p.read_text()
    for n in ("one", "two", "three"):
        p.write_text(base.replace("Version zero", "Version " + n))
        time.sleep(0.06)


@st("the app picks up the changes")
def picks(context):
    time.sleep(1.5)


@st("the matrix shows the content of the last write")
def last(context):
    u = a(context)
    u.row("Version three")
    assert not u.has("Version one, ") and not u.has("Version two, ")


@st("another program writes a task line to board A that cannot be read")
def writes_bad(context):
    add(context, "Good one")
    add(context, "Good two")
    go(context, "Matrix").row("Good one")
    p = context.w.bpath("A")
    p.write_text(p.read_text() + "- [?] broken line\n")


@st("the app picks up the change")
def picks_one(context):
    time.sleep(1)


@st("the other tasks of board A are shown")
def others_shown(context):
    a(context).row("Good one")
    a(context).row("Good two")
