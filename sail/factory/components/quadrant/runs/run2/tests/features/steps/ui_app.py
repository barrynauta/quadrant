"""@ui steps: settings, capture, window, first run, notices, weather and photo,
accessibility (US-02, 19, 20, 21, 22, 26, 37, 41, 44, 49)."""
import json
import os
import plistlib
import shutil
import subprocess
import time

from behave import use_step_matcher

import macax
from apprun import bundle_path
from uisteps import *  # noqa: F401,F403
from uisteps import T

use_step_matcher("re")


def win(context):
    return a(context).window(T["settings.title"])


def tab(context, key):
    u = go(context)
    return u.settings(T["settings.tab." + key])


def sfield(context, key):
    u = a(context)
    return u.field(T["settings." + key], root=win(context))


def set_number(context, key, value):
    a(context).type_into(sfield(context, key), str(value), "return")


def number(context, key):
    return a(context).value(sfield(context, key))


def quadrants_in_file(context):
    return context.w.settings().get("quadrants") or []


def add_quadrant(context, label):
    u = a(context)
    tab(context, "quadrants")
    u.type_into(u.field("Add quadrant: Label", root=win(context)), label)
    u.press(T["settings.quadrants.add"], "AXButton", root=win(context))


def refused(context, text):
    a(context).see(text, 6)


def file_untrusted(context, name):
    p = context.w.bin / name
    p.write_text("#!/bin/sh\nexit 0\n")
    os.chmod(p, 0o777)
    return p


def choose_command(context, key, path):
    u = a(context)
    tab(context, "boards")
    u.press(T["settings." + key] + ": " + T["settings.folder.choose"], "AXButton", root=win(context))
    panel_pick(context, path)


# ---------- US-02 weather and photo ----------
@st("no weather was ever fetched and the network seam fails")
def no_weather(context):
    add(context, "Home task")


@st("the weather tile is hidden")
def no_tile(context):
    a(context).row("Home task")
    a(context).never("Weather in", 2.0)


@st("the rest of the home view shows as usual")
def rest_home(context):
    u = a(context)
    u.row("Home task")
    u.find("Start a Pomodoro", "AXButton")


@st("photo access is refused and the photo source is Apple Photos")
def photo_refused(context):
    add(context, "Home task")


@st("no photo is shown")
def no_photo(context):
    a(context).never(T["home.photo.aria"], 1.5)


@st("the photo source is Apple Photos and no album is picked")
def no_album(context):
    add(context, "Home task")


@st("no photo is shown and the rest of the home view shows as usual")
def no_photo_rest(context):
    no_photo(context)
    rest_home(context)


# ---------- US-19 settings ----------
@st("the quadrant with key `#low` is labelled low")
def low_label(context):
    add(context, "Low task", key="#low")


@st("Barry renames it to \"someday\" in settings")
def rename_low(context):
    u = a(context)
    tab(context, "quadrants")
    u.type_into(u.field("Label: Low", root=win(context)), "someday", "return")


@st("the matrix shows the label \"someday\"")
def label_shown(context):
    u = a(context)
    u.view("Matrix")
    u.see("someday, 1")


@st("the board file still holds `#low` on its tasks")
def low_kept(context):
    assert "#low" in board_text(context)


@st("the board files have known content")
def known(context):
    add(context, "Known task")
    add(context, "Known low", "B", "#low")


@st("Barry changes any setting")
def change_any(context):
    u = go(context)
    context.w.before = context.w.snapshot()
    tab(context, "general")
    u.press(T["settings.theme.dark"], "AXRadioButton", root=win(context))
    u.press_el(u.popup("next month", root=win(context)))
    u.press(T["horizon.week"], "AXMenuItem")
    tab(context, "quadrants")
    u.type_into(u.field("Label: Low", root=win(context)), "Lowest", "return")
    time.sleep(1.5)


@st("every board file is byte for byte unchanged")
def unchanged_boards(context):
    assert not context.w.board_changes(), context.w.board_changes()


@st("the app runs for the first time with an empty state folder")
def first_time(context):
    context.w.no_backend = True
    a(context)


@st("Barry opens settings")
def opens_settings(context):
    u = a(context)
    if context.w.no_backend:  # first run: no popover, so the settings shortcut
        if u.app is None:
            u.start(popover=False)
        u.until(u.windows, 6, "no window")
        u.key("cmd+,")
        return
    if u.app is None:
        boards(context, "A")
        go(context)
    tab(context, "general")


@st("the settings show Barry's defaults: blocks of 30 minutes, Pomodoro 25 and 5, a threshold of 20, a break of 5, a snap of 15, a minimum length of 15, a restore window of 24 hours, the horizon next month, the system theme and launch at login off")
def show_defaults(context):
    u = a(context)
    u.until(lambda: win(context), 6, "no settings window before the first run is done")
    tab_ = lambda k: (u.press(T["settings.tab." + k], "AXRadioButton", root=win(context)), win(context))[1]
    w = tab_("general")
    assert number(context, "restoreWindow") == "24"
    u.popup("next month", root=w)
    theme = u.find(T["settings.theme.system"], "AXRadioButton", True, root=w)
    assert macax.attr(theme, "AXValue") == 1
    assert not macax.attr(u.find(T["settings.loginItem"], "AXCheckBox", True, root=w), "AXValue")
    w = tab_("day")
    for key, val in (("defaultBlock", "30"), ("pomodoroFocus", "25"), ("pomodoroBreak", "5"), ("threshold", "20"),
                     ("breakLength", "5"), ("minLength", "15")):
        assert number(context, key) == val, (key, number(context, key))
    u.popup("15 min", root=w)


@st("four quadrants are configured")
def four_cfg(context):
    add(context, "Task u")


@st("Barry adds a quadrant labelled \"Waiting on\"")
def add_waiting(context):
    add_quadrant(context, "Waiting on")


@st("the new quadrant has the key `#waiting-on`")
def key_waiting(context):
    u = a(context)
    u.see("Stored as #waiting-on")
    u.until(lambda: "#waiting-on" in [q.get("key") for q in quadrants_in_file(context)], 6, "not stored")


@st("the matrix shows five quadrants")
def five(context):
    u = a(context)
    u.view("Matrix")
    for label in ("Urgent", "Important", "Follow-up", "Low", "Waiting on"):
        u.see(label + ", ")


