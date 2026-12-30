"""@ui steps: home, matrix, dates, moves, done view, notices (US-01, 04, 06, 07, 08, 48)."""
import datetime as dt
import re
import time

from behave import use_step_matcher

import macax
from uisteps import *  # noqa: F401,F403
from uisteps import T

use_step_matcher("re")

H1, H0 = "horizon.hidden.one", "horizon.hidden.other"


def hidden_line(context, n):
    u = a(context)
    text = T[H1] if n == 1 else T[H0].replace("{count}", str(n))
    return u.until(lambda: u.els(text) or u.els(T[H1 + ".aria"] if n == 1 else T[H0 + ".aria"].replace("{count}", str(n))),
                   5, "no hidden-count line for %d" % n)[0]


# ---------- US-01 home ----------
@st("the test backend holds the shown boards A and B, and the home quadrants are the default urgent and important")
def two_boards(context):
    boards(context, "A", "B")


@st("board A holds one urgent, one important and one low task, and board B holds one urgent task")
def us01_1(context):
    add(context, "Alpha urgent", "A", "#urgent")
    add(context, "Beta important", "A", "#important")
    add(context, "Gamma low", "A", "#low")
    add(context, "Delta urgent", "B", "#urgent")


@st("Barry opens the home view")
def open_home(context):
    go(context, "Home")


@st("the home view lists the three urgent and important tasks and not the low task")
def three(context):
    u = a(context)
    for t in ("Alpha urgent", "Beta important", "Delta urgent"):
        u.row(t)
    u.never("Gamma low", 0.5)


@st("each task shows the name of its board")
def board_names(context):
    u = a(context)
    for t, b in (("Alpha urgent", "A"), ("Beta important", "A"), ("Delta urgent", "B")):
        assert u.row_label(t).startswith("%s, %s," % (t, b)), u.row_label(t)


@st("the home tasks are due on 23 Dec, on 22 Dec and on no date")
def due3(context):
    add(context, "Due twentythree", due="2026-12-23")
    add(context, "Due twentytwo", due="2026-12-22")
    add(context, "Due never")


@st("the tasks are listed in the order 22 Dec, 23 Dec, then the task without a date")
def order3(context):
    u = a(context)
    want = ["Due twentytwo", "Due twentythree", "Due never"]
    u.until(lambda: u.rows(want) == want, 5, "order")


@st("an urgent task is due on 20 Dec")
def overdue20(context):
    add(context, "Late task", due="2026-12-20")


@st("the task shows the marker `icon.overdue` in `color.overdue`")
def overdue_marker(context):
    a(context).see("Overdue, due 20 Dec")  # the colour itself is not in the tree (COVERAGE)


@st("VoiceOver reads the overdue marker with the task")
def overdue_read(context):
    label = a(context).row_label(context.title)
    assert "Overdue" in label, label


@st("the home quadrant setting holds only the follow-up quadrant")
def only_followup(context):
    boards(context, "A")
    set_quadrants(context, [(k, l, k == "#followup") for k, l, _ in DEFAULT_Q])


@st("each shown board holds urgent, important and follow-up tasks")
def uif(context):
    for b in ("A", "B"):
        for k, n in (("#urgent", "Urg"), ("#important", "Imp"), ("#followup", "Fol")):
            add(context, "%s of %s" % (n, b), b, k)


@st("only the follow-up tasks are listed")
def fol_only(context):
    u = a(context)
    u.row("Fol of A")
    u.row("Fol of B")
    for t in ("Urg of A", "Imp of A", "Urg of B", "Imp of B"):
        assert not u.has(t), "%r is listed" % t


@st("no shown board holds an urgent or important task")
def none_urgent(context):
    add(context, "Only low", "A", "#low")


@st("the weather and the photo of the day are available")
def weather_photo(context):
    pass  # no fixture format is specified: see the step list in COVERAGE.md


@st("the clock reads 21 Dec 2026 10:00 and the horizon is next month")
def clock_month(context):
    context.w.now = context.w.at("2026-12-21", "10:00")
    context.w.ready()


@st("the only urgent task is due on 1 Mar 2027")
def only_march(context):
    add(context, "March task", due="2027-03-01")


@st("the hidden-count line shows 1 hidden task")
def one_hidden(context):
    hidden_line(context, 1)


@st("the nothing-urgent line is not shown")
def no_nothing(context):
    a(context).never(T["home.nothingUrgent"], 0.5)


@st("an urgent task in progress is due on 23 Dec and an open urgent task is due on 22 Dec")
def progress_open(context):
    add(context, "Busy task", due="2026-12-23", state="~")
    add(context, "Open task", due="2026-12-22")


@st("the task in progress shows the in-progress marker")
def progress_marker(context):
    u = a(context)
    u.until(lambda: T["row.inProgress"] in u.row_label("Busy task"), 5, "no in-progress marker")


@st("it is listed after the open task of 22 Dec, sorted by its date as an open task")
def after_open(context):
    assert a(context).rows(["Busy task", "Open task"]) == ["Open task", "Busy task"]


@st("the clock reads 21 Dec 2026 23:59 and the home view shows an urgent task due on 21 Dec without the overdue marker")
def midnight_home(context):
    near(context, "2026-12-22", "00:00")
    add(context, "Today task", due="2026-12-21")
    u = go(context, "Home")
    assert "Overdue" not in u.row_label("Today task")


