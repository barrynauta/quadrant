"""@ui steps: My day (US-03, 12 to 15, 17, 18, 33)."""
import datetime as dt
import os
import shutil
import time

from behave import use_step_matcher

import macax
from uisteps import *  # noqa: F401,F403
from uisteps import T

use_step_matcher("re")

HOUR = 48.0  # token size.hour (SURFACES section 7): points per hour on the day grid


def pomodoro(context):
    u = go(context, "Home")
    u.press_el(u.find("Start a Pomodoro", "AXButton"))


def no_timer_strip(context):
    u = a(context)
    return not u.els(T["timer.stop.aria"])


def event(context, title, start, end):
    context.w.events.append({"title": title, "start": "2026-12-21T%s:00+01:00" % start,
                             "end": "2026-12-21T%s:00+01:00" % end, "allDay": False})


def planned(context, title, start, end, **kw):
    add(context, title, **kw)
    context.w.plan(title, start, end)
    context.title = title
    return title


def armed(context, title, start, end, at="08:00"):
    add(context, title)
    context.w.arm_task(title, start, end, at=at)
    context.title = title


def move_block(context, title, minutes):
    u = day(context)
    u.row(title)
    macax.set_attr(u.app.el, "AXFrontmost", True)
    time.sleep(1.5)  # a drag is taken only once the view has settled
    x, y = u.pt(u.row(title))
    assert u.popover_el() is not None, "the popover closed, so nothing is dragged"
    macax.drag((x - 40, y), (x - 40, y + minutes * HOUR / 60))
    time.sleep(0.8)


def resize_block(context, title, minutes):
    u = day(context)
    u.row(title)
    macax.set_attr(u.app.el, "AXFrontmost", True)
    time.sleep(1.5)  # a drag is taken only once the view has settled
    el = macax.attr(u.row(title), "AXParent")  # the block; its bottom edge resizes (P4)
    pos, size = macax.attr(el, "AXPosition"), macax.attr(el, "AXSize")
    p = macax.AX.AXValueGetValue(pos, macax.AX.kAXValueCGPointType, None)[1]
    s = macax.AX.AXValueGetValue(size, macax.AX.kAXValueCGSizeType, None)[1]
    start = (p.x + s.width / 3, p.y + s.height - 2)
    # no second "bring to front" here: it can close the popover, and the drag would hit what is behind it
    assert u.popover_el() is not None, "the popover closed, so nothing is dragged"
    macax.drag(start, (start[0], start[1] + minutes * HOUR / 60))
    time.sleep(0.8)


def editor_time(context, hm):
    u = a(context)
    area = u.find(None, "AXDateTimeArea", root=u.popover_el())
    stamp = context.w.at(context.w.today().isoformat(), hm).timestamp()
    from Foundation import NSDate
    assert macax.set_attr(area, "AXValue", NSDate.dateWithTimeIntervalSince1970_(stamp)), "no time value"
    time.sleep(0.4)


def send_to_day(context, title=None):
    u = go(context, "Matrix")
    u.menu(u.row(title or context.title), T["rowMenu.sendToDay"])


def take_off(context, title=None):
    u = day(context)
    u.menu(u.row(title or context.title), T["dayMenu.takeOff"])


def quick_block(context, title, limit=6.0):
    return a(context).find(None, "AXButton", limit=limit, starts=title + ", ")


def quick_add(context, title, start=None, length=None, confirm=True):
    u = day(context)
    u.press(T["day.addQuick"], "AXButton")
    f = u.field(T["editor.field.title"], root=u.popover_el())
    if len(title) > 60:
        macax.set_attr(f, "AXValue", title)
    else:
        u.type_into(f, title)
    if start:
        editor_time(context, start)
    if length:
        u.type_into(u.field(T["editor.field.length"], root=u.popover_el()), str(length))
    if confirm:
        u.press(T["editor.add"], "AXButton")


def readonly(path, context):
    os.chmod(path, 0o500)
    context.w.cleanups.append(lambda: os.chmod(path, 0o700))


def fail_day_writes(context):
    context.w.state.mkdir(mode=0o700, exist_ok=True)
    readonly(context.w.state, context)


def day_entries(context):
    d = context.w.day_file() or {}
    return d


def quick_items_in_file(context):
    out = []

    def walk(n):
        if isinstance(n, dict):
            if n.get("kind") == "quick":
                out.append(n)
            for v in n.values():
                walk(v)
        elif isinstance(n, list):
            for v in n:
                walk(v)
    walk(context.w.day_file())
    return out


# ---------- US-03 Pomodoro ----------
@st("the Stint stand-in is idle and the clock reads 10:00")
def idle10(context):
    context.w.clock("10:00")
    context.w.ready()
    context.w.idle()


@st("the Pomodoro durations are the defaults of 25 and 5 minutes")
def pom_default(context):
    boards(context, "A")


@st("Barry clicks the Pomodoro button on the home view")
def click_pom_home(context):
    boards(context, "A")
    pomodoro(context)


@st("the Stint stand-in receives one start request with focus until 10:25 and a break until 10:30, from Quadrant and without a task")
def pom_request(context):
    r = wait_start(context)
    check_start(context, "10:25", "10:30", r)
    assert opt(r, "--from") == "quadrant" and "--ref" not in r, r


@st("the app shows the timer as a timer without a task")
def no_task_timer(context):
    u = day(context)
    u.see(T["timer.noTask"], 6)


@st("Barry chooses the Pomodoro menu item")
def pom_menu(context):
    boards(context, "A")
    go(context).more(T["menu.pomodoro"])


@st("the Stint stand-in receives one start request with focus until 10:25 and a break until 10:30")
def pom_req2(context):
    check_start(context, "10:25", "10:30")


@st("the Pomodoro durations are set to 50 and 10 minutes and the clock reads 10:00")
def pom_set(context):
    boards(context, "A")
    context.w.idle()
    u = go(context)
    u.settings(T["settings.tab.day"])
    win = u.window(T["settings.title"])
    u.type_into(u.field(T["settings.pomodoroFocus"], root=win), "50", "return")
    u.type_into(u.field(T["settings.pomodoroBreak"], root=win), "10", "return")


@st("Barry clicks the Pomodoro button")
def click_pom(context):
    boards(context, "A")
    pomodoro(context)


@st("the start request has focus until 10:50 and a break until 11:00")
def req50(context):
    check_start(context, "10:50", "11:00")