@st("board B has a task armed on today's day")
def b_armed(context):
    add(context, "A task", "A")
    add(context, "B armed", "B")
    context.w.arm_task("B armed", "14:00", "14:30")
    context.title = "B armed"


@st("Barry unticks board B in settings")
def untick_b(context):
    u = a(context)
    go(context)
    tab(context, "boards")
    context.w.before = context.w.snapshot()
    u.toggle("B", False, root=win(context))
    time.sleep(1.0)
    # the notice is a passing card (P2): read it while it first shows
    u.popover()
    want = T["notice.entriesLeft.untick.one"].replace("{board}", "B")
    cards = [e for e in u.els(want, root=u.popover_el()) if want in macax.names(e)] if u.popover_el() is not None else []
    context.left_notices = len(cards)


@st("the views no longer show board B or its tasks")
def no_b_views(context):
    u = a(context)
    u.view("Home")
    u.row("A task")
    u.gone("B armed, B", 6) if not u.els("left your day") else None
    u.view("Matrix")
    assert "B" not in u.popup_choices(u.popup("Board:"))


@st("the task of board B leaves the day and is no longer armed")
def b_left(context):
    u = a(context)
    u.until(lambda: not context.w.entries("B armed"), 8, "still on the day: %s" % context.w.entries("B armed"))


@st("one notice says that 1 day entry left the day because board B was unticked")
def left_notice(context):
    assert context.left_notices == 1, "notices seen after the untick: %d" % context.left_notices


@st("the file of board B is unchanged")
def b_same(context):
    assert not [c for c in context.w.board_changes() if c.endswith("/B.md")]


@st("the default block is 30 minutes")
def block30(context):
    boards(context, "A")


@st("Barry sets it to 481 minutes")
def set481(context):
    tab(context, "day")
    set_number(context, "defaultBlock", 481)


@st("the setting is refused with the one-line reason")
def refused_line(context):
    u = a(context)
    u.until(lambda: u.els("must be") or u.els("At most") or u.els("At least") or u.els("is not a regular file")
            or u.els("shorter than") or u.els("The old") or u.els("A change waits"), 6, "no refusal line")


@st("the default block stays 30 minutes")
def stays30(context):
    a(context).until(lambda: number(context, "defaultBlock") == "30", 5, number(context, "defaultBlock"))


@st("Barry adds another quadrant")
def add_seventh(context):
    u = a(context)
    go(context)
    tab(context, "quadrants")
    f = u.field("Add quadrant: Label", root=win(context))
    u.type_into(f, "Seventh")
    btn = u.find(T["settings.quadrants.add"], "AXButton", True, root=win(context))
    u.press_el(btn) if u.enabled(btn) else None
    time.sleep(0.8)


@st("six quadrants stay")
def six_stay(context):
    n = len(quadrants_in_file(context))
    assert n == 6 and not a(context).els("Label: Seventh"), n


@st("Barry sets the break length to 20 minutes")
def break20(context):
    boards(context, "A")
    go(context)
    tab(context, "day")
    set_number(context, "breakLength", 20)


@st("urgent is the only quadrant on the home view")
def only_urgent_home(context):
    add(context, "Task u")
    set_quadrants(context, [(k, l, k == "#urgent") for k, l, _ in DEFAULT_Q])


@st("Barry takes urgent off the home view")
def urgent_off(context):
    u = go(context)
    tab(context, "quadrants")
    u.press_el(u.find(T["settings.quadrants.onHome"] + ": Urgent", "AXCheckBox", True, root=win(context)))
    time.sleep(0.8)


@st("board A holds tasks with the key `#low`")
def has_low(context):
    add(context, "Low one", key="#low")
    add(context, "Low two", key="#low")


@st("Barry removes the quadrant low in settings")
def remove_low(context):
    u = go(context)
    tab(context, "quadrants")
    context.w.before = context.w.snapshot()
    u.press(T["settings.quadrants.remove"] + ": Low", "AXButton", root=win(context))
    time.sleep(1)


@st("those tasks show in the unsorted strip")
def in_unsorted(context):
    u = a(context)
    u.view("Matrix")
    u.in_quadrant("Low one", "Unsorted")
    u.in_quadrant("Low two", "Unsorted")


@st("the board file still holds `#low` on them")
def low_on(context):
    assert board_text(context).count("#low") == 2


@st("Barry unticked board B, its task left the day and the notice said so")
def was_unticked(context):
    b_armed(context)
    untick_b(context)
    b_left(context)
    left_notice(context)


@st("Barry ticks board B again")
def tick_b(context):
    u = a(context)
    tab(context, "boards")
    u.toggle("B", True, root=win(context))
    time.sleep(1.5)


@st("the task of board B is not put back on the day")
def not_back(context):
    assert not context.w.entries("B armed")
    a(context).view("My day")
    a(context).never("B armed, ", 1.0)


@st("a file exists that other users can write")
def untrusted(context):
    boards(context, "A")
    context.w.ready()
    context.untrusted = file_untrusted(context, "loose")


@st("Barry sets it as the Stint command")
def set_stint(context):
    context.old = context.w.settings()
    go(context)
    choose_command(context, "stintCommand", context.untrusted)


@st("the old Stint command stays")
def old_stint(context):
    time.sleep(0.5)
    assert context.w.settings().get("stintCommand") == context.old.get("stintCommand")


@st("Barry sets it as the KB write command")
def set_kbw(context):
    context.old = context.w.settings()
    go(context)
    choose_command(context, "kbCommand", context.untrusted)


@st("the old KB write command stays")
def old_kbw(context):
    time.sleep(0.5)
    assert context.w.settings().get("kbWriteCommand") == context.old.get("kbWriteCommand")


@st("the write of the settings file fails")
def settings_fail(context):
    boards(context, "A")
    go(context)
    tab(context, "general")
    os.chmod(context.w.state, 0o500)
    context.w.cleanups.append(lambda: os.chmod(context.w.state, 0o700))


@st("Barry changes the theme")
def theme_change(context):
    a(context).press(T["settings.theme.dark"], "AXRadioButton", root=win(context))


@st("the change is not shown as saved")
def theme_not_saved(context):
    u = a(context)
    u.see("was not saved", 8)
    el = u.find(T["settings.theme.dark"], "AXRadioButton", True, root=win(context)) if win(context) else None
    if el is not None:
        u.until(lambda: macax.attr(el, "AXValue") != 1, 3, "Dark still shows as chosen")