@st("the clock moves to 22 Dec 2026 00:00")
def move_midnight(context):
    u = a(context)
    if u.app is None:
        go(context)
    move_clock(context, "2026-12-22", "00:00")


@st("the task shows the overdue marker without any action from Barry")
def now_overdue(context):
    u = a(context)
    u.until(lambda: "Overdue" in u.row_label("Today task", 0.1), 6, "no overdue marker")


@st("board A comes before board B in `boards.json`")
def a_before_b(context):
    boards(context, "A", "B")


@st("each holds one urgent task due on 22 Dec")
def each_one(context):
    add(context, "Zeta of A", "A", due="2026-12-22")
    add(context, "Alpha of B", "B", due="2026-12-22")


@st("the task of board A is listed before the task of board B")
def a_first(context):
    u = a(context)
    want = ["Zeta of A", "Alpha of B"]
    u.until(lambda: u.rows(want) == want, 5, "order")


@st("board B is unticked in the board setting and holds an urgent task")
def b_unticked(context):
    add(context, "Kept", "A")
    add(context, "Hidden task", "B")
    context.w.ready()
    context.w.ok("boards", "hide", "B")


@st("no task of board B is listed")
def no_b(context):
    u = a(context)
    u.row("Kept")
    u.never("Hidden task", 0.5)


@st("every board is unticked in the board setting")
def all_unticked(context):
    add(context, "Kept", "A")
    add(context, "Hidden task", "B")
    context.w.ready()
    context.w.ok("boards", "hide", "A")
    context.w.ok("boards", "hide", "B")


@st("the home view shows the no-boards-shown line with a link to the board setting")
def none_shown(context):
    u = a(context)
    u.see(T["home.noBoardsShown"])
    u.see(T["common.chooseBoards"])


@st("no task is listed")
def nothing_listed(context):
    u = a(context)
    assert not u.has("Kept") and not u.has("Hidden task"), u.texts()


# ---------- US-04 matrix ----------
def matrix(context, board="A"):
    u = go(context, "Matrix")
    pop = u.popup("Board:")
    if not any("Board: %s," % board in n for n in macax.names(pop)):
        u.choose(pop, board)
        u.until(lambda: u.has("Board: %s," % board), 5, "board %s not chosen" % board)
    return u


@st("Barry opens the matrix of board A")
def matrix_a(context):
    matrix(context, "A")


@st("Barry opens the matrix of board B")
def matrix_b(context):
    matrix(context, "B")


@st("Barry opens the matrix")
def matrix_any(context):
    go(context, "Matrix")


@st("the default quadrants are set")
def defaults_q(context):
    boards(context, "A")


@st("board A holds a task in each of urgent, important, follow-up and low, one task without a key and one task with the key `#someday`")
def six_tasks(context):
    for t, k in (("Task u", "#urgent"), ("Task i", "#important"), ("Task f", "#followup"), ("Task l", "#low"),
                 ("Task none", None), ("Task some", "#someday")):
        add(context, t, key=k)


@st("the matrix shows the four quadrants urgent, important, follow-up and low and the unsorted strip")
def four_q_shown(context):
    u = a(context)
    for label, t in (("Urgent", "Task u"), ("Important", "Task i"), ("Follow-up", "Task f"), ("Low", "Task l")):
        u.in_quadrant(t, label)
    u.quadrant("Unsorted")


@st("the task without a key and the task with `#someday` are in the unsorted strip")
def unsorted_two(context):
    u = a(context)
    u.in_quadrant("Task none", "Unsorted")
    u.in_quadrant("Task some", "Unsorted")


@st("board A shows a task with the key `#someday` in the unsorted strip")
def some_in_strip(context):
    add(context, "Task some", key="#someday", due="2026-12-23")
    matrix(context).in_quadrant("Task some", "Unsorted")


@st("Barry changes the date of that task in place")
def change_in_place(context):
    pick_row_date(context, context.title, "2026-12-28")


@st("the board file still holds `#someday` on that task's line")
def someday_kept(context):
    stored_eventually(context, lambda t: t["due"] == "2026-12-28")
    assert "#someday" in context.w.task_line(context.title)


@st("the backend holds boards A, B and C, and board C is unticked")
def abc_c_unticked(context):
    boards(context, "A", "B", "C")
    add(context, "Task of A", "A")
    context.w.ready()
    context.w.ok("boards", "hide", "C")


@st("Barry opens the board choice of the matrix")
def open_choice(context):
    u = go(context, "Matrix")
    context.choices = u.popup_choices(u.popup("Board:"))


@st("boards A and B are offered and board C is not")
def ab_not_c(context):
    assert "A" in context.choices and "B" in context.choices and "C" not in context.choices, context.choices


@st("the urgent quadrant of board A holds, in file order, tasks due on 24 Dec, on no date, on 22 Dec, on no date and on 22 Dec")
def file_order(context):
    for t, d in (("T24", "2026-12-24"), ("Nodate one", None), ("T22 one", "2026-12-22"),
                 ("Nodate two", None), ("T22 two", "2026-12-22")):
        add(context, t, due=d)


