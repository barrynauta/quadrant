import time

from behave import use_step_matcher

from uisteps import *  # noqa: F401,F403
from uisteps import T

use_step_matcher("re")


@rx(r"the app shows invented data in the (.+)")
def show_view(context, view):
    if view == "first-run screen":
        context.w.no_backend = True
        u = a(context)
        u.start(popover=False)
        u.see(T["first.welcome.title"], 6)
        return
    add(context, "Alpha task", due="2026-12-20", children=["- [ ] Sub one", "link: https://example.org/a",
                                                           "note: note one"])
    add(context, "Done task", key="#low")
    done_line(context, "Old done", "2026-12-21T09:00+01:00")
    context.w.ready()
    context.w.quick_item("Quickie", "13:00", "13:30")
    context.w.plan("Alpha task", "11:00", "11:45")
    u = go(context, "Home")
    if view == "matrix":
        u.view("Matrix")
        u.row("Alpha task")
    elif view == "day view":
        u.view("My day")
        u.see("Quickie")
    elif view == "item view":
        u.view("Matrix")
        u.open_task("Alpha task")
    elif view == "done view":
        u.more(T["menu.done"])
        u.see("Old done")
    elif view.startswith("settings window, "):
        u.settings(view.split(", ", 1)[1])
    elif view == "capture box":
        u.close_popover()
        u.capture()
    else:
        u.row("Alpha task")
    time.sleep(0.5)


@st("every control of the app has a name a screen reader can read")
def labelled(context):
    u = a(context)
    bad = u.unlabelled()
    assert not bad, "unlabelled controls: %s" % bad