@st("the Stint stand-in shows a running timer and refuses a start with its own message")
def refuses(context):
    boards(context, "A")
    context.w.ready()
    running(context, "10:20")
    script_stint(context, start=[{"kind": "refuse", "exit": 2, "message": "a timer is already running"}])


@st("the Stint stand-in receives the start request")
def got_start(context):
    wait_start(context)


@st("the app shows Stint's refusal message (cleaned as ARCHITECTURE 5.6 says, otherwise as Stint worded it)")
def refusal_shown(context):
    a(context).see("a timer is already running", 8)


@st("the running timer is left alone")
def alone(context):
    time.sleep(1)
    assert not context.w.requests("stop") and not context.w.requests("retime")


@st("Stint is not installed")
def no_stint(context):
    boards(context, "A")
    context.w.ready()
    context.stint_file = context.w.stint_path
    os.rename(context.stint_file, str(context.stint_file) + ".away")


@st("the Stint stand-in does not answer within 3 seconds")
def silent(context):
    boards(context, "A")
    context.w.ready()
    context.w.idle()
    script_stint(context, start=[{"kind": "silent"}])


@st("its status then shows a timer from Quadrant started at the request time")
def status_after(context):
    context.status_after = True


@st("its status then shows no timer")
def status_none(context):
    context.status_after = False


@st("the app shows that timer as the running timer without a task")
def that_timer(context):
    wait_start(context)
    w = context.w
    w.status_write(state="running", phase="focus", ends=w.iso(w.at("2026-12-21", "10:25")), started=w.iso(),
                   remaining=1500, **{"from": "quadrant"})
    time.sleep(4)
    u = day(context)
    u.see(T["timer.noTask"], 8)


@st("no notice is shown")
def no_notice(context):
    u = a(context)
    u.never("Stint could not", 1.0)
    u.never("Dismiss notice", 0.5)


@st("the failed-request notice names what failed")
def failed_notice(context):
    u = a(context)
    u.popover()
    u.see_re(r"Stint could not (start the timer|stop the timer|read the timer status|change)", 12)


# ---------- US-12 calendar ----------
def inclusion(context, on):
    u = a(context)
    u.settings(T["settings.tab.day"])
    u.toggle(T["settings.calendar"], on, root=u.window(T["settings.title"]))
    time.sleep(0.5)


@st("calendar inclusion is on and the day view shows events, a scheduled task and a quick item")
def events_all(context):
    add(context, "Sched")
    event(context, "Standup", "09:00", "09:30")
    context.w.ready()
    context.w.quick_item("Quickie", "13:00", "13:30")
    context.w.plan("Sched", "11:00", "11:30")
    u = day(context)
    for t in ("Standup", "Sched", "Quickie"):
        u.see(t)


@st("Barry turns calendar inclusion off in settings")
def turn_off(context):
    inclusion(context, False)


@st("at the next refresh, without a restart, the day view shows only the scheduled task and the quick item")
def only_two(context):
    u = day(context)
    u.gone("Standup", 8)
    u.see("Sched")
    u.see("Quickie")


@st("Barry opens the day view")
def open_day(context):
    if not context.w.boards:
        boards(context, "A")
    day(context)


@st("the day view shows no events")
def no_events(context):
    a(context).never("calendar event", 0.8)


@st("it shows the calendar-off line that says where to turn access on")
def cal_off(context):
    a(context).see(T["day.calendarOff"])


@st("the horizon is next month and a task due on 1 Mar 2027 is on today's day")
def far_on_day(context):
    planned(context, "Far task", "11:00", "11:30", due="2027-03-01")


@st("the task is shown in its slot")
def in_slot(context):
    block_times(context, context.title, "11:00", "11:30")


# ---------- US-13 plan from the matrix ----------
@st("the clock reads 09:05, the day is empty and a task has no duration")
def t0905(context):
    context.w.clock("09:05")
    add(context, "Plain task")


@st("Barry chooses send-to-my-day on the task in the matrix")
def send_matrix(context):
    context.w.before = context.w.snapshot()
    send_to_day(context)


@st("the day view shows the task from 09:15 to 09:45")
def t0915(context):
    day(context)
    block_times(context, context.title, "09:15", "09:45")


@st("the task in the matrix shows that it is on today's day with its start time")
def chip(context):
    u = a(context)
    start = context.w.entry(context.title)["start"]
    u.view("Matrix")
    u.until(lambda: "My day " + start in u.row_label(context.title) or "On my day today at " + start in " ".join(u.texts()),
            6, "no on-day marker")


@st("the clock reads 09:05, the day is empty and a task has a duration of 45 minutes")
def t45(context):
    context.w.clock("09:05")
    add(context, "Plain task", dur=45)


@st("Barry chooses send-to-my-day in the item view of the task")
def send_item(context):
    u = go(context, "Matrix")
    u.open_task(context.title)
    u.press(T["item.sendToDay"], "AXButton")


@st("the day view shows the task from 09:15 to 10:00")
def t1000(context):
    day(context)
    block_times(context, context.title, "09:15", "10:00")


@st("the clock reads 09:05 and a quick item runs from 09:15 to 09:45")
def quick_there(context):
    context.w.clock("09:05")
    boards(context, "A")
    context.w.ready()
    context.w.quick_item("Quickie", "09:15", "09:45")


@st("Barry chooses send-to-my-day on a task without a duration")
def send_nodur(context):
    if context.title is None:
        add(context, "Plain task")
    send_to_day(context)


@st("the day view shows the task from 09:45 to 10:15")
def t0945(context):
    day(context)
    block_times(context, context.title, "09:45", "10:15")


@st("the clock reads 21 Dec 2026 10:00")
def c1000(context):
    context.w.now = context.w.at("2026-12-21", "10:00")
    boards(context, "A")


@st("it shows 21 Dec")
def shows21(context):
    a(context).see("21 Dec 2026")


@st("the back and forward actions show 20 Dec and 22 Dec")
def arrows(context):
    u = a(context)
    u.press_el(u.find("Previous day,", "AXButton"))
    u.see("Sun, 20 Dec 2026", exact=True)
    u.press_el(u.find("Next day,", "AXButton"))
    u.press_el(u.find("Next day,", "AXButton"))
    u.see("Tue, 22 Dec 2026", exact=True)