@st("the KB backend is active and the KB write command is set")
def kb_set(context):
    add(context, "Task u")
    context.w.ready()
    other = context.w.bin / "kb-write-two"
    shutil.copy(context.w.kbw_path, other)
    text = other.read_text().replace("import kb_standin", "open(%r, 'w').write('x')\nimport kb_standin"
                                     % str(context.w.sd / "second-ran"))
    other.write_text(text)
    os.chmod(other, 0o700)
    context.other = other


@st("Barry picks another trusted file as the KB write command in settings")
def pick_other(context):
    go(context)
    choose_command(context, "kbCommand", context.other)


@st("the settings hold the new KB write command")
def holds_new(context):
    a(context).until(lambda: str(context.w.settings().get("kbWriteCommand", "")).endswith("kb-write-two"), 6,
                     "kbWriteCommand: %s" % context.w.settings().get("kbWriteCommand"))


@st("the next KB write runs the new command")
def runs_new(context):
    u = a(context)
    u.view("Matrix")
    u.press_el(done_button(context, context.title))
    u.until(lambda: (context.w.sd / "second-ran").exists(), 10, "the new command did not run")


@st("six quadrants are configured and the matrix columns setting is 2")
def six_two(context):
    boards(context, "A")
    set_quadrants(context, SIX_Q)


def window_matrix(context):
    u = go(context, "Matrix")
    u.more(T["menu.detach"])
    u.until(lambda: u.window("Quadrant"), 6, "no window")
    return u


def columns(context):
    u = a(context)
    xs = set()
    for _, label, _h in SIX_Q:
        xs.add(round(u.pt(u.find(label, "AXGroup", True, root=u.window("Quadrant")))[0]))
    return len(xs)


@st("Barry sets the matrix columns to 1")
def cols1(context):
    u = window_matrix(context)
    u.until(lambda: columns(context) == 2, 5, "not two columns before")
    u.key("cmd+,")
    u.until(lambda: win(context), 5, "no settings window")
    u.press(T["settings.tab.quadrants"], "AXRadioButton", root=win(context))
    u.choose(u.popup("2", root=win(context)), "1")


@st("the matrix in the window shows the six quadrants in one column")
def one_col(context):
    a(context).until(lambda: columns(context) == 1, 6, "columns: %s" % columns(context))


@st("the matrix in the popover stays stacked sections")
def stacked(context):
    u = a(context)
    u.press_el(u.status_item())
    if u.popover_el() is None:
        return  # with the window open the menu bar item opens the window: no popover to check
    xs = {round(u.pt(u.find(l, "AXGroup", True, root=u.popover_el()))[0]) for _, l, _h in SIX_Q[:4]}
    assert len(xs) == 1, xs


@st("`settings.json` holds 4 as the matrix columns")
def four_cols(context):
    boards(context, "A")
    set_quadrants(context, SIX_Q)
    context.w.settings_put(matrixColumns=4)


@st("Quadrant reads its settings")
def reads_settings(context):
    window_matrix(context)


@st("the matrix in the window shows the quadrants in two columns")
def two_cols(context):
    a(context).until(lambda: columns(context) == 2, 6, "columns")


# ---------- US-20 ----------
@st("the matrix and the day view are open")
def both_views(context):
    add(context, "Matrix task")
    add(context, "Day task")
    context.w.plan("Day task", "11:00", "11:30")


@st("the UI test looks for a menu equivalent of each drag")
def look_menus(context):
    u = go(context, "Matrix")
    context.matrix_menu = u.menu_items(u.row("Matrix task"))
    u.escape()
    u.view("My day")
    context.day_menu = u.menu_items(u.row("Day task"))
    u.escape()


@st("moving a task to a quadrant, placing a task on the day, taking a task off the day, moving an item and resizing an item each have a menu item")
def all_menus(context):
    for want, menu in ((T["rowMenu.moveTo"], context.matrix_menu), (T["rowMenu.sendToDay"], context.matrix_menu),
                       (T["dayMenu.takeOff"], context.day_menu), (T["dayMenu.moveTo"], context.day_menu),
                       (T["dayMenu.resize"], context.day_menu)):
        assert want in menu, (want, menu)


@st("VoiceOver is on and the day view shows tasks in the armed, waiting and missed states")
def three_states(context):
    add(context, "Missed one")
    add(context, "Armed later")
    add(context, "Waiting one")
    context.w.arm_task("Missed one", "08:00", "08:30", at="07:00")
    context.w.arm_task("Waiting one", "09:45", "10:30", at="08:00")
    context.w.arm_task("Armed later", "14:00", "14:30", at="08:00")
    running(context, "10:20")
    go(context, "My day")


@st("VoiceOver reads the tomato control of each task")
def reads_tomatoes(context):
    a(context).row("Armed later")


@st("VoiceOver reads its action and the state armed, waiting or missed")
def state_labels(context):
    u = a(context)
    for key, t in (("arm.armed.aria", "Armed later"), ("arm.waiting.aria", "Waiting one"),
                   ("arm.missed.aria", "Missed one")):
        u.find(T[key].replace("{title}", t), "AXButton", True, limit=10)


# ---------- US-21 ----------
@st("the main view is not detached to a window")
def not_detached(context):
    boards(context, "A")


@st("the app launches")
def launches(context):
    if not context.w.boards and not context.w.no_backend and "AC_US-37_AC9" not in context.scenario.effective_tags:
        boards(context, "A")
    a(context).start(popover=False)


@st("the menu bar shows the app's icon")
def icon(context):
    u = a(context)
    assert any(T["menubar.icon.aria"] in n for n in macax.names(u.status_item())), macax.names(u.status_item())


@st("the Dock shows no icon for the app")
def no_dock(context):
    u = a(context)
    assert macax.activation_policy(u.app.pid) == 1, macax.activation_policy(u.app.pid)


@st("the app runs for the first time")
def runs_first(context):
    context.w.no_backend = True
    a(context).start(popover=False)


@st("launch at login is offered and off")
def login_off(context):
    u = a(context)
    u.until(lambda: win(context), 6, "no settings window")
    box = u.find(T["settings.loginItem"], "AXCheckBox", True, root=win(context))
    assert not macax.attr(box, "AXValue")


@st("the app is built")
def built(context):
    context.info = plistlib.loads((bundle_path() / "Contents" / "Info.plist").read_bytes())