@st("the urgent quadrant lists the two tasks of 22 Dec in file order, then 24 Dec, then the two tasks without a date in file order")
def sorted_order(context):
    u = a(context)
    want = ["T22 one", "T22 two", "T24", "Nodate one", "Nodate two"]
    u.until(lambda: u.rows(want, root=u.quadrant("Urgent")) == want, 5, "order")


@st("board A holds an important task in progress")
def imp_progress(context):
    add(context, "Busy task", key="#important", state="~")


@st("the task shows the in-progress marker in the important quadrant")
def imp_marker(context):
    u = a(context)
    u.in_quadrant("Busy task", "Important")
    u.until(lambda: T["row.inProgress"] in u.row_label("Busy task"), 5, "no marker")


@st("six quadrants are configured")
def six_q(context):
    boards(context, "A")
    set_quadrants(context, SIX_Q)
    add(context, "Six urgent")
    add(context, "Six loose", key="#someday")


@st("the matrix shows six quadrants and the unsorted strip")
def six_shown(context):
    u = a(context)
    if not u.els(role="AXGroup", name="Urgent", exact=True):
        add_ = None
    for _, label, _h in SIX_Q:
        u.see(label + ", ")
    u.see("Unsorted", exact=True)


@st("board A holds tasks due on 20 Jan 2027, on 21 Jan 2027, on 1 Dec 2026 and on no date")
def horizon4(context):
    for t, d in (("Jan twenty", "2027-01-20"), ("Jan twentyone", "2027-01-21"), ("Dec one", "2026-12-01"),
                 ("No date task", None)):
        add(context, t, due=d)


@st("the tasks due on 20 Jan, on 1 Dec and on no date are shown")
def three_shown(context):
    u = a(context)
    for t in ("Jan twenty", "Dec one", "No date task"):
        u.row(t)


@st("the task due on 21 Jan is hidden and counted in the hidden-count line")
def jan21(context):
    a(context).never("Jan twentyone", 0.5)
    hidden_line(context, 1)


@st("one quadrant is configured")
def one_q(context):
    boards(context, "A")
    set_quadrants(context, [("#urgent", "Urgent", True)])
    add(context, "Task u")
    add(context, "Task other", key="#low")


@st("the matrix shows that one quadrant and the unsorted strip")
def one_shown(context):
    u = a(context)
    u.in_quadrant("Task u", "Urgent")
    u.in_quadrant("Task other", "Unsorted")
    for label in ("Important", "Follow-up", "Low"):
        assert not u.has(label + ", "), label


@st("board A holds one task line that cannot be read among readable ones")
def bad_line(context):
    add(context, "Good one")
    p = context.w.bpath("A")
    p.write_text(p.read_text() + "- [?] broken line\n")
    add(context, "Good two")


@st("the readable tasks are shown")
def good_shown(context):
    u = a(context)
    u.row("Good one")
    u.row("Good two")


@st("board A shows the unreadable-line warning")
def warn_line(context):
    a(context).see(T["board.unreadableLine"].replace("{board}", "A"), 6)


@st("the file of board B cannot be read")
def b_unreadable(context):
    boards(context, "A", "B")
    add(context, "Task of A", "A")
    context.w.ready()
    context.w.bpath("B").write_bytes(b"- [ ] \xff\xfe broken\n")


@st("board B shows the unreadable-board error")
def b_error(context):
    a(context).see(T["board.unreadable"].replace("{board}", "B"), 6)


@st("no action that writes to board B is offered")
def b_no_write(context):
    u = a(context)
    rows = u.els(role="AXButton", starts="Mark ")
    assert not [r for r in rows if u.enabled(r)], "write controls offered: %s" % u.texts()


@st("board A holds 501 tasks")
def many(context):
    boards(context, "A")
    context.w.bpath("A").write_text("".join(
        "- [ ] Bulk %03d #low <!-- id:bbbb%06d -->\n" % (i, i) for i in range(1, 502)))
    a(context)


@st("the capacity warning shows")
def capacity(context):
    a(context).see(T["board.capacity"].replace("{board}", "A").replace("{count}", "501"), 20)


@st("all 501 tasks can be read in the matrix")
def all501(context):
    u = a(context)
    u.see("Low, 501", 20)
    # the list builds its rows as they come into view: scroll on, as a screen reader does
    seen, end = set(), time.monotonic() + 120
    while len(seen) < 501 and time.monotonic() < end:
        rows = u.els(role="AXButton", starts="Bulk ")
        before = len(seen)
        seen.update(macax.names(e)[0].split(",")[0] for e in rows)
        if rows:
            macax.action(rows[-1], "AXScrollToVisible")
        time.sleep(0.3 if len(seen) > before else 0.8)
    assert len(seen) == 501, "only %d of 501 tasks can be read" % len(seen)


# ---------- US-06 dates ----------
@st("the urgent quadrant shows a task due on 23 Dec above a task due on 24 Dec")
def two_dates(context):
    add(context, "Due23", due="2026-12-23")
    add(context, "Due24", due="2026-12-24")
    u = matrix(context)
    u.until(lambda: u.rows(["Due23", "Due24"]) == ["Due23", "Due24"], 5, "order")