@st("the write of the day plan fails")
def day_fails(context):
    add(context, "Plain task")
    go(context, "Matrix").row("Plain task")
    fail_day_writes(context)


@st("Barry chooses send-to-my-day on a task")
def send_a(context):
    send_to_day(context)


@st("the task is not shown as placed")
def not_placed(context):
    u = a(context)
    time.sleep(1)
    assert "My day " not in u.row_label(context.title), u.row_label(context.title)
    u.view("My day")
    u.never(context.title + ", ", 0.8) if not u.els("Your day was not saved") else None


@st("the clock reads 09:05, calendar inclusion is on and an event runs from 09:15 to 10:00")
def ev0915(context):
    context.w.clock("09:05")
    event(context, "Standup", "09:15", "10:00")
    add(context, "Plain task")


@st("the day view shows the task from 10:00 to 10:30")
def t1030(context):
    day(context)
    block_times(context, context.title, "10:00", "10:30")


@st("the clock reads 09:05 and a task is on today's day from 11:00 to 11:30")
def on1100(context):
    context.w.clock("09:05")
    planned(context, "Plain task", "11:00", "11:30")


@st("Barry chooses send-to-my-day on that task")
def send_that(context):
    # its row menu offers "Take off my day" (P1 R9), so the item view's button sends it
    u = go(context, "Matrix")
    u.open_task(context.title)
    u.press(T["item.sendToDay"], "AXButton")


@st("the day holds one entry for the task, from 09:15 to 09:45")
def one_entry(context):
    stored_times(context, context.title, "09:15", "09:45")


@st("a task of the unticked board B was put on today's day from the terminal")
def b_planned(context):
    boards(context, "A")
    add(context, "Board B task", "B")
    context.w.ready()
    context.w.ok("boards", "hide", "B")
    context.w.plan("Board B task", "11:00", "11:30")


@st("the task shows in its slot with the name of board B")
def with_b(context):
    u = a(context)
    u.until(lambda: u.row_label("Board B task").startswith("Board B task, B, 11:00 to 11:30"), 6, "block")


@st("a task is armed on today's day from 14:00 to 14:30")
def armed14(context):
    armed(context, "Armed one", "14:00", "14:30")


@st("Barry chooses the take-off-the-day menu item of the task in the day view")
def take_menu(context):
    context.w.before = context.w.snapshot()
    take_off(context)


@st("the day view no longer shows the task")
def not_on_day(context):
    a(context).gone(context.title + ", ", 6)


@st("the timer of a task on today's day runs in the Stint stand-in")
def runs_stint(context):
    add(context, "Timed one")
    context.w.run_timer("Timed one", "10:00", "11:00")
    context.title = "Timed one"
    context.setup_requests = len(context.w.requests())


@st("Barry chooses the take-off-the-day menu item of the task")
def take_menu2(context):
    take_off(context)


@st("the clock reads 23:50 and today's day is empty")
def late(context):
    context.w.clock("23:50")
    add(context, "Plain task")


@st("the day view of today shows the task from 23:45, cut at midnight")
def cut(context):
    day(context)
    a(context).until(lambda: "23:45 to " in a(context).row_label(context.title), 6, "not at 23:45")


@st("the task is not placed on tomorrow")
def not_tomorrow(context):
    assert not context.w.entries(context.title, "2026-12-22")


@st("the clock reads 09:05 and today's day has no free quarter hour left")
def full_day(context):
    context.w.clock("09:05")
    boards(context, "A")
    add(context, "All day block")
    context.w.plan("All day block", "09:15", "23:59")
    add(context, "Plain task")


@st("the task shows the overlap marker")
def overlaps(context):
    u = a(context)
    u.until(lambda: "Overlaps" in u.row_label(context.title), 6, "no overlap marker: " + u.row_label(context.title))


# ---------- US-14 quick items ----------
@st("today's day view is open")
def day_open(context):
    boards(context, "A")
    day(context)


@st("Barry adds a quick item at 14:00 for 60 minutes")
def add14(context):
    context.w.before = context.w.snapshot()
    quick_add(context, "Quickie", "14:00", 60)


@st("the day view shows the quick item from 14:00 to 15:00")
def q14(context):
    block_times(context, "Quickie", "14:00", "15:00")


@st("every board file is unchanged")
def boards_same(context):
    time.sleep(0.3)
    assert not context.w.board_changes(), context.w.board_changes()


@st("the clock reads 21 Dec 2026 23:59 and a quick item is on 21 Dec")
def q_late(context):
    boards(context, "A")
    context.w.ready()
    context.w.quick_item("Quickie", "22:00", "22:30")
    near(context, "2026-12-22", "00:00")
    day(context).see("Quickie")


@st("the quick item is gone from the day plan at the first refresh")
def q_gone(context):
    u = a(context)
    u.gone("Quickie", 8)
    u.until(lambda: not [q for q in quick_items_in_file(context) if q.get("title") == "Quickie"], 8,
            "still in day.json")


@st("today's day view shows a quick item and a scheduled task")
def q_and_s(context):
    add(context, "Sched")
    context.w.ready()
    context.w.quick_item("Quickie", "13:00", "13:30")
    context.w.plan("Sched", "11:00", "11:30")
    day(context).see("Quickie")


@st("Barry looks at the quick item")
def look_q(context):
    quick_block(context, "Quickie")


@st("the quick item shows no tomato icon and cannot be armed")
def q_no_arm(context):
    u = a(context)
    assert not u.els("focus for Quickie"), u.texts()
    items = u.menu_items(quick_block(context, "Quickie"))
    assert items and not [i for i in items if "rm" in i and ("Arm" in i or "Disarm" in i)], items


@st("today holds 50 quick items")
def fifty(context):
    import json
    boards(context, "A")
    context.w.ready()
    context.w.quick_item("Q01", "08:00", "08:15")
    data = context.w.day_file()

    def walk(node):
        if isinstance(node, list):
            for x in node:
                if isinstance(x, dict) and x.get("title") == "Q01":
                    for i in range(2, 51):
                        c = dict(x, title="Q%02d" % i)
                        for k in ("entryId", "id"):
                            if k in c:
                                c[k] = "q%09d" % i
                        node.append(c)
                    return True
                if walk(x):
                    return True
        elif isinstance(node, dict):
            return any(walk(v) for v in node.values())
        return False
    assert walk(data)
    (context.w.state / "day.json").write_text(json.dumps(data))
    a(context)