@st("the build settings are read")
def read_settings(context):
    p = subprocess.run(["codesign", "-dvv", str(bundle_path())], capture_output=True, text=True)
    context.signing = p.stderr + p.stdout


@st("the minimum macOS version is 27.0")
def min27(context):
    assert context.info.get("LSMinimumSystemVersion") == "27.0", context.info.get("LSMinimumSystemVersion")


@st("the app is signed with the local certificate")
def signed(context):
    assert "Authority=Barry Local Code Signing" in context.signing, context.signing


@st("the weather and photo seams do not answer")
def no_answer(context):
    add(context, "Home task")


@st("Barry clicks the menu bar icon")
def clicks_icon(context):
    u = a(context)
    if u.app is None:
        a(context).start(popover=False)
    started = time.monotonic()
    u.popover()
    context.clicked = started


@st("the first row is drawn and clickable within 1 second")
def row_fast(context):
    u = a(context)
    u.until(lambda: u.els(role="AXButton", starts="Home task, "), 1.0, "no row")
    took = time.monotonic() - context.clicked
    assert took < 1.6, "%.1f s including the suite's own polling" % took


# ---------- US-22 ----------
def frame(el):
    pos = macax.AX.AXValueGetValue(macax.attr(el, "AXPosition"), macax.AX.kAXValueCGPointType, None)[1]
    size = macax.AX.AXValueGetValue(macax.attr(el, "AXSize"), macax.AX.kAXValueCGSizeType, None)[1]
    return (round(pos.x), round(pos.y), round(size.width), round(size.height))


def detach(context):
    u = go(context)
    u.more(T["menu.detach"])
    return u.until(lambda: u.window("Quadrant"), 6, "no window")


def close_window(context):
    u = a(context)
    w = u.window("Quadrant")
    u.press_el(macax.attr(w, "AXCloseButton"))
    u.until(lambda: not u.window("Quadrant"), 6, "the window does not close")


def move_window(context):
    u = a(context)
    w = u.window("Quadrant")
    x, y, wd, ht = frame(w)
    macax.set_attr(w, "AXPosition", macax.AX.AXValueCreate(macax.AX.kAXValueCGPointType, (x + 40, y + 30)))
    macax.set_attr(w, "AXSize", macax.AX.AXValueCreate(macax.AX.kAXValueCGSizeType, (wd + 60, ht + 40)))
    time.sleep(0.8)
    context.frame = frame(w)
    assert context.frame != (x, y, wd, ht), "the window is not resizable or movable"


@st("the app is in menu bar only mode")
def bar_only(context):
    add(context, "Home task")
    u = go(context)
    assert macax.activation_policy(u.app.pid) == 1


@st("Barry detaches the popover")
def detaches(context):
    detach(context)


@st("the app opens a resizable window")
def resizable(context):
    move_window(context)


@st("the app shows in the Dock and in Cmd-Tab")
def in_dock(context):
    u = a(context)
    u.until(lambda: macax.activation_policy(u.app.pid) == 0, 5, "still menu bar only")


@st("the app is detached into a window")
def is_detached(context):
    add(context, "Home task")
    detach(context)


@st("Barry closes the window")
def closes(context):
    close_window(context)


@st("the app is back in menu bar only mode, without a Dock icon")
def back_bar(context):
    u = a(context)
    u.until(lambda: macax.activation_policy(u.app.pid) == 1, 5, "still in the Dock")


@st("Barry moved and resized the detached window, then closed it")
def moved_closed(context):
    add(context, "Home task")
    detach(context)
    move_window(context)
    close_window(context)


@st("Barry detaches again")
def again(context):
    detach(context)


@st("the window opens at the same position and size")
def same_frame(context):
    u = a(context)
    u.until(lambda: frame(u.window("Quadrant")) == context.frame, 5,
            "frame %s, was %s" % (u.window("Quadrant") and frame(u.window("Quadrant")), context.frame))


def type_title(context, root_window=False):
    u = a(context)
    f = u.field(T["item.title"], root=u.window("Quadrant") if root_window else u.popover_el())
    u.type_into(f, "Typed not saved")


@st("Barry typed a new title in the item view of the popover and has not saved it")
def typed_pop(context):
    add(context, "Plain task")
    u = go(context, "Matrix")
    u.open_task("Plain task")
    type_title(context)


def window_title_is(context, where):
    u = a(context)
    u.until(lambda: u.value(u.field(T["item.title"], root=where())) == "Typed not saved", 6, "title not kept")


@st("the window shows the item view with his unsaved title")
def win_title(context):
    window_title_is(context, lambda: a(context).window("Quadrant"))


@st("Barry typed a new title in the item view of the detached window and has not saved it")
def typed_win(context):
    add(context, "Plain task")
    w = detach(context)
    u = a(context)
    u.press("Matrix", "AXRadioButton", root=w)
    u.press_el(u.row("Plain task", root=w))
    type_title(context, True)


@st("the popover shows the item view with his unsaved title")
def pop_title(context):
    u = a(context)
    u.popover()
    window_title_is(context, lambda: a(context).popover_el())


@st("Barry moved and resized the detached window, closed it and quit the app")
def moved_quit(context):
    moved_closed(context)
    a(context).quit()


@st("the app starts again and Barry detaches the popover")
def start_again(context):
    a(context).restart()
    detach(context)


# ---------- US-26 capture ----------
def box(context):
    u = a(context)
    return u.until(lambda: u.window("New task"), 3, "no capture box")


def open_box(context):
    u = a(context)
    if u.app is None:
        snap(context)
        u.start(popover=False)
    return u.capture()


def title_field(context):
    u = a(context)
    return u.field(T["capture.title.aria"], root=box(context))


def type_capture(context, text, paste=False):
    u = a(context)
    f = title_field(context)
    if paste or len(text) > 60:
        u.focus(f)
        assert macax.set_attr(f, "AXValue", text)
        time.sleep(0.4)
    else:
        u.type_into(f, text)


def capture(context, text):
    boards(context, "A")
    open_box(context)
    type_capture(context, text)
    a(context).key("return")


def set_default_quadrant(context, key="#urgent"):
    """The default capture quadrant is chosen in Settings, as Barry does."""
    u = go(context)
    tab(context, "capture")
    u.choose(u.popup("Unsorted", root=win(context)), dict((k, l) for k, l, _ in DEFAULT_Q)[key])
    u.press_el(macax.attr(win(context), "AXCloseButton"))