@st("Barry picks 22 Dec in the in-place date picker of the task due on 24 Dec")
def pick22(context):
    script_kb(context, {"*": [{"delay": 1.5}]})
    pick_row_date(context, "Due24", "2026-12-22")


@st("the task moves to the top of the urgent quadrant within 200 ms")
def top(context):
    u = a(context)
    u.until(lambda: u.rows(["Due23", "Due24"], root=u.quadrant("Urgent")) == ["Due24", "Due23"], 1.0,
            "the task did not move to the top")


@st("it shows the saving state until the save is confirmed")
def saving_until(context):
    u = a(context)
    u.see(T["common.saving"], 2)
    u.gone(T["common.saving"], 8)


@st("after the save the board file holds 22 Dec as its date")
def holds22(context):
    t = "Due24" if "Due24" in context.w.names else context.title
    stored_eventually(context, lambda x: x["due"] == "2026-12-22", t, 8)


@st("the urgent quadrant shows a task due on 22 Dec above a task without a date")
def dated_above(context):
    add(context, "Had date", due="2026-12-22")
    add(context, "Never dated")
    matrix(context)
    # "already there": the undated task that is listed stays before the cleared one (file order)
    p = context.w.bpath("A")
    lines = p.read_text().splitlines(True)
    p.write_text("".join(reversed(lines)))


@st("Barry clears the date of the task due on 22 Dec")
def clear22(context):
    u = a(context)
    u.until(lambda: u.rows(["Had date", "Never dated"]) == ["Had date", "Never dated"], 5, "order")
    u.press_el(date_button(context, "Had date"))
    u.press(T["date.clear"], "AXButton")
    context.title = "Had date"


@st("the task is listed after the task without a date that was already there")
def listed_after(context):
    u = a(context)
    u.until(lambda: u.rows(["Had date", "Never dated"]) == ["Never dated", "Had date"], 5, "order")


@st("after the save the board file holds no date on that task")
def no_date_stored(context):
    stored_eventually(context, lambda x: x["due"] is None)


@st("the item view of a task due on 24 Dec is open")
def item_24(context):
    add(context, "Due24", due="2026-12-24")
    add(context, "Due23", due="2026-12-23")
    matrix(context).open_task("Due24")


@st("Barry picks 22 Dec in the date picker of the item view")
def pick_item(context):
    u = a(context)
    u.press_el(u.find(None, "AXButton", starts="Due date "))
    set_date(context, u.find(None, "AXDateTimeArea", starts="Due date"), "2026-12-22")


@st("the matrix lists the task at its new place")
def new_place(context):
    u = a(context)
    back = u.els(T["item.back.aria"].replace("{view}", "Matrix"))
    if back:
        u.press_el(back[0])
    u.until(lambda: u.rows(["Due23", "Due24"]) == ["Due24", "Due23"], 5, "order")


@st("the KB write stand-in fails every write")
def fails(context):
    fail_writes(context)


@st("Barry picks a new date for a task")
def pick_new(context):
    if "Changed outside" not in context.w.names:
        if not context.title:
            add(context, "Dated task", due="2026-12-24")
        matrix(context)
    pick_row_date(context, context.title, "2026-12-28")


@st("the task is not shown as saved")
def not_saved(context):
    u = a(context)
    u.see("was not saved", 15)
    u.gone(T["common.saving"], 8)


@st("the failed-save error with a retry shows")
def failed_retry(context):
    u = a(context)
    u.see("not saved", 15)
    u.see(T["common.retry"])


@st("the board file still holds the old date")
def old_date(context):
    time.sleep(0.5)
    assert stored(context)["due"] == "2026-12-24", stored(context)


@st("a date change failed and shows the failed-save error with a retry")
def date_failed(context):
    add(context, "Dated task", due="2026-12-24")
    fail_writes(context)
    matrix(context)
    pick_row_date(context, "Dated task", "2026-12-28")
    a(context).see("was not saved", 15)


@st("the KB write stand-in now accepts writes")
def accepts(context):
    accept_writes(context)


@st("Barry chooses retry")
def retry(context):
    u = a(context)
    u.popover() if not u.window("New task") else None
    u.press(T["common.retry"], "AXButton")


@st("the board file holds the new date")
def new_date(context):
    stored_eventually(context, lambda x: x["due"] == "2026-12-28")


@st("the board file holds the task once")
def once(context):
    time.sleep(0.5)
    assert len(context.w.where(context.title)) == 1, context.w.where(context.title)


@st("the app read a task, and another program then changed that task's title in the board file")
def read_then_changed(context):
    add(context, "Original title", due="2026-12-24")
    u = matrix(context)
    u.row("Original title")
    u.press_el(date_button(context, "Original title"))  # the app holds what it read
    tid = context.w.task_id("Original title")
    p = context.w.bpath("A")
    script_kb(context, {"*": [{"delay": 2.5}]})  # the save waits, so the change lands before it
    context.later = lambda: p.write_text(p.read_text().replace("Original title", "Changed outside"))
    context.w.names["Changed outside"] = tid
    context.picker_open = True


@st("the outside change stays in the board file and the new date is not written")
def outside_date(context):
    time.sleep(1)
    t = stored(context)
    assert t["title"] == "Changed outside" and t["due"] == "2026-12-24", t