@st("Barry adds another quick item for today")
def add51(context):
    quick_add(context, "One too many")


@st("the refusal names the quick item limit")
def limit_refused(context):
    a(context).see(T["refuse.quick.limit"])


@st("the day plan still holds 50 quick items")
def still50(context):
    n = len(quick_items_in_file(context))
    assert n == 50, n


@st("the clock reads 21 Dec 2026 23:59 and a quick item is on 22 Dec")
def q22(context):
    boards(context, "A")
    context.w.ready()
    context.w.clock("10:00", "2026-12-22")
    context.w.quick_item("Tomorrow quick", "09:00", "09:30")
    near(context, "2026-12-22", "00:00")
    day(context)


@st("the quick item stays on 22 Dec")
def stays22(context):
    u = a(context)
    u.see("Tue, 22 Dec 2026", 8) if not u.els("Next day, Tue, 22") else u.press_el(u.find("Next day,", "AXButton"))
    u.see("Tomorrow quick", 6)


@st("today's day view shows a quick item")
def shows_q(context):
    boards(context, "A")
    context.w.ready()
    context.w.quick_item("Quickie", "13:00", "13:30")
    day(context).see("Quickie")


@st("the quick item is still shown")
def q_still(context):
    a(context).see("Quickie")


@st("Barry adds a quick item with a title of 201 characters")
def add201(context):
    quick_add(context, "x" * 201)


@st("nothing is added")
def nothing_added(context):
    time.sleep(0.5)
    assert not quick_items_in_file(context), context.w.day_file()


@st("Barry adds a quick item")
def add_q(context):
    if context.title is None:
        boards(context, "A")
    quick_add(context, "Quickie")


@st("the quick item is not shown as saved")
def q_not_saved(context):
    u = a(context)
    u.see("was not saved", 10)
    assert not quick_items_in_file(context)


@st("Barry chooses the remove menu item of the quick item")
def remove_q(context):
    u = a(context)
    context.w.before = context.w.snapshot()
    u.menu(quick_block(context, "Quickie"), T["dayMenu.removeQuick"])


@st("the day view no longer shows the quick item")
def q_removed(context):
    a(context).gone("Quickie", 6)


@st("today's day view shows the quick item \"Team mtg\"")
def team(context):
    boards(context, "A")
    context.w.ready()
    context.w.quick_item("Team mtg", "13:00", "13:30")
    day(context).see("Team mtg")


def rename(context, old, new):
    u = a(context)
    context.w.before = context.w.snapshot()
    u.menu(quick_block(context, old), T["dayMenu.renameQuick"])
    f = u.field(T["editor.field.title"], root=u.popover_el())
    if len(new) > 60:
        macax.set_attr(f, "AXValue", new)
    else:
        u.type_into(f, new)
    u.press(T["editor.save"], "AXButton")


@st("Barry changes its title to \"Team meeting\"")
def to_meeting(context):
    rename(context, "Team mtg", "Team meeting")


@st("the day view shows the quick item \"Team meeting\" in the same slot")
def meeting(context):
    block_times(context, "Team meeting", "13:00", "13:30")


@st("Barry changes its title to one of 201 characters")
def long_rename(context):
    rename(context, "Quickie", "y" * 201)


@st("the quick item keeps its old title")
def old_title(context):
    titles = [q.get("title") for q in quick_items_in_file(context)]
    assert titles == ["Quickie"], titles


# ---------- US-15 moving and resizing ----------
@st("a 30 minute task is on the day from 10:00 to 10:30 and the snap step is 15 minutes")
def d30(context):
    planned(context, "Block task", "10:00", "10:30")


@st("Barry drops the task at 11:07")
def drop1107(context):
    move_block(context, "Block task", 67)


@st("the task runs from 11:00 to 11:30")
def r1100(context):
    stored_times(context, context.title, "11:00", "11:30")


@st("a 30 minute task with a stored duration of 30 minutes is on the day from 10:00 to 10:30")
def stored30(context):
    planned(context, "Block task", "10:00", "10:30", dur=30)


@st("Barry drags its end to 10:52")
def end1052(context):
    resize_block(context, "Block task", 22)


@st("the task runs from 10:00 to 10:45")
def r1045(context):
    stored_times(context, context.title, "10:00", "10:45")


@st("the stored duration in the board file is still 30 minutes")
def dur30(context):
    assert stored(context)["durationMinutes"] == 30


@st("a task is on the day from 10:00 to 10:45 and the minimum length is 15 minutes")
def d45(context):
    planned(context, "Block task", "10:00", "10:45")


@st("Barry drags its end up to 10:05")
def end1005(context):
    resize_block(context, "Block task", -40)


@st("the task runs from 10:00 to 10:15")
def r1015(context):
    stored_times(context, context.title, "10:00", "10:15")


@st("the clock reads 09:05 and a task has a duration of 20 minutes")
def dur20(context):
    context.w.clock("09:05")
    add(context, "Block task", dur=20)


@st("Barry chooses send-to-my-day on the task")
def send_the(context):
    send_to_day(context)


@st("the day view shows the task from 09:15 to 09:35")
def t0935(context):
    day(context)
    block_times(context, context.title, "09:15", "09:35")


@st("a task is on the day from 10:00 to 10:30")
def on10(context):
    planned(context, "Block task", "10:00", "10:30", dur=30)


@st("Barry moves the task to 11:00 with the move menu item")
def menu_move(context):
    u = day(context)
    u.menu(u.row("Block task"), T["dayMenu.moveTo"])
    editor_time(context, "11:00")
    u.press(T["editor.move"], "AXButton")


@st("Barry sets 45 minutes with the resize menu item")
def menu_resize(context):
    u = day(context)
    u.menu(u.row("Block task"), T["dayMenu.resize"])
    u.type_into(u.field(T["editor.field.length"], root=u.popover_el()), "45")
    u.press(T["editor.set"], "AXButton")


@st("the stored duration is unchanged")
def dur_same(context):
    assert stored(context)["durationMinutes"] == 30


@st("task A is on the day from 10:00 to 10:30 and task B from 10:45 to 11:15")
def ab(context):
    planned(context, "Task A block", "10:00", "10:30")
    planned(context, "Task B block", "10:45", "11:15")


@st("Barry drags task B to start at 10:15")
def b1015(context):
    move_block(context, "Task B block", -30)