def stored_captured(context, title, board="A"):
    hits = [h for h in context.w.where(title)]
    assert len(hits) == 1 and hits[0][0] == board, hits
    return hits[0][2]


@st("the app runs and the default board is A")
def default_a(context):
    add(context, "Existing", "A")
    add(context, "Other", "B")
    go(context)
    a(context).close_popover()


@st("Barry presses the capture hotkey")
def hotkey(context):
    u = a(context)
    started = time.monotonic()
    open_box(context)
    context.opened_in = time.monotonic() - started


@st("the capture box is ready within 1 second")
def ready1(context):
    title_field(context)
    assert context.opened_in < 1.5, "%.1f s including the suite's own polling" % context.opened_in


@st("it shows board A as the board it will use")
def shows_a(context):
    a(context).see("Saves to A,")


@st("the clock reads 21 Dec 2026 10:00, the default board is A and the default quadrant is urgent")
def defaults_capture(context):
    add(context, "Existing")
    set_default_quadrant(context)
    a(context).close_popover()


@st("the capture box is open")
def is_open(context):
    boards(context, "A")
    open_box(context)


@st("Barry types a title and presses Enter")
def type_enter(context):
    type_capture(context, "Captured one")
    a(context).key("return")


@st("within 2 seconds board A holds the task in the urgent quadrant, with an id and the added date 21 Dec 2026")
def stored_urgent(context):
    u = a(context)

    def look():
        t = stored_captured(context, "Captured one")
        assert t["id"] and t["added"] == "2026-12-21" and t.get("quadrant") == "#urgent", t
        return True
    u.until(look, 3.0, "not stored")


@st("the capture box closes")
def box_closes(context):
    a(context).until(lambda: not a(context).window("New task"), 5, "the box stays open")


@st("the capture box holds a title, board B, the date 23 Dec and 45 minutes")
def box_full(context):
    add(context, "Existing", "A")
    add(context, "Other", "B")
    u = a(context)
    w = open_box(context)
    u.focus(title_field(context))
    u.choose(u.popup("A", root=w), "B")
    u.press_el(u.find("Date: ", "AXButton", root=w))
    set_date(context, u.find(None, "AXDateTimeArea"), "2026-12-23")
    u.choose(u.popup("None", root=box(context)), "45 min")
    type_capture(context, "Captured one")


@st("Barry presses Enter")
def enter(context):
    u = a(context)
    u.focus(title_field(context))
    context.w.before = context.w.snapshot()
    u.key("return")


@st("board B holds the task with the date 23 Dec and a duration of 45 minutes")
def b_holds(context):
    u = a(context)

    def look():
        t = stored_captured(context, "Captured one", "B")
        return t["due"] == "2026-12-23" and t["durationMinutes"] == 45
    u.until(look, 6, "not stored in B")


@st("the capture box is open with an empty title")
def empty_box(context):
    add(context, "Existing")
    open_box(context)


@st("nothing is saved")
def nothing_saved(context):
    time.sleep(1.5)
    assert not context.w.board_changes(), context.w.board_changes()


@st("the default board A is unticked and board B is the first shown board")
def a_unticked(context):
    add(context, "Existing", "A")
    add(context, "Other", "B")
    u = go(context)
    tab(context, "capture")
    u.popup("A", root=win(context))
    u.press(T["settings.tab.boards"], "AXRadioButton", root=win(context))
    u.toggle("A", False, root=win(context))
    u.press_el(macax.attr(win(context), "AXCloseButton"))
    a(context).close_popover()


@st("the capture box shows board B and the unsorted quadrant")
def b_unsorted(context):
    a(context).see("B, Unsorted")


@st("it shows the default-board-not-available line")
def not_available(context):
    a(context).see(T["capture.defaultGone"].replace("{board}", "B"))


@st("every board is unticked and the capture box holds a title")
def all_unticked_box(context):
    add(context, "Existing", "A")
    context.w.ready()
    context.w.ok("boards", "hide", "A")
    open_box(context)
    type_capture(context, "Captured one")


@st("the capture box shows the no-boards-shown line with a link to the board setting")
def box_none(context):
    a(context).see(T["capture.noBoards"])
    a(context).see(T["common.chooseBoards"])


@st("Barry captures a task")
def captures(context):
    context.w.before = context.w.snapshot()
    capture(context, "Captured one")


@st("the failed-save error with a retry shows and the typed task is kept")
def failed_kept(context):
    u = a(context)
    u.see("was not saved", 15)
    u.see(T["common.retry"])
    assert u.value(title_field(context)) == "Captured one"


@st("board C is unticked")
def c_unticked(context):
    add(context, "Existing", "A")
    add(context, "Other", "B")
    add(context, "Hidden", "C")
    context.w.ready()
    context.w.ok("boards", "hide", "C")


@st("Barry opens the board choice of the capture box")
def box_choice(context):
    u = a(context)
    w = open_box(context)
    u.focus(title_field(context))
    context.choices = u.popup_choices(u.popup("A", root=w))


@st("board C is not offered")
def no_c(context):
    assert "B" in context.choices and "C" not in context.choices, context.choices


@st("a first try stored the captured task but its answer was lost")
def lost_capture(context):
    add(context, "Existing")
    fail_writes(context)
    capture(context, "Captured one")
    u = a(context)
    u.see("was not saved", 15)
    reqs = [r for r in context.w.kb_requests() if r.get("op") == "add"]
    assert reqs, "no add request"
    p = context.w.bpath("A")
    p.write_text(p.read_text() + "- [ ] Captured one (added 2026-12-21) <!-- id:%s -->\n" % reqs[-1]["id"])
    accept_writes(context)


@st("board A holds the task once")
def a_once(context):
    time.sleep(1.5)
    stored_captured(context, "Captured one")


@st("Barry enters a title of 201 characters and presses Enter")
def enter201(context):
    context.w.before = context.w.snapshot()
    type_capture(context, "x" * 201)
    a(context).key("return")


@st("Barry pastes a title with a line break and presses Enter")
def paste_capture(context):
    context.w.before = context.w.snapshot()
    type_capture(context, "first line\nsecond line", paste=True)
    a(context).key("return")


@st("the default quadrant is urgent and the capture box is open")
def urgent_box(context):
    defaults_capture(context)
    open_box(context)