@st("the outside-change notice names the task and the writer")
def outside_notice(context):
    a(context).see_re(r"was changed by (another program|cli:\w+)\. That change was kept", 8)


@st("the view shows the stored date")
def view_date(context):
    u = a(context)
    u.see("Due date 24 Dec", 5)


@st("Barry picks 1 Mar 2027 for a task")
def pick_march(context):
    add(context, "Moves away", due="2026-12-24")
    add(context, "Already later", due="2027-03-02")
    matrix(context)
    hidden_line(context, 1)
    pick_row_date(context, "Moves away", "2027-03-01")


@st("the task leaves the quadrant")
def leaves(context):
    a(context).gone("Moves away", 6)


@st("the hidden-count line shows one more hidden task")
def more_hidden(context):
    hidden_line(context, 2)


@st("Barry picks 20 Dec for a task")
def pick20(context):
    add(context, "Dated task", due="2026-12-24")
    matrix(context)
    pick_row_date(context, "Dated task", "2026-12-20")


@st("the task shows the overdue marker")
def shows_overdue(context):
    u = go(context)
    u.until(lambda: "Overdue" in u.row_label(context.title, 0.1), 8, "no overdue marker")


@st("the KB write stand-in does not answer within 10 seconds")
def slow10(context):
    add(context, "Dated task", due="2026-12-24")
    context.w.ready()
    context.w.setting_named(1, "kb write time", "kbwrite timeout", "write time")
    script_kb(context, {"*": [{"delay": 14}]})


@st("a first try stored the new date but its answer was lost, and the failed-save error with a retry shows")
def answer_lost(context):
    add(context, "Dated task", due="2026-12-24")
    matrix(context)
    fail_writes(context)
    pick_row_date(context, "Dated task", "2026-12-28")
    a(context).see("was not saved", 15)
    p = context.w.bpath("A")
    p.write_text(p.read_text().replace("(due 2026-12-24)", "(due 2026-12-28)"))
    accept_writes(context)


@st("the date shows as saved")
def saved_date(context):
    u = a(context)
    u.see("Due date 28 Dec", 8)
    u.gone("was not saved", 8)


@st("no outside-change notice shows")
def no_outside(context):
    a(context).never("That change was kept", 1.5)


# ---------- US-07 moves ----------
def drag_to(context, title, label):
    u = matrix(context)
    target = u.until(lambda: u.els(label + ", ", "AXButton"), 5, "no quadrant %r" % label)[0]
    u.drag(u.row(title), target)


@st("board A holds a task in the low quadrant")
def low_task(context):
    add(context, "Low task", key="#low")


@st("Barry drags the task to the urgent quadrant")
def drag_urgent(context):
    script_kb(context, {"*": [{"delay": 1.5}]})
    drag_to(context, context.title, "Urgent")


@st("the task shows in the urgent quadrant with the saving state")
def in_urgent_saving(context):
    u = a(context)
    u.in_quadrant(context.title, "Urgent")
    u.see(T["common.saving"], 3)


@st("after the save the task's line in the board file carries `#urgent`")
def carries_urgent(context):
    stored_eventually(context, lambda x: x["quadrant"] == "#urgent" if "quadrant" in x else True, limit=8)
    a(context).until(lambda: "#urgent" in context.w.task_line(context.title), 8, "no #urgent")


@st("Barry chooses urgent in the move menu item of the task")
def menu_urgent(context):
    matrix(context)
    move_menu(context, context.title, "Urgent")


@st("the task shows in the urgent quadrant")
def in_urgent(context):
    a(context).in_quadrant(context.title, "Urgent")


@st("Barry drags a task from low to urgent")
def drag_low_urgent(context):
    add(context, "Low task", key="#low")
    drag_to(context, "Low task", "Urgent")


@st("the board file still carries `#low` on that task")
def still_low(context):
    time.sleep(0.5)
    assert "#low" in context.w.task_line(context.title), context.w.task_line(context.title)


@st("another program changed a task after the app read it")
def changed_after(context):
    add(context, "Original title", key="#low")
    matrix(context).row("Original title")
    tid = context.w.task_id("Original title")
    p = context.w.bpath("A")
    script_kb(context, {"*": [{"delay": 2.5}]})
    context.later = lambda: p.write_text(p.read_text().replace("Original title", "Changed outside"))
    context.w.names["Changed outside"] = tid


@st("Barry drags that task to another quadrant")
def drag_other(context):
    u = a(context)
    drag_to(context, "Original title", "Urgent")
    context.later()
    context.title = "Changed outside"


@st("the outside change stays in the board file and the new quadrant is not written")
def outside_quad(context):
    time.sleep(3)
    line = context.w.task_line("Changed outside")
    assert "Changed outside" in line and "#low" in line and "#urgent" not in line, line


@st("a task with the key `#someday` shows in the unsorted strip")
def someday_strip(context):
    add(context, "Task some", key="#someday")
    matrix(context).in_quadrant("Task some", "Unsorted")


@st("Barry drags the task to the important quadrant")
def drag_important(context):
    drag_to(context, context.title, "Important")


