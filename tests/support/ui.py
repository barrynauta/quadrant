"""Drives Quadrant.app for the @ui scenarios. Controls are found only by the texts
and accessibility labels of the screen spec (SURFACES.md, texts.json)."""
import datetime as dt
import json
import os
import time

import macax
import seams
import world as W
from apprun import AppRun

T = json.load(open(W.SUPPORT / "ui_texts.json"))  # copy of the approved macOS texts.json


class UI:
    def __init__(self, context):
        self.c = context
        self.run = None
        self.app = None

    @property
    def w(self):
        return self.c.w

    # ---------- process ----------
    def start(self, at=None, lead=0, popover=True, view=None):
        """Launch once. The app's clock runs from the scenario's clock (minus lead)."""
        if self.app is None:
            macax.require_trust()
            if not self.w.no_backend:
                self.w.ready()
            start = (at or self.w.now) - dt.timedelta(seconds=lead)
            seams.defaults(self.w)
            self.run = AppRun(self.w, start)
            self.c.app = self.run  # after_scenario quits it, also on failure
            self.app = macax.App(self.run.proc.pid, self.run.proc)
            self.until(lambda: self.status_item(), 10, "no menu bar item")
            self.run.wait_ready()
        if popover:
            self.popover()
        if view:
            self.view(view)
        return self

    def restart(self, **kw):
        self.quit()
        self.app = None
        self.w.app_clock = None
        return self.start(**kw)

    def quit(self):
        if self.run:
            self.w.now = self.run.now().replace(microsecond=0)
            self.run.stop()

    # ---------- waiting ----------
    def until(self, check, limit=5.0, why="condition"):
        """Poll until check() is truthy and raises nothing."""
        end = time.monotonic() + limit
        while True:
            if self.run:
                self.run.alive()
                self.run.sync()
            try:
                got = check()
                if got:
                    return got
                err = AssertionError(why)
            except (AssertionError, ValueError, KeyError, macax.AXError, FileNotFoundError, IndexError) as e:
                err = e
            if time.monotonic() >= end:
                shown = " | ".join(dict.fromkeys(self.texts()))[:int(os.environ.get("UI_DUMP", 900))] if self.app else ""
                raise AssertionError("%s: %s\nshown: %s" % (why, err, shown))
            time.sleep(0.2)

    def hold(self, check, seconds=1.5):
        """check() stays true for a while (for "nothing happens")."""
        end = time.monotonic() + seconds
        while True:
            assert check() is not False
            if time.monotonic() >= end:
                return
            time.sleep(0.25)

    # ---------- reading ----------
    def status_item(self):
        bar = macax.attr(self.app.el, "AXExtrasMenuBar")
        items = [c for c in macax.children(bar) if macax.role(c) == "AXMenuBarItem"] if bar is not None else []
        return items[0] if items else None

    def popover_el(self):
        # a child of the extras menu bar, or of the status item itself while it shows a timer
        bar = macax.attr(self.app.el, "AXExtrasMenuBar")
        for c in macax.children(bar) if bar is not None else []:
            for el in [c, *macax.children(c)]:
                if macax.role(el) == "AXPopover":
                    return el
        return None

    def windows(self):
        return list(macax.attr(self.app.el, "AXWindows") or [])

    def window(self, title):
        for win in self.windows():
            if title in macax.names(win):
                return win
        return None

    def roots(self):
        out = self.windows()
        p = self.popover_el()
        if p is not None:
            out.append(p)
        return out

    def els(self, name=None, role=None, exact=False, root=None, starts=None):
        hits = []
        for r in ([root] if root is not None else self.roots()):
            for el in macax.walk(r):
                if role and macax.role(el) != role:
                    continue
                ns = macax.names(el)
                if name is not None:
                    low = name.lower()
                    if not (name in ns if exact else any(low in n.lower() for n in ns)):
                        continue
                if starts is not None and not any(n.startswith(starts) for n in ns):
                    continue
                hits.append(el)
        return hits

    def texts(self, root=None):
        return [n for el in self.els(root=root) for n in macax.names(el)]

    def has(self, text, root=None, exact=False):
        return bool(self.els(text, root=root, exact=exact))

    def see(self, text, limit=5.0, exact=False, role=None):
        return self.until(lambda: self.els(text, role=role, exact=exact), limit, "not shown: %r" % text)[0]

    def see_re(self, pattern, limit=5.0):
        import re
        rx = re.compile(pattern)
        return self.until(lambda: [t for t in self.texts() if rx.search(t)], limit, "no text matches %r" % pattern)[0]

    def gone(self, text, limit=5.0, exact=False):
        self.until(lambda: not self.els(text, exact=exact), limit, "still shown: %r" % text)

    def never(self, text, seconds=1.5):
        self.hold(lambda: not self.els(text), seconds)
        assert not self.els(text), "shown: %r" % text

    def unlabelled(self):
        """Controls a screen reader cannot name, in the app's windows, popover and menu bar item.
        Parts the system builds inside a scroll bar, a stepper or a time field are left out."""
        ctrl = {"AXButton", "AXCheckBox", "AXRadioButton", "AXPopUpButton", "AXMenuButton", "AXTextField",
                "AXTextArea", "AXSlider", "AXComboBox", "AXLink", "AXDisclosureTriangle"}
        chrome = {"AXCloseButton", "AXMinimizeButton", "AXZoomButton", "AXFullScreenButton"}
        out = []
        for r in self.roots():
            skip = []
            for attr_ in ("AXCloseButton", "AXMinimizeButton", "AXZoomButton", "AXToolbarButton"):
                if macax.attr(r, attr_) is not None:
                    skip.append(macax.attr(r, attr_))
            for el in macax.walk(r):
                if macax.role(el) in ("AXScrollBar", "AXIncrementor", "AXDateTimeArea"):
                    skip.extend(macax.walk(el))
                if el in skip or macax.role(el) not in ctrl or macax.attr(el, "AXSubrole") in chrome:
                    continue
                if not macax.names(el):
                    out.append("%s %s in %s" % (macax.role(el), macax.attr(el, "AXSubrole"), macax.names(r)))
        return out

    # ---------- controls ----------
    def find(self, name, role=None, exact=False, limit=5.0, root=None, starts=None):
        return self.until(lambda: self.els(name, role, exact, root, starts), limit,
                          "no %s named %r" % (role or "element", name or starts))[0]

    def front(self):
        """Menus and typing need the app in front; it goes back when the scenario quits the app."""
        macax.set_attr(self.app.el, "AXFrontmost", True)
        time.sleep(0.2)

    def press_el(self, el):
        if macax.role(el) in ("AXMenuButton", "AXPopUpButton"):
            self.front()
        if not macax.action(el, "AXPress"):
            raise AssertionError("cannot press %s %s" % (macax.role(el), macax.names(el)))
        time.sleep(0.3)

    def press(self, name, role=None, exact=True, limit=5.0, root=None):
        self.press_el(self.find(name, role, exact, limit, root))

    def popover(self):
        if self.popover_el() is None and not self.window("Quadrant"):
            item = self.until(self.status_item, 5, "no menu bar item")
            for attempt in (1, 2):  # a popover that closed by itself leaves the item pressed once
                self.press_el(item)
                try:
                    self.until(lambda: self.popover_el() is not None, 2, "the popover does not open")
                    break
                except AssertionError:
                    if attempt == 2:
                        raise

    def close_popover(self):
        if self.popover_el() is not None:
            self.press_el(self.status_item())
            self.until(lambda: self.popover_el() is None, 5, "the popover does not close")

    def view(self, name):
        """Home, Matrix or My day."""
        self.popover()
        self.press(name, "AXRadioButton")

    def more(self, item):
        self.popover()
        self.press(T["nav.more.aria"], "AXMenuButton")
        self.press(item, "AXMenuItem")

    def context_menu(self, el):
        """Right-click el, as a person does."""
        self.front()
        macax.action(el, "AXScrollToVisible")
        time.sleep(0.2)
        macax.right_click(macax.center(el))
        time.sleep(0.6)

    def menu(self, el, *path):
        """Open the context menu of el and choose the items of path."""
        self.context_menu(el)
        for name in path:
            self.press(name, "AXMenuItem")

    def menu_items(self, el):
        self.context_menu(el)
        return [n for m in self.els(role="AXMenuItem") for n in macax.names(m)]

    def escape(self):
        self.key("escape")
        time.sleep(0.2)

    def ensure_front(self):
        """Keys go to the app in front: never send one unless that is this app."""
        for _ in range(3):
            if macax.attr(self.app.el, "AXFrontmost"):
                return
            self.front()
        raise AssertionError("the app cannot be brought to the front, so no key is sent")

    def key(self, combo):
        if self.window("New task"):  # a panel over another app: do not activate
            macax.key_to(self.app.pid, combo)
        else:
            self.ensure_front()
            macax.key(combo)
        time.sleep(0.2)

    def type(self, text):
        if self.window("New task"):
            macax.type_to(self.app.pid, text)
        else:
            self.ensure_front()
            macax.type_text(text)

    def focus(self, el):
        if not self.window("New task"):
            macax.set_attr(self.app.el, "AXFrontmost", True)
        for win in self.windows():
            if el in list(macax.walk(win)):
                macax.action(win, "AXRaise")
        macax.set_attr(el, "AXFocused", True)
        time.sleep(0.25)

    def type_into(self, el, text, commit=None):
        """Replace the field's text by typing, as a person does; commit is a key."""
        self.focus(el)
        self.key("cmd+a")
        if text:
            self.type(text)
        else:
            self.key("delete")
        time.sleep(0.3)
        if commit:
            self.key(commit)
            time.sleep(0.3)

    def field(self, label, limit=5.0, role="AXTextField", root=None):
        """A field whose accessibility name is, or starts or ends with, this label."""
        def look():
            every = self.els(role=role, root=root)
            for match in (lambda n: n == label, lambda n: n.startswith(label + ", ") or n.endswith(", " + label)):
                hits = [e for e in every if any(match(n) for n in macax.names(e))]
                if hits:
                    return hits[0]
        return self.until(look, limit, "no %s named %r" % (role, label))

    def value(self, el):
        return str(macax.attr(el, "AXValue") or "")

    def enabled(self, el):
        return macax.attr(el, "AXEnabled") is not False

    def choose(self, popup, item):
        """Choose an item of a pop-up button."""
        self.press_el(popup)
        self.press(item, "AXMenuItem")

    def popup(self, *labels, root=None):
        def look():
            for el in self.els(root=root, role="AXPopUpButton") + self.els(root=root, role="AXMenuButton"):
                title = macax.attr(el, "AXTitleUIElement")  # the label beside a pop-up, as a screen reader reads it
                ns = macax.names(el) + (macax.names(title) if title is not None else [])
                if all(any(l in n for n in ns) for l in labels):
                    return el
        return self.until(look, 5, "no pop-up %r" % (labels,))

    def popup_choices(self, popup):
        self.press_el(popup)
        items = [n for m in self.els(role="AXMenuItem") for n in macax.names(m)]
        self.escape()
        return items

    # ---------- tasks ----------
    def row(self, title, limit=5.0, root=None):
        """The task row: its label reads title, board, date, markers (SURFACES P1)."""
        return self.find(None, "AXButton", limit=limit, root=root, starts=title + ", ")

    def row_label(self, title, limit=5.0):
        return macax.names(self.row(title, limit))[0]

    def rows(self, titles, root=None):
        """The order in which these titles show."""
        out = []
        for t in self.texts_of("AXButton", root):
            for title in titles:
                if t.startswith(title + ", ") and title not in out:
                    out.append(title)
        return out

    def texts_of(self, role, root=None):
        return [n for el in self.els(role=role, root=root) for n in macax.names(el)[:1]]

    def quadrant(self, label, limit=5.0):
        return self.find(label, "AXGroup", True, limit)

    def in_quadrant(self, title, label, limit=5.0):
        self.until(lambda: self.els(role="AXButton", starts=title + ", ", root=self.els(label, "AXGroup", True)[0]),
                   limit, "%r is not in %r" % (title, label))

    def open_task(self, title):
        self.press_el(self.row(title))
        self.field(T["item.title"])

    def pt(self, el):
        return macax.center(el)

    def drag(self, src, dst):
        macax.set_attr(self.app.el, "AXFrontmost", True)
        time.sleep(1.5)  # a drag is taken only once the view has settled
        macax.drag(self.pt(src), self.pt(dst))
        time.sleep(0.5)

    # ---------- settings ----------
    def close_settings(self):
        win = self.window(T["settings.title"])
        if win is not None:
            self.press_el(macax.attr(win, "AXCloseButton"))
            self.until(lambda: not self.window(T["settings.title"]), 5, "the settings window does not close")

    def settings(self, tab):
        if not self.window(T["settings.title"]):
            self.more(T["menu.settings"])
        self.until(lambda: self.window(T["settings.title"]), 5, "no settings window")
        self.press(tab, "AXRadioButton", root=self.window(T["settings.title"]))
        return self.window(T["settings.title"])

    def toggle(self, label, on, root=None):
        box = self.find(label, "AXCheckBox", True, root=root)
        if bool(macax.attr(box, "AXValue")) != on:
            self.press_el(box)

    # ---------- capture ----------
    def capture(self):
        """Press the default capture hotkey (ARCHITECTURE 6.12: Control Option Command Space)."""
        macax.key("ctrl+alt+cmd+space")
        return self.until(lambda: self.window("New task"), 3, "the capture box does not open")