@st("both tasks show `icon.overlap` and the `color.overlap` edge")
def both_overlap(context):
    u = a(context)
    for t in ("Task A block", "Task B block"):
        u.until(lambda: "Overlaps" in u.row_label(t), 6, "no overlap on " + t)


@st("no prompt shows and neither task moves by itself")
def no_prompt(context):
    time.sleep(1)
    assert not a(context).els(role="AXSheet")
    stored_times(context, "Task A block", "10:00", "10:30")
    stored_times(context, "Task B block", "10:15", "10:45")


@st("task A is on the day from 10:00 to 10:30")
def only_a(context):
    planned(context, "Task A block", "10:00", "10:30")


@st("Barry places task B from 10:30 to 11:00")
def place_b(context):
    planned(context, "Task B block", "10:30", "11:00")
    day(context).row("Task B block")


@st("neither task shows the overlap marker")
def neither(context):
    u = a(context)
    for t in ("Task A block", "Task B block"):
        assert "Overlaps" not in u.row_label(t), u.row_label(t)


@st("two items on the day overlap")
def two_overlap(context):
    planned(context, "Task A block", "10:00", "10:30")
    planned(context, "Task B block", "10:15", "10:45")


@st("VoiceOver reads one of them")
def vo_reads(context):
    day(context).row("Task A block")


@st("VoiceOver reads the overlap marker")
def vo_overlap(context):
    u = a(context)
    assert "Overlaps" in u.row_label("Task A block"), u.row_label("Task A block")


@st("the snap step is set to 30 minutes and a task is on the day from 10:00 to 10:30")
def snap30(context):
    planned(context, "Block task", "10:00", "10:30")
    u = go(context)
    u.settings(T["settings.tab.day"])
    u.choose(u.popup("15 min", root=u.window(T["settings.title"])), "30 min")
    u.see("30 min", 5)
    # close Settings as a person would, so that it does not cover the day view during the drag
    u.press_el(macax.attr(u.window(T["settings.title"]), "AXCloseButton"))
    u.until(lambda: not u.window(T["settings.title"]), 5, "the settings window does not close")
    # the choice is saved; a fresh app process gives the drag a popover that no other window has touched
    time.sleep(0.8)
    u.restart(popover=False)


@st("Barry drops the task at 11:20")
def drop1120(context):
    move_block(context, "Block task", 80)


@st("the task runs from 11:30 to 12:00")
def r1130(context):
    stored_times(context, context.title, "11:30", "12:00")


@st("the clock reads 09:00 and an armed task is on the day from 10:00 to 11:00")
def armed9(context):
    context.w.clock("09:00")
    armed(context, "Armed one", "10:00", "11:00")


@st("Barry drags the task to 14:00")
def drag14(context):
    move_block(context, context.title, 240)


@st("the task is still armed, for 14:00 to 15:00")
def armed_at14(context):
    stored_times(context, context.title, "14:00", "15:00")
    assert context.w.arm(context.title) == "armed"


@st("a task is on the day of 21 Dec from 23:00 to 23:30")
def late_block(context):
    context.w.clock("22:50")
    planned(context, "Block task", "23:00", "23:30")


@st("Barry drags its end to 00:30")
def end0030(context):
    resize_block(context, "Block task", 90)


@st("the entry stays on 21 Dec and the day view of 21 Dec shows it cut at midnight")
def stays21(context):
    a(context).until(lambda: context.w.entry("Block task", "2026-12-21")["end"] != "23:30", 6, "not longer")
    assert not context.w.entries("Block task", "2026-12-22")
    a(context).row("Block task")


@st("a task is on the day from 10:00 to 10:30 and the write of the day plan fails")
def block_fail(context):
    planned(context, "Block task", "10:00", "10:30")
    day(context).row("Block task")
    fail_day_writes(context)


@st("Barry drags the task to 11:00")
def drag11(context):
    move_block(context, "Block task", 60)


@st("the task goes back to 10:00 to 10:30")
def back10(context):
    u = a(context)
    u.see("was not saved", 10)
    block_times(context, "Block task", "10:00", "10:30")


@st("calendar inclusion is on and an event of Home runs from 10:00 to 11:00")
def home_event(context):
    event(context, "Gym", "10:00", "11:00")
    add(context, "Block task")


@st("Barry places a task from 10:30 to 11:00")
def place1030(context):
    context.w.ready()
    context.w.plan("Block task", "10:30", "11:00")
    day(context).row("Block task")


@st("the task shows `icon.overlap` and the `color.overlap` edge")
def t_overlap(context):
    u = a(context)
    u.until(lambda: "Overlaps" in u.row_label("Block task"), 6, "no overlap marker")


@st("the event shows `icon.overlap` too")
def ev_overlap(context):
    u = a(context)
    u.until(lambda: [t for t in u.texts() if t.startswith("Gym, ") and "Overlaps" in t], 6, "no overlap on event")


# ---------- US-17 arming ----------
def tomato(context, title):
    u = day(context)
    return u.until(lambda: [e for e in u.els(role="AXButton") if any(
        n.startswith("Arm focus for %s:" % title) or n.startswith("Focus for %s:" % title)
        for n in macax.names(e))], 6, "no tomato control for %r" % title)[0]


def arm_state(context, title, word, limit=10.0):
    u = day(context)
    u.until(lambda: u.els("ocus for %s: %s" % (title, word)), limit, "%r is not %s" % (title, word))


def start_at(context, hm, lead=8):
    near(context, "2026-12-21", hm, lead)


def move_to(context, hm, extra=1.0):
    if a(context).app is None:
        day(context)
    move_clock(context, "2026-12-21", hm, extra)


@st("the clock reads 09:00 and a task is on the day from 10:00 to 11:00")
def at9(context):
    context.w.clock("09:00")
    planned(context, "Slot task", "10:00", "11:00")


@st("Barry clicks the tomato icon of the task")
def click_tomato(context):
    u = a(context)
    u.press_el(tomato(context, context.title))


@st("the task shows the armed state")
def is_armed(context):
    arm_state(context, context.title, "Armed")


@st("no request is sent to the Stint stand-in yet")
def none_yet(context):
    time.sleep(1.0)
    assert not starts(context), starts(context)


@st("the clock reads 09:59 and an armed task is on the day from 10:00 to 11:00")
def a959(context):
    armed(context, "Slot task", "10:00", "11:00")
    start_at(context, "10:00")