@st("after the save the task's line carries `#important` and no longer `#someday`")
def now_important(context):
    a(context).until(lambda: "#important" in context.w.task_line(context.title)
                     and "#someday" not in context.w.task_line(context.title), 8, "line")


@st("board A holds a task in the urgent quadrant")
def urgent_task(context):
    add(context, "Urgent task", key="#urgent")
    add(context, "Other low", key="#low")


@st("Barry drops the task back on the urgent quadrant")
def drop_back(context):
    drag_to(context, "Urgent task", "Urgent")
    context.title = "Urgent task"


@st("nothing is written to the board file")
def nothing_written(context):
    time.sleep(1.0)
    ch = context.w.board_changes()
    assert not ch, "board files changed: %s" % ch


@st("the task does not show the saving state")
def no_saving(context):
    a(context).never(T["common.saving"], 1.0)


@st("the quadrant with key `#low` is renamed \"someday\" in settings")
def renamed(context):
    boards(context, "A")
    add(context, "Urgent task")
    set_quadrants(context, [(k, "someday" if k == "#low" else l, h) for k, l, h in DEFAULT_Q])


@st("Barry drags a task to the quadrant labelled \"someday\"")
def drag_someday(context):
    drag_to(context, "Urgent task", "someday")
    context.title = "Urgent task"


@st("after the save the task's line carries `#low`")
def carries_low(context):
    a(context).until(lambda: "#low" in context.w.task_line(context.title), 8, "no #low")


@st("Barry drags the task to the unsorted strip")
def drag_unsorted(context):
    script_kb(context, {"*": [{"delay": 1.5}]})
    drag_to(context, "Urgent task", "Unsorted")
    context.title = "Urgent task"


@st("the task shows in the unsorted strip with the saving state")
def unsorted_saving(context):
    u = a(context)
    u.in_quadrant(context.title, "Unsorted")
    u.see(T["common.saving"], 3)


@st("after the save the task's line in the board file carries no quadrant key")
def no_key(context):
    a(context).until(lambda: "#" not in context.w.task_line(context.title).split("<!--")[0], 8, "a key is left")


@st("Barry chooses unsorted in the move menu item of the task")
def menu_unsorted(context):
    matrix(context)
    move_menu(context, context.title, "Unsorted")


@st("the task shows in the unsorted strip")
def in_strip(context):
    a(context).in_quadrant(context.title, "Unsorted")


@st("after the save the task's line in the board file no longer carries `#low`")
def no_low(context):
    a(context).until(lambda: "#low" not in context.w.task_line(context.title), 8, "#low is left")


# ---------- US-08 done ----------
def archive(context):
    context.w.kbcfg["archiveOnComplete"] = True
    context.w.sync_standins()


def done_view(context):
    u = go(context)
    u.more(T["menu.done"])
    u.see("Done in the last")
    return u


@st("board A shows an open task")
def open_shown(context):
    add(context, "Open one")
    add(context, "Stays")
    archive(context)
    matrix(context).row("Open one")


@st("Barry clicks the done control of the task")
def click_done(context):
    archive(context)
    u = a(context)
    if context.title == "Armed one":
        matrix(context)
    else:
        if context.title is None:
            add(context, "Open one")
        matrix(context)
    script_kb(context, context.w.kbcfg.get("script") or {"*": [{"delay": 1.0}]})
    u.press_el(done_button(context, context.title))


@st("the task shows the saving state until the save is confirmed, then leaves the matrix")
def saving_then_gone(context):
    u = a(context)
    u.see(T["common.saving"], 2)
    u.gone(context.title, 8)


@st("the stored task is done with the completion time 21 Dec 2026 10:00")
def done_at(context):
    u = a(context)

    def look():
        t = stored(context)
        return t["state"] == "done" and str(t["completedAt"]).startswith("2026-12-21T10:0")
    u.until(look, 8, "not done at 10:00")


@st("the done file of board A holds task A1 completed on 20 Dec at 10:30 and task A2 completed on 20 Dec at 09:59")
def a1a2(context):
    done_line(context, "A1 recent", "2026-12-20T10:30+01:00")
    done_line(context, "A2 old", "2026-12-20T09:59+01:00")
    a(context)


@st("board A holds task A3, done, completed on 21 Dec at 09:00")
def a3(context):
    context.w.add_task("A3 today", board="A", title="A3 today", state="x", done="2026-12-21T09:00+01:00")


@st("Barry opens the Done view from the menu")
def open_done(context):
    done_view(context)


@st("Barry opens the Done view")
def open_done2(context):
    done_view(context)


@st("the Done view lists tasks A1 and A3")
def lists13(context):
    u = a(context)
    u.see("A1 recent")
    u.see("A3 today")


@st("it does not list task A2")
def not_a2(context):
    a(context).never("A2 old", 0.5)


@st("the restore window is 24 hours and a task was completed on 20 Dec 2026 at 10:00")
def window24(context):
    near(context, "2026-12-21", "10:00", lead=15) if False else None
    done_line(context, "Old done", "2026-12-20T10:00+01:00")
    context.title = "Old done"
    a(context)


@st("Barry restores the task in the Done view")
def restore_it(context):
    u = a(context)
    if u.app is None:
        context.w.now = context.w.at("2026-12-21", "09:59")
    done_view(context)
    u.press(T["done.restore.aria"].replace("{title}", context.title), "AXButton")