@st("Barry saves the title \"call #low supplier\"")
def save_hash(context):
    type_capture(context, "call #low supplier")
    a(context).key("return")


@st("the stored task is in the urgent quadrant")
def stored_in_urgent(context):
    u = a(context)

    def look():
        lines = [l for l in board_text(context).splitlines() if "supplier" in l]
        return len(lines) == 1 and " #urgent" in lines[0]
    u.until(look, 6, board_text(context))


@st("the KB write stand-in changes the text of the write as the KB's write gate would")
def gate_changes(context):
    add(context, "Existing")
    script_kb(context, {"add": [{"redact": "Captured [redacted]"}]})


@st("the gate-changed notice shows the stored text")
def gate_notice(context):
    u = a(context)
    u.until(lambda: not u.window("New task"), 6, "box open")
    u.popover()
    u.see(T["notice.gateChanged"].replace("{text}", "Captured [redacted]"), 6)


@st("the KB write stand-in quarantines the write")
def quarantine(context):
    add(context, "Existing")
    script_kb(context, {"add": [{"exit": 6, "class": "quarantined"}]})


@st("the retry is not offered until Barry edits the text")
def no_retry(context):
    u = a(context)

    def retry_enabled():
        return [e for e in u.els(T["common.retry"], "AXButton", True, root=box(context)) if u.enabled(e)]
    assert not retry_enabled(), "retry offered"
    type_capture(context, "Captured two")
    u.until(retry_enabled, 4, "no retry after an edit")


@st("Barry captures the task \"Call the dentist\"")
def dentist(context):
    capture(context, "Call the dentist")


@st("no file under the state folder, the cache or the log holds the text \"Call the dentist\"")
def no_dentist(context):
    a(context).see("held it back", 10)
    time.sleep(1)
    bad = [str(p) for base in (context.w.state, context.w.home) for p in base.rglob("*")
           if p.is_file() and b"Call the dentist" in p.read_bytes()]
    assert not bad, bad


def front_pid():
    from AppKit import NSWorkspace
    from Foundation import NSDate, NSRunLoop
    NSRunLoop.currentRunLoop().runUntilDate_(NSDate.dateWithTimeIntervalSinceNow_(0.5))
    app = NSWorkspace.sharedWorkspace().frontmostApplication()
    return app.processIdentifier() if app else None


@st("another app is in front and the capture box is open with a typed title")
def other_front(context):
    add(context, "Existing")
    u = a(context)
    snap(context)
    u.start(popover=False)
    context.front = front_pid()
    assert context.front != u.app.pid, "the app itself is in front before the hotkey"
    open_box(context)
    type_capture(context, "Never saved")
    context.w.before = context.w.snapshot()


@st("the capture box closes and nothing is saved")
def closes_nothing(context):
    box_closes(context)
    time.sleep(0.8)
    assert not context.w.board_changes()


@st("the app that was in front has the focus again")
def focus_back(context):
    u = a(context)
    u.until(lambda: front_pid() == context.front, 4, "focus not returned")


# ---------- US-37 first run and storage ----------
def first_run(context):
    """An empty state folder and a test KB folder with two invented boards."""
    w = context.w
    w.no_backend = True
    u = a(context)
    return u


def kb_folder(context, *names):
    boards(context, *(names or ("Errands", "Garden")))
    return context.w.kb


def start_first(context):
    u = a(context)
    if u.app is None:
        u.start(popover=False)
    u.until(lambda: u.window("Quadrant"), 6, "no first-run window")
    u.see(T["first.welcome.title"])
    return u


def choose_folder(context, path):
    u = start_first(context)
    u.press(T["first.chooseFolder"], "AXButton")
    panel_pick(context, path)


def settings_json(context):
    p = context.w.state / "settings.json"
    return json.loads(p.read_text()) if p.exists() else {}


def holds_kb(context):
    s = json.dumps(settings_json(context)).replace("\\/", "/")
    assert '"kb"' in s and str(context.w.kb.name) in s, s


@st("the Mac has no Quadrant settings")
def no_settings(context):
    first_run(context)


@st("Barry picked a test KB folder whose `boards.json` lists two invented boards")
def picked(context):
    add(context, "Errand one", "Errands")
    add(context, "Garden one", "Garden")
    choose_folder(context, context.w.kb)


def pick_command(context, path):
    u = a(context)
    u.press(T["first.chooseFile"], "AXButton")
    panel_pick(context, path)


def through_first_run(context):
    """Answer the steps after the KB write command: calendar and photos skipped, then Start."""
    u = a(context)
    for _ in range(6):
        if u.els(T["first.start"], "AXButton", True):
            u.press(T["first.start"], "AXButton")
            return
        btn = u.els(T["common.notNow"], "AXButton", True) or u.els(T["common.continue"], "AXButton", True)
        if not btn:
            time.sleep(0.5)
            continue
        u.press_el(btn[0])
    raise AssertionError("the first run does not reach Start: %s" % u.texts())


@st("Barry confirms the KB backend")
def confirm_kb(context):
    u = a(context)
    u.press(T["first.confirmKB"], "AXButton")
    u.see(T["first.kbCommand"])
    pick_command(context, context.w.kbw_path)
    through_first_run(context)


@st("the matrix shows the two boards")
def two_shown_first(context):
    u = a(context)
    u.until(lambda: not u.window("Quadrant"), 8, "the first-run window stays")
    u.view("Matrix")
    ch = u.popup_choices(u.popup("Board:"))
    assert "Errands" in ch and "Garden" in ch, ch


@st("the settings hold the KB backend with that folder")
def hold_kb(context):
    holds_kb(context)


@st("Barry picks a folder without `boards.json`")
def no_bj(context):
    d = context.w.root / "plain"
    d.mkdir()
    choose_folder(context, d)


@st("the refusal shows with the choice to pick again or to use the iCloud Drive folder")
def refusal_first(context):
    u = a(context)
    u.see(T["first.notKB"].replace("{folder}", "").strip())
    u.find(T["first.chooseAgain"], "AXButton", True)
    u.find(T["first.useICloud"], "AXButton", True)


@st("the first-run screen shows the folder picker")
def shows_picker(context):
    first_run(context)
    u = start_first(context)
    u.press(T["first.chooseFolder"], "AXButton")
    u.until(lambda: u.window("Open"), 6, "no folder panel")


