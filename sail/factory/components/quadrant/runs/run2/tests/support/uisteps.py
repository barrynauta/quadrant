"""Shared helpers of the @ui step modules."""
import datetime as dt
import json
import os
import re
import time

from behave import step

import macax
import world as W
from ui import T, UI


def st(text):
    """A step for exactly this text."""
    return step(re.escape(text))


def rx(pattern):
    return step(pattern)


def a(context):
    """The scenario's app driver (not started yet unless a step started it)."""
    if not hasattr(context, "ui"):
        context.ui = UI(context)
    return context.ui


def go(context, view=None, **kw):
    """Start the app when needed, open the popover and show a view."""
    u = a(context)
    if u.app is None:
        snap(context)
        u.start(view=view, **kw)
    else:
        u.popover()
        if view:
            u.view(view)
    return u


def snap(context):
    context.w.ready() if not context.w.no_backend else None
    context.w.before = context.w.snapshot()


def boards(context, *names):
    w = context.w
    for n in names:
        if n not in w.boards:
            w.add_board(n)


def add(context, title, board="A", key="#urgent", **kw):
    """A task whose title is the name by which the suite finds it on screen."""
    boards(context, board)
    a(context)
    children = kw.pop("children", ())
    context.w.add_task(title, board=board, title=title, key=key, children=children, **kw)
    context.title, context.board = title, board
    return title


def done_line(context, title, when, board="A", key="#urgent"):
    boards(context, board)
    context.w.add_task(title, board=board, title=title, key=key, done_file=True, state="x", done=when)


def stored(context, title=None):
    return context.w.task(title or context.title)


def stored_eventually(context, check, title=None, limit=6.0, why="stored task"):
    u = a(context)
    return u.until(lambda: check(context.w.task(title or context.title)), limit, why)


def board_text(context, board="A", done=False):
    p = context.w.bpath(board, done)
    return p.read_text() if p.exists() else ""


def fail_writes(context, **first):
    """The KB write stand-in refuses every write."""
    context.w.kbcfg["script"] = {"*": [first or {"exit": 5, "class": "writeFailed"}]}
    context.w.sync_standins()


def accept_writes(context):
    context.w.kbcfg["script"] = {}
    for f in context.w.sd.glob("count-*"):
        f.unlink()
    context.w.sync_standins()


def script_kb(context, script):
    context.w.kbcfg["script"] = script
    context.w.sync_standins()


def script_stint(context, **verbs):
    context.w.stint.setdefault("script", {}).update(verbs)
    context.w.sync_standins()


def set_date(context, area, date):
    """Set a graphical date picker to a date, at local noon."""
    from Foundation import NSDate
    stamp = context.w.at(date, "12:00").timestamp()
    ok = macax.set_attr(area, "AXValue", NSDate.dateWithTimeIntervalSince1970_(stamp))
    assert ok, "the date picker does not take a value"
    time.sleep(0.4)


def pick_row_date(context, title, date):
    """The date in place on a task row (SURFACES P3)."""
    u = a(context)
    u.press_el(date_button(context, title))
    area = u.find(None, "AXDateTimeArea", starts="Due date")
    set_date(context, area, date)


def date_button(context, title):
    """The date button that follows the row of this title (R4, label row.date.aria)."""
    u = a(context)

    def look():
        row = u.els(role="AXButton", starts=title + ", ")
        if not row:
            return None
        group = macax.attr(row[0], "AXParent")
        for c in macax.children(group):
            if any(n.startswith("Due date ") or n.startswith("No date, change") for n in macax.names(c)):
                return c
    return u.until(look, 5, "no date button for %r" % title)


def done_button(context, title):
    u = a(context)
    return u.find(None, "AXButton", starts="Mark %s as done" % title)


def move_menu(context, title, quadrant):
    u = a(context)
    u.menu(u.row(title), T["rowMenu.moveTo"], quadrant)


def day(context):
    return go(context, "My day")


def block_label(context, title, limit=5.0):
    return a(context).row_label(title, limit)


def block_times(context, title, start, end, limit=6.0):
    u = a(context)
    want = "%s to %s" % (start, end)
    u.until(lambda: want in u.row_label(title, 0.1), limit, "%r is not at %s" % (title, want))