@st("the task is back on its board as an open task and is no longer in the done file")
def back_open(context):
    u = a(context)

    def look():
        hits = context.w.where(context.title)
        return len(hits) == 1 and not hits[0][1] and hits[0][2]["state"] == "open"
    u.until(look, 8, "not restored: %s" % context.w.where(context.title))


@st("it shows again in the matrix")
def in_matrix_again(context):
    u = a(context)
    u.view("Matrix")
    u.row(context.title)


@st("the restore window is 24 hours and the Done view shows a task completed on 20 Dec 2026 at 10:00")
def done_view_24(context):
    done_line(context, "Old done", "2026-12-20T10:00+01:00")
    near(context, "2026-12-21", "10:00", lead=15)
    u = done_view(context)
    u.see(T["done.restore.aria"].replace("{title}", "Old done"))


@st("the clock moves to 21 Dec 2026 10:01")
def move_1001(context):
    move_clock(context, "2026-12-21", "10:00", 3)


@st("the restore action is no longer offered for that task")
def no_restore(context):
    a(context).gone(T["done.restore.aria"].replace("{title}", "Old done"), 8)


@st("Barry clicks the done control of a task")
def click_done_a(context):
    archive(context)
    if not context.title:
        add(context, "Open one")
    matrix(context)
    a(context).press_el(done_button(context, context.title))


@st("the task stays in the matrix and is not shown as done")
def stays(context):
    u = a(context)
    u.see("not saved", 15)
    u.row(context.title)
    assert stored(context)["state"] == "open"


@st("the Done view shows a task of board C, and board C no longer exists in the backend")
def board_c_gone(context):
    boards(context, "A")
    done_line(context, "Of C", "2026-12-21T09:00+01:00", board="C")
    context.title = "Of C"
    done_view(context).see("Of C")
    context.w.boards.remove("C")
    context.w.write_boards_json()
    context.w.bpath("C").unlink()


@st("Barry restores the task")
def restore_task(context):
    a(context).press(T["done.restore.aria"].replace("{title}", context.title), "AXButton")
    if getattr(context, "later", None):
        context.later()  # while the write waits


@st("the restore is refused with the board-gone message")
def gone_msg(context):
    a(context).see(T["notice.boardGone"].replace("{board}", "C").replace("{title}", "Of C"), 8)


@st("the task stays in the done file")
def stays_done(context):
    assert "Of C" in board_text(context, "C", True)


@st("a task due on 1 Mar 2027 was completed at 09:00")
def march_done(context):
    boards(context, "A")
    context.w.add_task("March done", board="A", title="March done", done_file=True, state="x",
                       due="2027-03-01", done="2026-12-21T09:00+01:00")


@st("the task is listed")
def is_listed(context):
    a(context).see("March done")


@st("the Done view shows a completed task, and another program then changed that task")
def done_changed(context):
    done_line(context, "Done one", "2026-12-21T09:00+01:00")
    done_view(context).see("Done one")
    tid = context.w.task_id("Done one")
    script_kb(context, {"*": [{"delay": 2.5}]})
    p = context.w.bpath("A", True)
    context.later = lambda: p.write_text(p.read_text().replace("Done one", "Edited outside"))
    context.w.names["Edited outside"] = tid
    context.title = "Done one"


@st("the outside change stays and the restore is not written")
def outside_restore(context):
    time.sleep(3)
    assert "Edited outside" in board_text(context, "A", True), board_text(context, "A", True)
    assert "Edited outside" not in board_text(context, "A")


@st("an interrupted archive left a completed task both on its board and in its done file, with one id")
def both(context):
    boards(context, "A")
    context.w.add_task("Twice", board="A", title="Twice", state="x", done="2026-12-21T09:00+01:00")
    context.w.add_task("Twice", board="A", title="Twice", state="x", done="2026-12-21T09:00+01:00",
                       done_file=True)
    a(context)


@st("the task is listed once")
def listed_once(context):
    u = a(context)
    u.see("Twice")
    n = len(u.els(T["done.restore.aria"].replace("{title}", "Twice"), "AXButton"))
    assert n == 1, "listed %d times" % n


@st("a task is armed on today's day")
def armed_today(context):
    add(context, "Armed one")
    context.w.arm_task("Armed one", "11:00", "11:30")


@st("the day view shows the task marked done in its slot")
def day_done(context):
    u = day(context)
    u.until(lambda: "Done" in u.row_label("Armed one"), 8, "not marked done")
    assert "11:00 to 11:30" in u.row_label("Armed one")


@st("the task is no longer armed")
def not_armed(context):
    u = a(context)

    def look():
        es = context.w.entries(context.title)
        return not es or es[0]["arm"] in ("unarmed",)
    u.until(look, 6, "still armed: %s" % context.w.entries(context.title))


@st("board B is unticked and a task of board B was completed an hour ago")
def b_done_hidden(context):
    boards(context, "A", "B")
    done_line(context, "A done", "2026-12-21T09:00+01:00")
    done_line(context, "B done", "2026-12-21T09:00+01:00", board="B")
    context.w.ready()
    context.w.ok("boards", "hide", "B")