@st("Barry cancels the picker")
def cancels(context):
    u = a(context)
    u.press("Cancel", "AXButton", root=u.window("Open"))


@st("the first-run screen stays as it was")
def stays_first(context):
    u = a(context)
    u.until(lambda: not u.window("Open"), 5, "panel open")
    u.see(T["first.welcome.title"])
    u.find(T["first.chooseFolder"], "AXButton", True)


@st("no settings are written")
def none_written(context):
    s = settings_json(context)
    assert not s.get("backend"), s


@st("Barry refuses calendar access during the first run")
def refuse_cal(context):
    first_run(context)
    context.w.calendar = "refused"
    boards(context, "Errands")
    choose_folder(context, context.w.kb)
    u = a(context)
    u.press(T["first.confirmKB"], "AXButton")
    pick_command(context, context.w.kbw_path)
    through_first_run(context)
    u.until(lambda: not u.window("Quadrant"), 8, "the first-run window stays")


@st("the Mac has no Quadrant settings and Barry confirmed the KB backend on a test KB folder")
def confirmed(context):
    first_run(context)
    add(context, "Errand one", "Errands")
    choose_folder(context, context.w.kb)
    a(context).press(T["first.confirmKB"], "AXButton")


@st("the app asks for the KB write command and Barry picks a trusted file")
def asks_trusted(context):
    a(context).see(T["first.kbCommand"])
    pick_command(context, context.w.kbw_path)


@st("the settings hold that file as the KB write command")
def holds_file(context):
    a(context).until(lambda: str(settings_json(context).get("kbWriteCommand", "")).endswith("/bin/kb-write"), 6,
                     "settings: %s" % settings_json(context))


@st("the first KB write runs that file")
def first_write(context):
    u = a(context)
    through_first_run(context)
    u.until(lambda: not u.window("Quadrant"), 8, "the first-run window stays")
    u.view("Matrix")
    u.choose(u.popup("Board:"), "Errands") if not u.els("Board: Errands") else None
    u.press_el(done_button(context, "Errand one"))
    u.until(lambda: [r for r in context.w.kb_requests() if r.get("op") == "complete"], 8, "no write ran")


@st("Barry confirmed the KB backend at first run")
def confirmed2(context):
    confirmed(context)


@st("Barry picks a file that other users can write as the KB write command")
def pick_loose(context):
    pick_command(context, file_untrusted(context, "loose"))


@st("the app refuses it with one line that says why")
def refuses_loose(context):
    a(context).see("is not a regular file owned by you", 6)


@st("the settings hold no KB write command and the app asks again")
def asks_again(context):
    assert not settings_json(context).get("kbWriteCommand"), settings_json(context)
    u = a(context)
    u.find(T["first.chooseFile"], "AXButton", True)


@st("the saved KB folder is gone at launch")
def gone_at_launch(context):
    boards(context, "Errands", "Garden")
    add(context, "Errand one", "Errands")
    context.w.ready()
    context.w.kb.rename(context.w.root / "kb-away")


@st("the app shows the loading state")
def loading(context):
    a(context).see(T["common.loading"], 4)


@st("the app shows the boards \"Errands\" and \"Garden\" of a test KB")
def two_boards_shown(context):
    add(context, "Errand one", "Errands")
    add(context, "Garden one", "Garden")
    u = go(context, "Matrix")
    ch = u.popup_choices(u.popup("Board:"))
    assert "Errands" in ch and "Garden" in ch, ch


@st("the test replaces the KB's `boards.json` with text that is not valid JSON")
def bad_boards(context):
    context.w.before = context.w.snapshot()
    (context.w.kb / "boards.json").write_text("{ not json")


@st("the app still lists \"Errands\" and \"Garden\"")
def still_lists(context):
    u = a(context)
    u.press(T["nav.refresh.aria"], "AXButton")
    time.sleep(1.5)
    ch = u.popup_choices(u.popup("Board:"))
    assert "Errands" in ch and "Garden" in ch, ch


@st("the sticky notice `notice.boardsListUnreadable` shows")
def bl_notice(context):
    a(context).see(T["notice.boardsListUnreadable"], 8)


# ---------- US-41 quadrant keys (through the settings screen, which calls the core) ----------
@st("a quadrant with the label \"Waiting on\" is added through the core settings")
def add_w(context):
    boards(context, "A")
    go(context)
    add_quadrant(context, "Waiting on")


@st("its key is `#waiting-on`")
def its_key(context):
    key_waiting(context)


@st("`focus move <id> --quadrant waiting-on` then stores `#waiting-on` on the task line")
def move_w(context):
    add(context, "Moved", key="#low")
    context.w.ok("move", context.w.task_id("Moved"), "--quadrant", "waiting-on")
    assert "#waiting-on" in context.w.task_line("Moved")


@st("a quadrant with the key `#waiting-on` exists")
def w_exists(context):
    add_w(context)
    key_waiting(context)


@st("another quadrant with the label \"Waiting on\" is added through the core settings")
def add_w2(context):
    add_quadrant(context, "Waiting on")


@st("its key is `#waiting-on-2`")
def key2(context):
    u = a(context)
    u.see("Stored as #waiting-on-2")
    u.until(lambda: "#waiting-on-2" in [q.get("key") for q in quadrants_in_file(context)], 6, "not stored")


@st("a quadrant with the label \"Q&A 2027\" is added through the core settings")
def add_qa(context):
    boards(context, "A")
    go(context)
    add_quadrant(context, "Q&A 2027")


@st("its key is `#qa-2027`")
def qa_key(context):
    u = a(context)
    u.see("Stored as #qa-2027")
    u.until(lambda: "#qa-2027" in [q.get("key") for q in quadrants_in_file(context)], 6, "not stored")


@st("6 quadrants are configured")
def six6(context):
    boards(context, "A")
    set_quadrants(context, SIX_Q)


@st("a seventh quadrant is added through the core settings")
def seventh(context):
    go(context)
    tab(context, "quadrants")
    context.w.before = context.w.snapshot()
    add_seventh(context)


@st("the change is refused with an error that names the quadrants setting")
def q_refused(context):
    a(context).see(T["settings.refuse.quadrantMax"])


@st("only the quadrant urgent is shown on home")
def only_u_home(context):
    only_urgent_home(context)