@st("the clock moves to 10:00")
def to10(context):
    move_to(context, "10:00")


@st("the Stint stand-in receives one start request with focus until 10:55 and a break until 11:00, for that task")
def r1055t(context):
    r = wait_start(context)
    check_start(context, "10:55", "11:00", r)
    assert opt(r, "--ref") == context.w.task_id(context.title) or context.title in " ".join(r), r


@st("today's day view shows a calendar event, a quick item and a scheduled task")
def three_kinds(context):
    add(context, "Sched")
    event(context, "Standup", "09:00", "09:30")
    context.w.ready()
    context.w.quick_item("Quickie", "13:00", "13:30")
    context.w.plan("Sched", "11:00", "11:30")
    u = day(context)
    for t in ("Standup", "Sched", "Quickie"):
        u.see(t)


@st("only the scheduled task shows a tomato icon")
def only_sched(context):
    u = a(context)
    u.find("Arm focus for Sched:", "AXButton")
    assert not u.els("ocus for Quickie") and not u.els("ocus for Standup"), u.texts()


@st("the clock reads 09:59 and an armed task is on the day from 10:00 to 10:15")
def a15(context):
    armed(context, "Slot task", "10:00", "10:15")
    start_at(context, "10:00")


@st("the start request has focus until 10:15 and no break")
def r15(context):
    r = wait_start(context)
    assert hm_of(opt(r, "--until")) == "10:15" and "--break-until" not in r, r


@st("the clock reads 09:59 and an armed task is on the day from 10:00 to 10:20")
def a20(context):
    armed(context, "Slot task", "10:00", "10:20")
    start_at(context, "10:00")


@st("the start request has focus until 10:15 and a break until 10:20")
def r20(context):
    check_start(context, "10:15", "10:20")


@st("the clock reads 10:10 and a task is on the day from 10:00 to 11:00")
def at1010(context):
    context.w.clock("10:10")
    context.w.ready()
    context.w.idle()
    planned(context, "Slot task", "10:00", "11:00")


@st("the Stint stand-in receives one start request at once with focus until 10:55 and a break until 11:00")
def r1055(context):
    n = getattr(context, "setup_starts", 0)
    check_start(context, "10:55", "11:00", wait_start(context, n + 1))


@st("task A runs its timer for 10:00 to 11:00 and task B is armed for 10:30 to 11:30")
def a_runs_b_armed(context):
    add(context, "Task A runner")
    add(context, "Task B waiter")
    context.w.arm_task("Task B waiter", "10:30", "11:30", at="09:00")
    context.w.run_timer("Task A runner", "10:00", "11:00", at="10:00")
    context.title = "Task B waiter"
    context.setup_requests = len(context.w.requests())


@st("the Stint stand-in refuses a second start because a timer is active")
def refuse_second(context):
    pass  # the stand-in refuses a start while its status shows a running timer


@st("the clock moves to 10:30")
def to1030(context):
    if a(context).app is None:
        start_at(context, "10:30")
    move_to(context, "10:30", 2)


@st("task B shows the waiting state")
def b_waiting(context):
    t = "Task B waiter" if "Task B waiter" in context.w.names else "Task B item"
    arm_state(context, t, "Waiting")


@st("no notice shows")
def shows_no_notice(context):
    u = a(context)
    u.never("Stint could not", 1.0)
    u.never("Dismiss notice", 0.5)


@st("task B waits for its slot of 10:30 to 11:30 while the timer of task A runs")
def b_waits(context):
    a_runs_b_armed(context)
    start_at(context, "11:00", 22)
    running(context, "11:00", "Task A runner")  # A's timer is still running when the app starts
    day(context)
    arm_state(context, "Task B waiter", "Waiting", 8)
    context.setup_starts = len(starts(context))


@st("Stint's status shows no running timer at 11:00")
def idle_at11(context):
    move_clock(context, "2026-12-21", "11:00", 0)
    context.w.sync_standins()
    context.w.status_write(state="idle", updated=context.w.iso(context.w.at("2026-12-21", "11:00")))


@st("the Stint stand-in receives one start request for task B with focus until 11:25 and a break until 11:30")
def b_start(context):
    u = a(context)
    n = context.setup_starts
    u.until(lambda: len(starts(context)) > n, 10, "no start for task B")
    time.sleep(0.5)
    new = starts(context)[n:]
    assert len(new) == 1 and opt(new[0], "--ref") == context.w.task_id("Task B waiter"), new
    check_start(context, "11:25", "11:30", new[0])


@st("task B waits for its slot of 10:30 to 11:00 while another timer runs until 11:30")
def b_waits_other(context):
    armed(context, "Task B waiter", "10:30", "11:00")
    start_at(context, "11:00", 10)
    running(context, "11:30")
    day(context)


@st("the clock moves to 11:00")
def to11(context):
    move_to(context, "11:00", 2)


@st("task B shows as missed")
def b_missed(context):
    arm_state(context, "Task B waiter", "Missed")


@st("a classic Pomodoro runs and a task is armed for 10:00 to 11:00")
def classic_armed(context):
    armed(context, "Slot task", "10:00", "11:00")
    start_at(context, "10:00")
    w = context.w
    w.status_write(state="running", phase="focus", ends=w.iso(w.at("2026-12-21", "10:20")),
                   started=w.iso(w.at("2026-12-21", "09:55")), remaining=1200, **{"from": "quadrant"})


@st("the Pomodoro keeps running")
def pom_runs(context):
    time.sleep(1)
    assert not context.w.requests("stop") and not context.w.requests("retime")


@st("the task shows the waiting state")
def waiting(context):
    arm_state(context, context.title, "Waiting")


@st("the task shows as missed")
def missed(context):
    arm_state(context, context.title, "Missed")


@st("a task is armed for 10:00 to 11:00 and Quadrant is not running at 10:00")
def not_running(context):
    armed(context, "Slot task", "10:00", "11:00")


@st("Barry launches Quadrant at 11:10")
def launch1110(context):
    context.w.now = context.w.at("2026-12-21", "11:10")
    day(context)


@st("the task shows as missed and no request is sent")
def missed_quiet(context):
    arm_state(context, context.title, "Missed")
    time.sleep(1)
    assert not starts(context), starts(context)