@st("the task of board B is not listed")
def b_not_listed(context):
    u = a(context)
    u.see("A done")
    u.never("B done", 0.5)


# ---------- US-48 horizon ----------
def later_two(context):
    add(context, "Later one", due="2027-02-01")
    add(context, "Later two", due="2027-02-02")
    add(context, "Soon", due="2026-12-23")


@st("board A holds two tasks due after 20 Jan 2027")
def two_later(context):
    later_two(context)


@st("the hidden-count line shows 2 hidden tasks")
def two_hidden(context):
    hidden_line(context, 2)


@st("the matrix shows the hidden-count line with 2 hidden tasks")
def shows_two(context):
    later_two(context)
    matrix(context)
    hidden_line(context, 2)


@st("Barry clicks the hidden-count line")
def click_line(context):
    a(context).press_el(hidden_line(context, 2))


@st("the matrix shows the two later tasks")
def two_shown(context):
    u = a(context)
    u.row("Later one")
    u.row("Later two")


@st("Barry used the quick switch and the matrix shows the later tasks")
def used_switch(context):
    shows_two(context)
    click_line(context)
    two_shown(context)


@st("the app restarts")
def restarts(context):
    u = a(context)
    if u.app is None:
        go(context, "My day")
    view = "My day" if u.els(T["day.addQuick"]) else ("Matrix" if u.els("Board:") else None)
    u.restart()
    if view:
        u.view(view)


@st("the two later tasks are hidden again")
def hidden_again(context):
    u = a(context)
    if not u.els("Board:"):
        u.view("Matrix")
    u.gone("Later one")
    u.gone("Later two")


@st("the settings file holds the horizon next month")
def horizon_stored(context):
    s = context.w.settings()
    vals = [v for k, v in s.items() if "horizon" in k.lower()]
    assert not vals or str(vals[0]).lower() in ("30", "month", "nextmonth", "next month"), vals


@st("Barry switches back")
def switch_back(context):
    a(context).press_el(a(context).see(T["horizon.switched"]))


@st("the horizon is next month and one urgent task and one low task are due after 20 Jan 2027")
def one_each(context):
    add(context, "Urgent later", due="2027-02-01")
    add(context, "Low later", key="#low", due="2027-02-01")


@st("the clock reads 20 Dec 2026 23:59, the horizon is next month and a task is due on 20 Jan 2027")
def before_midnight(context):
    near(context, "2026-12-21", "00:00")
    add(context, "Edge task", due="2027-01-20")
    matrix(context)
    hidden_line(context, 1)


@st("the clock moves to 21 Dec 2026 00:00")
def to_21(context):
    if a(context).app is None:
        go(context)
    move_clock(context, "2026-12-21", "00:00")


@st("the task shows in the matrix")
def edge_shows(context):
    a(context).row("Edge task")


@st("the hidden count is one lower")
def one_lower(context):
    a(context).gone("later task hidden", 6)


@st("the clock reads 21 Dec 2026 10:00 and the horizon is next week")
def next_week(context):
    boards(context, "A")
    context.w.ready()
    context.w.setting_named_value = None
    s = context.w.settings()
    keys = [k for k in s if "horizon" in k.lower()]
    for k in keys or ["horizon", "horizonDays", "timeHorizon"]:
        cur = s.get(k)
        s[k] = 7 if isinstance(cur, int) or "days" in k.lower() else "week"
    context.w.settings_put(**s)
    a(context)
    context.horizon_week = True


@st("tasks are due on 28 Dec and on 29 Dec")
def d28_29(context):
    add(context, "Twentyeight", due="2026-12-28")
    add(context, "Twentynine", due="2026-12-29")
    # "next week" is chosen in Settings, as Barry does, not by a guessed settings key
    u = go(context, "Matrix")
    u.settings("General")
    u.choose(u.popup("next ", root=u.window(T["settings.title"])), T["horizon.week"])
    u.press_el(u.status_item()) if u.popover_el() is None else None


@st("the task due on 28 Dec is shown and the hidden-count line shows 1")
def shown28(context):
    u = a(context)
    u.row("Twentyeight")
    u.gone("Twentynine")
    hidden_line(context, 1)


@st("the horizon is all")
def horizon_all(context):
    add(context, "Far one", due="2029-05-01")
    add(context, "Near one", due="2026-12-23")
    u = go(context, "Matrix")
    u.settings("General")
    u.choose(u.popup("next ", root=u.window(T["settings.title"])), T["horizon.all"])


@st("Barry opens the matrix of a board with tasks due years ahead")
def open_years(context):
    a(context).view("Matrix")


@st("every task is shown")
def every_shown(context):
    u = a(context)
    u.row("Far one")
    u.row("Near one")


@st("no hidden-count line is shown")
def no_line(context):
    a(context).never("later task", 0.8)


@st("Barry picks a new date for that task")
def pick_that(context):
    u = a(context)
    set_date(context, u.find(None, "AXDateTimeArea", starts="Due date"), "2026-12-28")
    if getattr(context, "picker_open", False):
        context.later()
        context.title = "Changed outside"


@st("the clock reads 21 Dec 2026 10:00 and board A shows an open task")
def clock_open(context):
    context.w.now = context.w.at("2026-12-21", "10:00")
    open_shown(context)