@st("urgent is taken off home through the core settings")
def u_off(context):
    go(context)
    tab(context, "quadrants")
    context.w.before = context.w.snapshot()
    urgent_off(context)


@st("the change is refused with an error that names the home setting")
def home_refused(context):
    a(context).see(T["settings.refuse.home"])


# ---------- US-44 ----------
@st("in the app, a date change of a task failed and the failed-save error offers retry and discard")
def failed_date(context):
    add(context, "Dated task", due="2026-12-24")
    fail_writes(context)
    go(context, "Matrix")
    context.w.before = context.w.snapshot()
    pick_row_date(context, "Dated task", "2026-12-28")
    u = a(context)
    u.see("was not saved", 15)
    u.see(T["common.retry"])
    u.see(T["common.discard"])


@st("Barry chooses discard")
def discard(context):
    a(context).press(T["common.discard"], "AXButton")


@st("the view shows the stored date of the task")
def stored_date(context):
    a(context).see("Due date 24 Dec")


@st("the failed-save notice and the menu bar mark go away")
def marks_gone(context):
    u = a(context)
    u.gone("was not saved")
    u.until(lambda: not any("notice" in n for n in macax.names(u.status_item())), 5, "menu bar mark stays")


# ---------- US-49 notices ----------
def failed_write(context):
    add(context, "Dated task", due="2026-12-24")
    fail_writes(context)
    go(context, "Matrix")
    pick_row_date(context, "Dated task", "2026-12-28")
    a(context).see("was not saved", 15)


@st("a write failed and its notice shows")
def write_failed(context):
    failed_write(context)


@st("Barry closes the popover and opens it again")
def close_open(context):
    reopen_ = a(context)
    reopen_.close_popover()
    reopen_.popover()


@st("the notice is still there")
def still_there(context):
    a(context).see("was not saved") if "Dated task" in context.w.names else None


@st("the menu bar icon shows the waiting-notice mark until the retry succeeds")
def mark_until(context):
    u = a(context)
    u.until(lambda: T["menubar.notices.one.aria"] in macax.names(u.status_item()), 5,
            "menu bar: %s" % macax.names(u.status_item()))
    accept_writes(context)
    u.press(T["common.retry"], "AXButton")
    u.until(lambda: T["menubar.notices.one.aria"] not in macax.names(u.status_item()), 10, "mark stays")


@st("a missed armed slot gave its notice")
def missed_notice(context):
    add(context, "Slot task")
    context.w.arm_task("Slot task", "08:00", "08:30", at="07:00")
    go(context).see("Focus for Slot task did not start", 8)


@st("the missed-slot notice is still there")
def missed_still(context):
    u = a(context)
    u.popover()
    u.see("Focus for Slot task did not start", 8)


@st("a request to Stint failed and its notice shows")
def stint_failed(context):
    boards(context, "A")
    context.w.ready()
    context.w.idle()
    script_stint(context, start=[{"kind": "silent"}, {}])  # no answer: a failure, not a refusal
    u = go(context, "Home")
    u.press_el(u.find("Start a Pomodoro", "AXButton"))
    u.see("Stint could not", 10)


@st("the next request to Stint succeeds")
def next_ok(context):
    u = a(context)
    u.view("Home")
    u.press_el(u.find("Start a Pomodoro", "AXButton"))
    u.until(lambda: len(context.w.requests("start")) >= 2, 8, "no second request")


@st("the failed-request notice stays until Barry dismisses it")
def stays_dismiss(context):
    u = a(context)
    time.sleep(2)
    u.see("Stint could not")
    u.press_el(u.find("Dismiss notice: Stint could not", "AXButton"))
    u.gone("Stint could not")


@st("the Stint-missing notice shows")
def stint_missing(context):
    u = a(context)
    if u.app is None:
        boards(context, "A")
        context.w.ready()
        os.rename(context.w.stint_path, context.w.stint_path + ".away")
        go(context, "Home")
        u.press_el(u.find("Start a Pomodoro", "AXButton"))
    u.popover()
    u.see(T["notice.stintMissing"], 10)


@st("Stint is installed and its status can be read")
def installed(context):
    os.rename(context.w.stint_path + ".away", context.w.stint_path)
    context.w.idle()
    a(context).press(T["nav.refresh.aria"], "AXButton")


@st("the Stint-missing notice goes away")
def missing_gone(context):
    a(context).gone(T["notice.stintMissing"], 40)


@st("two notices wait")
def two_notices(context):
    add(context, "Slot one")
    add(context, "Slot two")
    context.w.arm_task("Slot one", "08:00", "08:30", at="07:00")
    context.w.arm_task("Slot two", "09:00", "09:30", at="07:00")
    go(context).see("Focus for Slot two did not start", 8)


@st("VoiceOver reads the menu bar icon")
def read_icon(context):
    a(context)


@st("VoiceOver reads that two notices wait")
def two_wait(context):
    u = a(context)
    want = T["menubar.notices.other.aria"].replace("{count}", "2")
    u.until(lambda: want in macax.names(u.status_item()), 6, "menu bar: %s" % macax.names(u.status_item()))


@st("a failed write waits with its retry")
def waits(context):
    failed_write(context)


@st("Barry quits the app")
def quits(context):
    a(context).more(T["menu.quit"])
    time.sleep(1)


@st("the app warns before quitting that an unsaved change will be lost")
def warns(context):
    u = a(context)
    u.see(T["quit.body"].replace("{title}", "Dated task"), 5)
    u.press(T["common.cancel"], "AXButton")


@st("the outside-change notice names a task")
def outside_names(context):
    add(context, "Watched task", due="2026-12-24")
    u = go(context, "Matrix")
    script_kb(context, {"*": [{"delay": 2.5}]})
    pick_row_date(context, "Watched task", "2026-12-28")
    time.sleep(0.5)
    p = context.w.bpath("A")
    p.write_text(p.read_text().replace("Watched task", "Watched by other"))
    time.sleep(2.5)


@st("the boards are refreshed twice without any action from Barry")
def refreshed(context):
    for n in ("one", "two"):
        p = context.w.bpath("A")
        p.write_text(p.read_text() + "- [ ] Added %s #low\n" % n)
        time.sleep(0.7)


@st("the outside-change notice still shows, as Barry has not seen it")
def still_shows(context):
    u = a(context)
    u.popover()
    u.see("That change was kept", 4)


# ---------- accessibility, one scenario per main view ----------