def stored_times(context, title, start, end, date=None):
    u = a(context)

    def look():
        e = context.w.entry(title, date)  # `focus day --json`
        return (e["start"], e["end"]) == (start, end)
    u.until(look, 6, "the day entry of %r is not %s to %s" % (title, start, end))


def move_clock(context, date, hm, seconds=1.0):
    """Wait until the app's running clock passes this moment (it was started just before it)."""
    u = a(context)
    target = context.w.at(date, hm)
    left = (target - u.run.now()).total_seconds()
    assert left <= 25, "test error: the clock is %.0f s short of %s %s" % (left, date, hm)
    if left + seconds > 0:
        time.sleep(left + seconds)
    u.run.sync()


def near(context, date, hm, lead=12):
    """Start the app `lead` seconds before a moment."""
    context.w.now = context.w.at(date, hm) - dt.timedelta(seconds=lead)


def starts(context):
    return context.w.requests("start")


def wait_start(context, n=1, limit=8.0):
    u = a(context)
    u.until(lambda: len(starts(context)) >= n, limit, "no start request reached the Stint stand-in")
    time.sleep(0.5)
    reqs = starts(context)
    assert len(reqs) == n, "expected %d start request(s): %s" % (n, reqs)
    return reqs[-1]


def opt(argv, name):
    return argv[argv.index(name) + 1] if name in argv else None


def hm_of(value):
    """HH:MM of an --until or --break-until value."""
    if value is None:
        return None
    m = re.search(r"(\d\d:\d\d)", value)
    return m.group(1) if m else value


def check_start(context, until, brk, argv=None):
    argv = argv or wait_start(context)
    assert hm_of(opt(argv, "--until")) == until, argv
    assert hm_of(opt(argv, "--break-until")) == brk, argv


def status(context, **st_):
    context.w.status_write(**st_)


def running(context, ends, task="Other work", phase="focus", by="otherapp", state="running", ref=None):
    w = context.w
    end = w.at(w.today().isoformat(), ends)
    kw = dict(state=state, phase=phase, ends=w.iso(end), started=w.iso(), remaining=1200,
              **{"from": by})
    if task:
        kw["task"] = task
    if ref:
        kw["ref"] = ref
    w.status_write(**kw)


def panel_pick(context, path):
    """Choose a path in the open macOS file panel (Go to Folder)."""
    u = a(context)
    u.until(lambda: u.window("Open"), 6, "no file panel")
    u.front()
    time.sleep(0.5)
    u.key("cmd+shift+g")

    def go_to_field():
        sheet = u.els(role="AXSheet", root=u.window("Open"))
        return sheet and u.els(role="AXTextField", root=sheet[0])
    field = u.until(go_to_field, 6, "no Go to Folder sheet")[0]
    macax.set_attr(field, "AXValue", str(path))
    time.sleep(0.8)
    u.key("return")
    time.sleep(1.0)
    if u.window("Open"):
        buttons = u.els("Open", "AXButton", True, root=u.window("Open"))
        if buttons and u.enabled(buttons[0]):
            u.press_el(buttons[0])
    u.until(lambda: not u.window("Open"), 6, "the file panel does not close")


def quadrant_setting(context, key, label, order, home):
    return {"key": key, "label": label, "order": order, "onHome": home}


def set_quadrants(context, specs):
    """specs: (key, label, on home)."""
    context.w.ready()
    s = context.w.settings()
    old = s.get("quadrants")
    wanted = [{"key": k, "label": l, "order": i + 1, "onHome": h} for i, (k, l, h) in enumerate(specs)]
    if isinstance(old, list) and old and isinstance(old[0], dict):
        wanted = [{n: q.get(n, old[0][n]) for n in old[0]} for q in wanted]
    context.w.settings_put(quadrants=wanted)


DEFAULT_Q = [("#urgent", "Urgent", True), ("#important", "Important", True),
             ("#followup", "Follow-up", False), ("#low", "Low", False)]
SIX_Q = DEFAULT_Q + [("#q5", "Fifth", False), ("#q6", "Sixth", False)]