@st("another app paused a running timer and a task is armed for 10:00 to 10:30")
def paused_armed(context):
    armed(context, "Slot task", "10:00", "10:30")
    start_at(context, "10:30", 10)
    w = context.w
    w.status_write(state="paused", phase="focus", remaining=1200, task="Other work",
                   updated=w.iso(w.at("2026-12-21", "10:29")), **{"from": "otherapp"})
    context.setup_requests = len(w.requests())


@st("Quadrant sent no start, no stop and no resume request")
def sent_none(context):
    new = context.w.requests()[context.setup_requests:]
    assert not new, new


@st("task A was armed before task B and both slots begin at 10:00")
def ab_armed(context):
    add(context, "Task A first")
    add(context, "Task B item")
    context.w.arm_task("Task A first", "10:00", "11:00", at="08:00")
    context.w.arm_task("Task B item", "10:00", "11:00", at="09:00")
    context.title = "Task A first"
    start_at(context, "10:00")


@st("the start request is for task A")
def for_a(context):
    r = wait_start(context)
    assert opt(r, "--ref") == context.w.task_id("Task A first"), r


@st("its status then shows a timer for the task's id")
def status_for_task(context):
    context.status_for_task = True


@st("the slot of the armed task begins")
def slot_begins(context):
    w = context.w
    move_to(context, "10:00", 0.5)
    a(context).until(lambda: starts(context), 8, "no start request")
    w.status_write(state="running", phase="focus", ends=w.iso(w.at("2026-12-21", "10:55")), started=w.iso(),
                   remaining=3300, ref=w.task_id(context.title), task=context.title, **{"from": "quadrant"})
    time.sleep(3)


@st("the task shows the running state and no notice shows")
def running_state(context):
    arm_state(context, context.title, "Running")
    shows_no_notice(context)


@st("the short-task threshold is 30 minutes and an armed task is on the day from 10:00 to 10:25")
def thr30(context):
    boards(context, "A")
    context.w.setting_named(30, "threshold", "short task")
    armed(context, "Slot task", "10:00", "10:25")
    start_at(context, "10:00")


@st("the start request has focus until 10:25 and no break")
def r25(context):
    r = wait_start(context)
    assert hm_of(opt(r, "--until")) == "10:25" and "--break-until" not in r, r


@st("Barry launches Quadrant at 10:20")
def launch1020(context):
    context.w.now = context.w.at("2026-12-21", "10:20")
    context.w.ready()
    context.w.idle()
    day(context)


@st("the Stint stand-in receives one start request at once, with focus until 10:55 and a break until 11:00")
def r1055c(context):
    check_start(context, "10:55", "11:00")


# ---------- US-18 timer display ----------
def timer_status(context, ends_min, phase="focus", now="10:00", **kw):
    boards(context, "A")
    context.w.ready()
    w = context.w
    w.now = w.at("2026-12-21", now)
    end = w.now + dt.timedelta(minutes=ends_min)
    w.status_write(state=kw.pop("state", "running"), phase=phase, ends=w.iso(end), started=w.iso(),
                   remaining=ends_min * 60, **dict({"from": "quadrant"}, **kw))


@st("the Stint stand-in status shows a planned task in focus, ending in 12 minutes")
def st12(context):
    planned(context, "Timed one", "10:00", "11:00")
    timer_status(context, 12, ref=context.w.task_id("Timed one"), task="Timed one")


@st("the day view shows 12 minutes left and the focus state as text")
def left12(context):
    u = a(context)
    u.see_re(r"\b1[12] min left", 6)
    u.see("Focus")


@st("the menu bar shows the running timer with 12 minutes left")
def bar12(context):
    u = a(context)
    u.until(lambda: any("1%s min left" % d in n for n in macax.names(u.status_item()) for d in "12"), 6,
            "menu bar: %s" % macax.names(u.status_item()))


@st("Quadrant draws no tomato")
def no_tomato(context):
    a(context)  # a drawing cannot be read from the tree (COVERAGE); only the text timer is checked


@st("the Stint stand-in status shows the break of a planned task, ending in 4 minutes")
def brk4(context):
    planned(context, "Timed one", "09:00", "10:05")
    timer_status(context, 4, phase="break", ref=context.w.task_id("Timed one"), task="Timed one")


@st("the day view shows 4 minutes left and the break state as text")
def left4(context):
    u = a(context)
    u.see_re(r"\b[34] min left", 6)
    u.see("Break")


@st("the Stint stand-in status shows a timer in focus with 12 minutes left")
def vo12(context):
    timer_status(context, 12, task="Other work")


@st("VoiceOver reads the timer in the day view")
def vo_timer(context):
    day(context)


@st("VoiceOver reads the time left and the focus state")
def vo_timer_text(context):
    a(context).see_re(r"Focus, 1[12] min left", 6)


@st("another app paused the running timer")
def app_paused(context):
    timer_status(context, 12, state="paused", task="Other work", **{"from": "otherapp"})
    context.setup_requests = len(context.w.requests())


@st("the timer shows as paused")
def shows_paused(context):
    a(context).see("Paused", 6)


@st("Quadrant sends no resume request")
def no_resume(context):
    time.sleep(1)
    assert not context.w.requests("resume"), context.w.requests()


@st("the Stint stand-in status shows a timer started by another app")
def other_app(context):
    timer_status(context, 12, task="Other work", **{"from": "otherapp"})


@st("Barry opens the app")
def open_app(context):
    boards(context, "A")
    go(context)


@st("the app shows it as a timer without a task")
def without_task(context):
    day(context).see(T["timer.noTask"], 6)


@st("`focus start` from the terminal started the timer of task T")
def cli_started(context):
    add(context, "Timed one")
    context.w.run_timer("Timed one", "10:00", "11:00", at="10:00")


@st("the timer shows with task T")
def with_t(context):
    a(context).see_re(r"min left, Timed one", 6)


@st("the Stint-missing line shows where the timer would be")
def missing_line(context):
    a(context).see(T["day.stintMissing"], 6)


@st("the rest of the day view works")
def rest_works(context):
    u = a(context)
    u.press_el(u.find("Next day,", "AXButton"))
    u.see("Tue, 22 Dec 2026")
    u.find(T["day.addQuick"], "AXButton", True)


@st("the Stint status file cannot be read")
def bad_status(context):
    boards(context, "A")
    context.w.ready()
    context.w.status_file.write_text("{ not json")


@st("the app reads the timer status")
def reads_status(context):
    day(context)
    time.sleep(2)


@st("the app shows a running timer that ends at 10:30:00")
def ends1030(context):
    boards(context, "A")
    context.w.ready()
    near(context, "2026-12-21", "10:30", 10)
    running(context, "10:30")
    day(context).see("min left", 6)


@st("Stint's status shows no timer from 10:30:00")
def none1030(context):
    move_clock(context, "2026-12-21", "10:30", 0)
    context.w.status_write(state="idle", updated=context.w.iso(context.w.at("2026-12-21", "10:30")))


@st("by 10:30:02 the app no longer shows a running timer")
def gone1030(context):
    a(context).gone("min left", 2.5)


@st("the Stint status says running with an end of 10:30:00 and the clock reads 10:30:06")
def past_end(context):
    boards(context, "A")
    context.w.ready()
    w = context.w
    running(context, "10:30")
    w.now = w.at("2026-12-21", "10:30") + dt.timedelta(seconds=6)


@st("the app reads the status")
def app_reads(context):
    day(context)
    time.sleep(1.5)


@st("the app shows no running timer")
def no_running(context):
    a(context).never("min left", 1.0)


# ---------- US-33 stop and disarm ----------
def stop(context):
    u = day(context)
    u.press(T["timer.stop.aria"], "AXButton")


@st("a timer runs for a task on the day from 10:00 to 11:00")
def runs_task(context):
    runs_stint(context)


@st("Barry presses stop")
def press_stop(context):
    path = getattr(context, "stint_file", None)
    if path:  # Stint goes away while its timer is on screen
        os.rename(str(path) + ".away", path)
        running(context, "11:00", "Started before Stint was removed")
        u = day(context)
        u.find(T["timer.stop.aria"], "AXButton", True)
        os.rename(path, str(path) + ".away")
    stop(context)


@st("the task stays on the day, unarmed, and its state is unchanged")
def unarmed_state(context):
    u = a(context)
    u.until(lambda: context.w.arm(context.title) == "unarmed", 8, "arm: %s" % context.w.entries(context.title))
    assert stored(context)["state"] == "open"


@st("the clock reads 09:00 and a task is armed for 10:00 to 11:00")
def armed_9(context):
    context.w.clock("09:00")
    armed(context, "Slot task", "10:00", "11:00")


@st("Barry disarms the task")
def disarm(context):
    u = day(context)
    u.menu(u.row(context.title), T["dayMenu.disarm"])


@st("the task shows as unarmed")
def shows_unarmed(context):
    arm_state(context, context.title, "Not armed")


@st("at 10:00 no start request is sent")
def none_at10(context):
    # the app is started again just before the slot: a running app's clock cannot be moved by an hour
    a(context).quit()
    a(context).app = None
    context.w.app_clock = None
    near(context, "2026-12-21", "10:00", 6)
    day(context)
    move_clock(context, "2026-12-21", "10:00", 2)
    assert not starts(context), starts(context)


@st("a timer started by another app runs")
def other_runs(context):
    boards(context, "A")
    context.w.ready()
    running(context, "10:20")
    context.setup_requests = len(context.w.requests())


@st("Barry presses stop in Quadrant")
def press_stop_q(context):
    stop(context)


@st("a timer runs for a planned task")
def runs_planned(context):
    runs_stint(context)


@st("Barry looks for a pause control in Quadrant")
def look_pause(context):
    day(context).see("min left")


@st("Quadrant offers no pause control")
def no_pause(context):
    u = a(context)
    u.press_el(u.status_item())
    u.popover()
    bad = [n for el in u.els(role="AXButton") + u.els(role="AXMenuItem") for n in macax.names(el)
           if "pause" in n.lower()]
    assert not bad, bad
    assert not [i for i in u.menu_items(u.row(context.title)) if "pause" in i.lower()]


@st("the Stint stand-in fails a stop request")
def stop_fails(context):
    runs_stint(context)
    script_stint(context, stop=[{"kind": "fail", "exit": 1, "message": "stop failed"}])


@st("the failed-request notice shows")
def failed_shows(context):
    a(context).see("Stint could not", 8)


@st("the task shows as running until Stint's status shows no timer")
def running_until(context):
    arm_state(context, context.title, "Running")
    context.w.idle()
    u = a(context)
    u.gone("ocus for %s: Running" % context.title, 40)


@st("task B waits while another timer runs")
def b_waits_timer(context):
    armed(context, "Task B waiter", "10:00", "11:00", at="08:00")
    start_at(context, "10:00", 6)
    running(context, "10:20")
    day(context)
    move_clock(context, "2026-12-21", "10:00", 1)
    arm_state(context, "Task B waiter", "Waiting")


@st("Barry disarms task B")
def disarm_b(context):
    u = day(context)
    u.menu(u.row("Task B waiter"), T["dayMenu.disarm"])


@st("task B shows as unarmed")
def b_unarmed(context):
    arm_state(context, "Task B waiter", "Not armed")


@st("no start request is sent for task B when the other timer ends")
def none_b(context):
    context.w.idle()
    time.sleep(7)
    assert not starts(context), starts(context)


@st("the clock reads 10:20, and Barry stopped the timer of a task on the day from 10:00 to 11:00")
def stopped(context):
    runs_stint(context)
    context.w.clock("10:20")
    stop(context)
    a(context).until(lambda: context.w.requests("stop"), 8, "no stop request")
    arm_state(context, context.title, "Not armed")
    context.setup_starts = len(starts(context))


@st("Barry clicks the tomato icon of the task again")
def tomato_again(context):
    a(context).press_el(tomato(context, context.title))




@st("the Stint stand-in does not answer within 3 seconds and its status then shows no timer")
def silent_none(context):
    silent(context)


@st("the Stint stand-in receives one `start` request with `--until` at 10:25 and `--from quadrant`, and no `--focus`, `--break` or break end (2-V8)")
def v1_start(context):
    r = wait_start(context)
    assert hm_of(opt(r, "--until")) == "10:25" and opt(r, "--from") == "quadrant", r
    assert not {"--focus", "--break", "--break-until"} & set(r), r


@st("the Stint stand-in does not answer a start within 3 seconds")
def silent_start(context):
    armed(context, "Slot task", "10:00", "11:00")
    start_at(context, "10:00")
    script_stint(context, start=[{"kind": "silent"}])


@st("the day view shows the calendar-off line")
def cal_off_line(context):
    u = a(context)
    u.view("My day")
    u.see(T["day.calendarOff"])
