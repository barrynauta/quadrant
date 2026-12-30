"""@ui steps for the criteria that need the test seams of decisions E6 to E13 and FD23."""
import datetime as dt
import json
import os
import re
import shlex
import time

import yaml
from behave import use_step_matcher

import macax
import seams
from uisteps import *  # noqa: F401,F403
from uisteps import T

use_step_matcher("re")

DAY = "2026-12-21"
BRUSSELS_TOMORROW = "Europe/Helsinki"  # at 23:30 in Brussels it is 00:30 the next day there


# ---------- clock, sleep and wake (E6) ----------
def set_clock(context, date=None, hm=None, tz=None):
    """Move the running clock through QUADRANT_CLOCK_FILE; the suite's clock follows."""
    u = a(context)
    w = context.w
    moment = None
    if date:
        if tz:
            w.tz = tz
        moment = w.at(date, hm)
    else:
        moment = u.run.now().replace(microsecond=0)
        if tz:
            from zoneinfo import ZoneInfo
            w.tz = tz
            moment = moment.astimezone(ZoneInfo(tz))
    body = {}
    if date:
        body["now"] = moment.isoformat(timespec="seconds")
    if tz:
        body["tz"] = tz
    with open(w.root / "clock.json", "w") as f:
        f.write(json.dumps(body))
    u.run.start, u.run.epoch = moment, time.time()
    w.app_clock = (w.iso(moment), u.run.epoch)
    w.now = moment
    w.sync_standins()
    time.sleep(0.8)  # the file event


def sleep_mac(context):
    macax.post_distributed(seams.NOTIFY + "willSleep")
    time.sleep(0.8)


def wake_mac(context, date=None, hm=None):
    if date:
        set_clock(context, date, hm)
    macax.post_distributed(seams.NOTIFY + "didWake")
    time.sleep(0.5)


def start_app(context, hm=None, date=DAY, lead=0, popover=True, view=None):
    if hm:
        context.w.now = context.w.at(date, hm)
    u = a(context)
    if u.app is None:
        snap(context)
        u.start(lead=lead, popover=popover, view=view)
    return u


def restart_app(context, hm, date=DAY, popover=True):
    u = a(context)
    u.quit()
    u.app = None
    context.w.app_clock = None
    context.w.now = context.w.at(date, hm)
    u.start(popover=popover)
    return u


def overdue(context, title):
    return T["row.overdue"] in a(context).row_label(title, 0.5)


# ---------- US-01 ----------
@st("the clock reads 21 Dec 2026 23:30 in Brussels and an urgent task is due on 21 Dec")
def due_2330(context):
    add(context, "Due today", due=DAY)
    u = start_app(context, "23:30", view="Home")
    u.row("Due today")
    u.hold(lambda: not overdue(context, "Due today"), 1.0)


@st("the time zone of the Mac changes to one where the local date is 22 Dec")
def tz_next_day(context):
    set_clock(context, tz=BRUSSELS_TOMORROW)


@st("the Mac sleeps from 21 Dec 2026 23:50 with an urgent task due on 21 Dec shown without the overdue marker")
def sleeps_2350(context):
    add(context, "Due today", due=DAY)
    u = start_app(context, "23:50", view="Home")
    u.row("Due today")
    assert not overdue(context, "Due today")
    sleep_mac(context)


@st("the Mac wakes at 22 Dec 2026 00:10")
def wakes_0010(context):
    wake_mac(context, "2026-12-22", "00:10")
    u = a(context)
    u.popover()


# ---------- weather and photo (E7) ----------
def weather_file(context, **kw):
    f = context.w.root / "weather.json"
    f.write_text(kw.pop("body", None) or seams.weather_body(**kw))
    context.w.extra_env["QUADRANT_WEATHER_FIXTURE"] = str(f)
    return f


def photos(context):
    """The photo fixture folder: a yellow picture for Wikimedia at its root, albums as subfolders (E13)."""
    folder = context.w.root / "photos"
    if not folder.exists():
        folder.mkdir()
        seams.png(folder / "picture.png", "yellow")
        seams.sidecar(folder / "picture.png", "Yellow field")
    context.w.extra_env["QUADRANT_PHOTO_FIXTURE"] = str(folder)
    return folder


def settings_home(context):
    u = a(context)
    u.settings(T["settings.tab.home"])
    return u, u.window(T["settings.title"])


def pick_album(context, name, close=True):
    u, win = settings_home(context)
    radio = u.els(T["settings.photoSource.photos"], "AXRadioButton", root=win)
    if radio and macax.attr(radio[0], "AXValue") != 1:
        u.press_el(radio[0])
    u.choose(u.popup(T["settings.album"], root=u.window(T["settings.title"])), name)
    time.sleep(0.8)
    if close:
        u.close_settings()


def pick_wikimedia(context, close=True):
    u, win = settings_home(context)
    u.press(T["settings.photoSource.wikimedia"], "AXRadioButton", root=win)
    time.sleep(0.8)
    if close:
        u.close_settings()


def photo_shown(context, wikimedia, limit=8.0):
    """The photo band is drawn, with or without the Wikimedia credit. Which picture
    it holds cannot be read from the tree (see COVERAGE.md)."""
    u = a(context)

    def look():
        u.popover()
        return u.els(T["home.photo.aria"]) and bool(u.els(T["home.photo.wikimedia"])) == wikimedia
    u.until(look, limit, "no %s photo in the photo band" % ("Wikimedia" if wikimedia else "album"))


def weather_seen(context, limit=8.0):
    u = a(context)
    u.popover()
    return u.see_re(r"Weather in Brussels: 7\D.*Today 3\D.* to 12", limit)


def as_of(context, hm, limit=8.0):
    u = a(context)
    u.popover()
    u.see_re(r"Weather in Brussels: 7\D.*as of %s" % hm, limit)


@st("no shown board holds an urgent or important task")
def none_urgent_seam(context):
    add(context, "Low task", key="#low")


@st("the weather and the photo of the day are available")
def both_available(context):
    weather_file(context)
    seams.album(photos(context), "Holiday")
    start_app(context, "10:00")
    pick_album(context, "Holiday")


@st("the home view shows the weather, the photo and the nothing-urgent line")
def all_three(context):
    weather_seen(context)
    photo_shown(context, False)
    a(context).see(T["home.nothingUrgent"])


@st("the clock reads 21 Dec 2026 10:00 and the weather seam answers with current conditions and today's forecast for Brussels")
def weather_ok(context):
    boards(context, "A")
    weather_file(context)
    context.w.now = context.w.at(DAY, "10:00")


@st("the weather tile shows the current conditions and today's forecast")
def tile(context):
    weather_seen(context)


@st("the weather place is Brussels")
def place_brussels(context):
    boards(context, "A")
    weather_file(context)  # Brussels is the default place (ARCHITECTURE 6.12)


@st("the app asks for the weather")
def asks_weather(context):
    u = start_app(context, "10:00", view="Home")
    u.until(lambda: seams.network(context.w), 8, "no request in the network record")
    time.sleep(2.0)


@st("the network seam records one request, to the Open-Meteo forecast host only, over HTTPS")
def one_request(context):
    reqs = seams.network(context.w)
    assert len(reqs) == 1, reqs
    assert reqs[0]["url"].startswith("https://api.open-meteo.com/v1/forecast?"), reqs


@st("the request carries the latitude and longitude rounded to one decimal and no other personal data")
def rounded(context):
    from urllib.parse import parse_qs, urlsplit
    query = parse_qs(urlsplit(seams.network(context.w)[0]["url"]).query)
    for name in ("latitude", "longitude"):
        assert re.fullmatch(r"-?\d+\.\d", query[name][0]), query
    weather_only = {"latitude", "longitude", "current", "current_weather", "daily", "hourly", "timezone",
                    "timeformat", "forecast_days", "past_days", "temperature_unit", "wind_speed_unit",
                    "precipitation_unit"}
    assert set(query) <= weather_only, "parameters beyond the weather ones: %s" % sorted(set(query) - weather_only)


def fetched_at(context, hm):
    boards(context, "A")
    f = weather_file(context)
    start_app(context, hm, view="Home")
    weather_seen(context)
    return f


def forecasts(context):
    return len(seams.network(context.w, "/v1/forecast"))


@st("the last weather was fetched at 09:30 and the clock reads 10:00")
def fetched_0930(context):
    fetched_at(context, "09:30")


@st("the network seam fails")
def network_fails(context):
    context.w.extra_env["QUADRANT_NETWORK"] = "offline"


@st("the app refreshes the weather")
def refreshes(context):
    restart_app(context, "10:00")  # offline from its start, with the weather of 09:30 kept
    a(context).view("Home")


@st("the weather tile shows the last weather with its time 09:30")
def last_0930(context):
    as_of(context, "09:30")


@st("the last weather was fetched at 10:00")
def fetched_1000(context):
    fetched_at(context, "10:00")
    time.sleep(1.0)
    context.requests_before = forecasts(context)
    assert context.requests_before >= 1, "the first fetch is not in the network record"


@st("the app sends one new weather request")
def one_new(context):
    u = a(context)
    want = context.requests_before + 1
    u.until(lambda: forecasts(context) >= want, 8, "no new weather request")
    time.sleep(2.0)
    assert forecasts(context) == want, seams.network(context.w)


@st("the last weather was fetched at 09:00 and the Mac sleeps until 11:00")
def fetched_sleeps(context):
    fetched_at(context, "09:00")
    time.sleep(1.0)
    context.requests_before = forecasts(context)
    assert context.requests_before >= 1, "the first fetch is not in the network record"
    sleep_mac(context)


@st("the Mac wakes")
def wakes_1100(context):
    if "Mac sleeps and another program" in " ".join(s.name for s in context.scenario.steps):
        context.w.add_task("From outside", board="A", title="From outside", key="#urgent")
        wake_mac(context, DAY, "10:05")
    else:
        wake_mac(context, DAY, "11:00")


@st("the app sends one weather request at once")
def at_once(context):
    one_new(context)


@st("the last weather was fetched at 09:30")
def fetched_only_0930(context):
    context.weather_path = fetched_at(context, "09:30")


@st("the weather seam answers with a body of 300 KB")
def big_body(context):
    body = json.loads(seams.weather_body(temperature=20.0))
    body["padding"] = "x" * 300000
    context.weather_path.write_text(json.dumps(body))


@st("the app refreshes the weather at 10:00")
def refresh_10(context):
    context.requests_before = forecasts(context)
    set_clock(context, DAY, "10:00")
    u = a(context)
    u.until(lambda: forecasts(context) > context.requests_before, 8, "no weather request at 10:00")
    time.sleep(1.0)


@st("the answer counts as unavailable")
def unavailable(context):
    u = a(context)
    u.popover()
    u.never("Weather in Brussels: 20", 1.5)


@st("the photo source is Wikimedia and the photo of 20 Dec is kept")
def wiki_kept(context):
    boards(context, "A")
    photos(context)
    start_app(context, "10:00", "2026-12-20")
    pick_wikimedia(context)
    go(context, "Home")
    photo_shown(context, True)
    u = a(context)
    u.quit()
    u.app = None
    context.w.app_clock = None


@st("the network seam fails on 21 Dec")
def fails_21(context):
    context.w.extra_env["QUADRANT_NETWORK"] = "offline"
    start_app(context, "23:59", "2026-12-20", view="Home")


@st("the home view keeps showing the photo of 20 Dec")
def keeps_20(context):
    set_clock(context, "2026-12-21", "00:00:01")
    time.sleep(3.0)
    photo_shown(context, True)


@st("the photo source is Wikimedia, no photo was ever kept, and the network seam fails")
def wiki_never(context):
    context.w.extra_env["QUADRANT_NETWORK"] = "offline"
    boards(context, "A")
    seams.album(photos(context), "Holiday")


@st("an Apple Photos album is picked")
def album_picked(context):
    start_app(context, "10:00")
    pick_album(context, "Holiday", close=False)
    pick_wikimedia(context)


@st("the home view shows the album photo of the day")
def album_of_day(context):
    photo_shown(context, False)


# ---------- US-03, US-17, US-49: notifications (E10) ----------
def quiet_one(context, limit=8.0, title=None):
    u = a(context)
    u.until(lambda: seams.notifications(context.w), limit, "no line in the notification record")
    time.sleep(2.0)
    got = seams.notifications(context.w)
    assert len(got) == 1, "expected one notification: %s" % got
    assert not got[0].get("sound"), "the notification has a sound: %s" % got[0]
    if title:
        assert got[0].get("title") in title, got[0]
    return got[0]


@st("one quiet system notification is sent")
def one_quiet(context):
    quiet_one(context, title=(T["notif.missed.title"], T["notif.stintMissing.title"], T["notif.stintFailed.title"]))


@st("an armed slot is missed")
def slot_missed(context):
    add(context, "Slot task")
    context.w.arm_task("Slot task", "10:00", "11:00")
    start_app(context, "09:50")
    sleep_mac(context)
    wake_mac(context, DAY, "11:05")


@st("Quadrant sends its system notification")
def sends_it(context):
    a(context).until(lambda: seams.notifications(context.w), 8, "no line in the notification record")


@st("the notification plays no sound and is sent once")
def silent_once(context):
    quiet_one(context, title=(T["notif.missed.title"],))


# ---------- US-10 handoff (E8) ----------
RICH = {"key": "#urgent", "due": "2026-12-24", "board": "Errands",
        "children": ["Compare the two offers first.", "- [x] Get the train prices",
                     "link: https://example.org/offer", "note: Ask before the 23rd."]}
CHECK_TOKEN = re.compile(r"--- data (\S+) ---")


def handoff_task(context, title="Trip budget", **kw):
    kw = dict(RICH, **kw)
    board = kw.pop("board")
    add(context, title, board, kw.pop("key"), **kw)
    context.handoff_title = title


def open_item(context, start="Trip budget"):
    u = start_app(context)
    u.popover()
    if not u.els(T["item.sendToClaude"], "AXButton", True):
        u.view("Matrix")
        u.press_el(u.find(None, "AXButton", starts=start))
        u.find(T["item.sendToClaude"], "AXButton", True)
    return u


def press_send(context, start="Trip budget"):
    u = open_item(context, start)
    u.press(T["item.sendToClaude"], "AXButton")


def wait_step(context, step_name, limit=10.0, count=1):
    u = a(context)
    u.until(lambda: len(seams.handoff(context.w, step_name)) >= count, limit,
            "no %r line in the handoff record (it holds %s)"
            % (step_name, [r.get("step") for r in seams.handoff(context.w)]))
    return seams.handoff(context.w, step_name)[count - 1]


def pasted(context, limit=10.0):
    return seams.content(wait_step(context, "paste", limit))


def error_line(context, key, limit=8.0, **fill):
    u = a(context)
    text = T[key]
    for k, v in fill.items():
        text = text.replace("{%s}" % k, v)
    u.see(text, limit)


def on_pasteboard(context, needle):
    rec = wait_step(context, "pasteboard", 4)
    assert any(needle in seams.content(r) for r in seams.handoff(context.w, "pasteboard")), rec


@st("the Warp, marker and pasteboard seams are faked, and the marker appears 3 seconds after the launch")
def marker_3(context):
    context.w.extra_env["QUADRANT_HANDOFF_MARKER"] = "3"
    handoff_task(context)


@st("Barry presses the send-to-Claude-Code button of a task")
def press_of_task(context):
    press_send(context)


@st("the launch configuration is written without any task text")
def config_clean(context):
    text = "\n".join(seams.values(wait_step(context, "launchConfig")))
    assert ".ready" in text and "claude" in text, text
    for secret in ("Trip budget", "Compare the two offers", "train prices", "Ask before"):
        assert secret not in text, "task text in the launch configuration: %r" % secret


@st("2 seconds after the marker one paste of the cleaned text is sent to Warp")
def one_paste(context):
    text = pasted(context)
    time.sleep(1.5)
    assert len(seams.handoff(context.w, "paste")) == 1, seams.handoff(context.w)
    assert "Trip budget" in text, text
    gap = (seams.when(seams.handoff(context.w, "paste")[0]) - seams.when(wait_step(context, "open"))).total_seconds()
    assert 4.0 <= gap <= 8.0, "the paste came %.1f s after the launch, expected 3 s to the marker plus 2 s" % gap


@st("no Return is sent")
def no_return(context):
    steps_ = {r.get("step") for r in seams.handoff(context.w)}
    assert steps_ <= {"launchConfig", "open", "marker", "pasteboard", "paste"}, steps_
    assert not pasted(context).endswith(("\n", "\r")), "the pasted text ends with a line break"


@st("a task has a title, a description, a date, a board, a quadrant, notes, links, subtasks and an id")
def rich_task(context):
    handoff_task(context)


@st("Barry presses the send-to-Claude-Code button")
def press_it(context):
    if not hasattr(context, "handoff_title"):
        handoff_task(context)
    press_send(context, context.handoff_title.split()[0])


@st("the pasted text starts with the instruction lines, then the data block between two lines with the handoff token")
def shape(context):
    lines_ = pasted(context).split("\n")
    opening = [i for i, l in enumerate(lines_) if CHECK_TOKEN.fullmatch(l)]
    assert len(opening) == 1 and opening[0] >= 1, lines_
    token = CHECK_TOKEN.fullmatch(lines_[opening[0]]).group(1)
    assert lines_[0].startswith("Quadrant task.") and token in lines_[0], lines_[0]
    assert lines_[-1] == "--- end of data %s ---" % token, lines_[-1]


@st("the data block holds the title, description, date, board, quadrant, notes, links, subtasks and id")
def holds_all(context):
    block = pasted(context).split("--- data ", 1)[1]
    lines_ = block.split("\n")
    for want in ("Trip budget", "Compare the two offers first.", "Get the train prices",
                 "https://example.org/offer", "Ask before the 23rd.", context.w.task_id("Trip budget")):
        assert want in block, "not in the data block: %r\n%s" % (want, block)
    assert any(l.startswith("Board:") and "Errands" in l and "Urgent" in l for l in lines_), block
    assert any("Due:" in l and "24" in l.split("Due:")[1] for l in lines_), block


@st("the instruction asks Claude Code to ask Barry for confirmation and only then to run `focus done <id> --source claude-code`")
def instruction(context):
    head = pasted(context).split("--- data ", 1)[0]
    command = "focus done %s --source claude-code" % context.w.task_id("Trip budget")
    assert command in head, head
    assert "confirm" in head.lower() and "Barry" in head, head


@st("the marker seam writes the marker only 10 seconds after the launch")
def marker_10(context):
    context.w.extra_env["QUADRANT_HANDOFF_MARKER"] = "10"
    handoff_task(context)


@st("the button shows the busy state right after the press")
def busy(context):
    u = a(context)
    button = u.find(T["item.sendToClaude.busy"], "AXButton", limit=3)
    assert not u.enabled(button), "the busy button is not disabled"


@st("a second press while the handoff waits for the marker opens no second launch configuration")
def second_press(context):
    u = a(context)
    macax.action(u.find(T["item.sendToClaude.busy"], "AXButton"), "AXPress")
    time.sleep(2.0)
    assert len(seams.handoff(context.w, "launchConfig")) == 1, seams.handoff(context.w)
    assert not seams.handoff(context.w, "paste"), "pasted before the marker"


@st("the marker seam never writes the marker")
def marker_never(context):
    context.w.extra_env["QUADRANT_HANDOFF_MARKER"] = "never"
    handoff_task(context)


@st("after 15 seconds the handoff error shows the text `handoff.error.noStart`")
def no_start(context):
    u = a(context)
    wait_step(context, "open", 5)
    u.never("did not start within", 1.5)
    set_clock(context, DAY, (u.run.now() + dt.timedelta(seconds=15)).strftime("%H:%M:%S"))
    error_line(context, "handoff.error.noStart", 17, seconds="15")


@st("nothing is pasted")
def nothing_pasted(context):
    time.sleep(1.0)
    assert not seams.handoff(context.w, "paste"), seams.handoff(context.w)


@st("the cleaned text is on the pasteboard of this Mac only")
def cleaned_on_pasteboard(context):
    on_pasteboard(context, "--- end of data")


def long_notes(total):
    notes, left = [], total
    while left > 0:
        n = min(left, 900)
        notes.append("note: " + "n" * n)
        left -= n
    return notes


@st("a task whose cleaned text is longer than 8,000 characters")
def too_long(context):
    handoff_task(context, children=["d" * 1000] + long_notes(8000))


@st("the handoff error shows the text `handoff.error.length`")
def too_long_error(context):
    u = a(context)
    u.see_re(r"longer than 8[,. \u202f]?000 characters, so it was not pasted", 8)


@st("a task title holds an escape sequence, a zero-width character, a tag character, U+2028, CR and CRLF")
def dirty(context):
    title = "Odd \x1b[31mred\u200bzero\U000e0041tag\u2028sep\rreturn"
    boards(context, "A")
    a(context)
    tid = context.w.add_task("Odd", board="A", title=title, key="#urgent")
    path = context.w.bpath("A")
    text = path.read_bytes()
    assert tid.encode() in text
    path.write_bytes(text + "  first line\r\n  second\rline\n  --- not the end\n".encode())
    context.handoff_title = "Odd"


@st("its description holds a line that starts with `---`")
def dashes(context):
    assert "--- not the end" in context.w.bpath("A").read_text()


@st("the pasted text holds none of these characters and only LF line breaks")
def none_of_them(context):
    text = pasted(context)
    for bad in ("\x1b", "\u200b", "\U000e0041", "\u2028", "\r"):
        assert bad not in text, "%r is in the pasted text: %r" % (bad, text)
    assert "red" in text and "return" in text, text


@st("the description line starts with a space before `---`")
def spaced(context):
    lines_ = pasted(context).split("\n")
    assert " --- not the end" in lines_, lines_


@st("the state folder path holds a space and a quote")
def odd_state(context):
    context.w.state = context.w.root / "sta te's"
    handoff_task(context)


@st("the command line of the launch configuration, parsed as the shell receives it, gives the marker path as one word")
def one_word(context):
    record = wait_step(context, "launchConfig")
    found = []

    def walk(node):
        if isinstance(node, dict):
            for v in node.values():
                walk(v)
        elif isinstance(node, list):
            for v in node:
                walk(v)
        elif isinstance(node, str) and ".ready" in node:
            found.append(node)
    for text in seams.values(record):
        walk(yaml.safe_load(text) if "\n" in text else text)
    commands = [c for c in found if "claude" in c]
    assert commands, "no command line with the marker in %s" % record
    words = shlex.split(commands[0])
    state = os.path.realpath(context.w.state)
    paths = [w_ for w_ in words if w_.endswith(".ready") and os.path.realpath(w_).startswith(state + os.sep)]
    assert len(paths) == 1, "the marker path is not one word: %s" % words


@st("a task whose cleaned text is exactly 8,000 characters")
def exactly(context):
    # Measure one handoff, then lengthen the notes by what is missing.
    handoff_task(context, children=["note: " + "n" * 100])
    press_send(context)
    have = len(pasted(context))
    path = context.w.bpath("Errands")
    missing = 8000 - have
    extra = []
    while missing > 0:  # each added note costs its text and what the app puts around it
        if not extra:
            per_line = 1
        n = min(missing - per_line, 900)
        if n < 1:
            break
        extra.append("note: " + "m" * n)
        missing -= n + per_line
    path.write_text(path.read_text() + "".join("  %s\n" % l for l in extra))
    u = a(context)
    u.press(T["item.back"], "AXButton", exact=False)
    time.sleep(2.0)
    (context.w.root / "handoff.jsonl").write_text("")


@st("Barry presses the send-to-Claude-Code button and the marker appears")
def press_marker(context):
    press_send(context)
    wait_step(context, "open")


@st("the text is pasted without Enter")
def without_enter(context):
    text = pasted(context)
    assert len(text) == 8000, "test setup: the pasted text has %d characters, not 8,000" % len(text)
    assert not text.endswith(("\n", "\r"))


@st("no handoff error shows")
def no_error(context):
    u = a(context)
    u.never("so nothing was pasted", 1.5)
    u.never("so it was not pasted", 0.3)


# ---------- US-11 watcher (E11) ----------
def outside(context, title="From outside"):
    context.w.add_task(title, board="A", title=title, key="#urgent")


@st("the watch seam is off, the poll interval is 60 seconds and the last poll ran at 10:00:00")
def watch_off(context):
    context.w.extra_env["QUADRANT_WATCH"] = "off"  # 60 s is the default poll interval
    add(context, "Seed task", "A")
    start_app(context, "10:00", view="Matrix")
    a(context).row("Seed task")


@st("another program changed board A at 10:00:10")
def changed_at(context):
    set_clock(context, DAY, "10:00:10")
    outside(context)


@st("the clock moves to 10:01:00")
def to_1001(context):
    set_clock(context, DAY, "10:01:00")


@st("the matrix shows the change")
def shows_change(context):
    u = a(context)
    u.view("Matrix")
    u.row("From outside", 6)


@st("the watch seam is off and the next poll is not due")
def watch_off_idle(context):
    watch_off(context)
    time.sleep(1.0)


@st("another program changed board A")
def changed(context):
    outside(context)
    u = a(context)
    u.never("From outside, ", 2.0)


@st("Barry chooses the manual refresh")
def manual_refresh(context):
    u = a(context)
    u.popover()
    u.press(T["nav.refresh.aria"], "AXButton")


@st("the watch seam fails while the app runs")
def watch_fail(context):
    context.w.extra_env["QUADRANT_WATCH"] = "fail"
    add(context, "Seed task", "A")


@st("the app falls back to the poll")
def falls_back(context):
    start_app(context, "10:00", view="Matrix")
    a(context).row("Seed task")


@st("the event log holds a `watcherFellBackToPolling` event")
def fell_back(context):
    a(context).until(lambda: any(e.get("event") == "watcherFellBackToPolling" for e in context.w.log_events()),
                     8, "no watcherFellBackToPolling event")


@st("the Mac sleeps and another program changes board A meanwhile")
def sleeps_changes(context):
    add(context, "Seed task", "A")
    start_app(context, "10:00", view="Matrix")
    a(context).row("Seed task")
    sleep_mac(context)


@st("the matrix shows the change no later than the next poll")
def by_next_poll(context):
    set_clock(context, DAY, "10:06:05")
    shows_change(context)


# ---------- US-12 calendar (E9) ----------
def calendar_file(context, names, events):
    f = context.w.root / "calendar-e9.json"
    with open(f, "w") as out:
        out.write(seams.calendar_text(names, events))
    context.w.extra_env["QUADRANT_CALENDAR_FIXTURE"] = str(f)


HOME_EVENT = ("Home", "Plumber visit", "11:00", "11:30")
SPORT_EVENT = ("Sport", "Swim lesson", "12:00", "12:30")


def day_settings(context):
    u = a(context)
    u.settings(T["settings.tab.day"])
    return u, u.window(T["settings.title"])


def select_calendars(context, close=True, **wanted):
    u, win = day_settings(context)
    for name, on in wanted.items():
        u.toggle(name, on, root=u.window(T["settings.title"]))
        time.sleep(0.5)
    if close:
        u.close_settings()


def home_selected(context, events=(HOME_EVENT, SPORT_EVENT), sport=False):
    boards(context, "A")
    calendar_file(context, ("Home", "Sport"), events)
    start_app(context, "10:00")
    select_calendars(context, Home=True, Sport=sport)


def event_shown(context, event, limit=8.0):
    cal, title, start, end = event
    a(context).see_re(r"%s, %s, %s to %s" % (title, cal, start, end), limit)


@st("the calendar seam holds the calendars Home and Sport, each with one event today, and only Home is selected")
def only_home(context):
    home_selected(context)


@st("the day view shows the event of Home with the name Home")
def home_named(context):
    event_shown(context, HOME_EVENT)


@st("it does not show the event of Sport")
def no_sport(context):
    a(context).never("Swim lesson", 1.5)


@st("Home and Sport are both selected")
def both_selected(context):
    home_selected(context, sport=True)


@st("the day view shows the events of both, each with the name of its calendar")
def both_events(context):
    event_shown(context, HOME_EVENT)
    event_shown(context, SPORT_EVENT)


@st("calendar inclusion is off and the day view shows a scheduled task")
def inclusion_off(context):
    calendar_file(context, ("Home", "Sport"), (HOME_EVENT, SPORT_EVENT))
    add(context, "Block task", "A")
    context.w.plan("Block task", "14:00", "14:30")
    start_app(context, "10:00")
    u, win = day_settings(context)
    u.toggle(T["settings.calendar"], False, root=win)
    time.sleep(0.5)
    u.close_settings()
    day(context).row("Block task")
    u.never("Plumber visit", 1.0)


@st("Barry turns calendar inclusion on with Home selected")
def turns_on(context):
    u, win = day_settings(context)
    u.toggle(T["settings.calendar"], True, root=win)
    time.sleep(0.8)
    select_calendars(context, Home=True, Sport=False)


@st("at the next refresh the day view shows the events of Home")
def next_refresh(context):
    u = day(context)
    u.press(T["nav.refresh.aria"], "AXButton")
    event_shown(context, HOME_EVENT)


@st("the scheduled task stays in its slot")
def stays(context):
    block_times(context, "Block task", "14:00", "14:30")
    stored_times(context, "Block task", "14:00", "14:30")


@st("the selected calendar Home is no longer available on the Mac")
def home_gone(context):
    home_selected(context)
    calendar_file(context, ("Sport",), (SPORT_EVENT,))
    time.sleep(1.5)


@st("the day view shows no events of Home")
def no_home(context):
    a(context).never("Plumber visit", 1.5)


@st("it shows a line that names the calendar Home and points to the calendar choice in settings")
def gone_line(context):
    u = a(context)
    u.see(T["day.calendarGone"].replace("{calendar}", "Home"), 6)
    u.find(T["common.openSettings"], None, True)  # a button or a link


@st("the day view shows the events of Home")
def shows_home(context):
    home_selected(context, events=(HOME_EVENT,))
    day(context)
    event_shown(context, HOME_EVENT)


@st("an event is added to Home in macOS Calendar")
def event_added(context):
    calendar_file(context, ("Home", "Sport"), (HOME_EVENT, ("Home", "Added later", "13:00", "13:30")))


@st("the day view shows the new event without any action from Barry")
def new_event(context):
    event_shown(context, ("Home", "Added later", "13:00", "13:30"))


# ---------- US-13 drag onto an hour row (FD23) ----------
def hour_row(context, hm):
    """The widest element labelled HH:00: the row that takes a drop."""
    u = a(context)
    rows_ = u.until(lambda: u.els(hm, exact=True), 4, "no hour row labelled %r (FD23)" % hm)
    return max(rows_, key=lambda el: macax.frame(el)[2])


def drag_onto(context, title, row_hm, minutes):
    u = go(context, "Matrix")
    u.row(title)
    macax.set_attr(u.app.el, "AXFrontmost", True)
    time.sleep(1.5)  # a drag is taken only once the view has settled
    source = u.pt(u.row(title))
    segment = u.pt(u.find("My day", "AXRadioButton", True))

    def target():
        row = hour_row(context, row_hm)
        macax.action(row, "AXScrollToVisible")
        time.sleep(0.5)
        x, y, width, height = macax.frame(hour_row(context, row_hm))
        return x + width / 2, y + HOUR_POINTS * minutes / 60 + 3
    macax.drag_over(source, segment, target)
    time.sleep(0.8)


HOUR_POINTS = 48.0  # token size.hour (SURFACES section 7)


@st("a task has a duration of 60 minutes and today's day view shows 14:00 free")
def sixty(context):
    add(context, "Sixty task", dur=60)
    start_app(context, "13:00", view="My day")
    hour_row(context, "14:00")


@st("Barry drags the task from the matrix onto 14:00")
def drag_1400(context):
    drag_onto(context, "Sixty task", "14:00", 0)


@st("the day view shows the task from 14:00 to 15:00")
def from_14(context):
    day(context)
    block_times(context, "Sixty task", "14:00", "15:00")


@st("the day view shows 28 Mar 2027, when clocks in Brussels go forward at 02:00")
def dst_day(context):
    add(context, "Night task", dur=30)
    start_app(context, "00:30", "2027-03-28", view="My day")


@st("Barry drags a task onto 02:15")
def drag_0215(context):
    drag_onto(context, "Night task", "02:00", 15)


@st("the task starts at 03:00")
def starts_03(context):
    day(context)
    u = a(context)
    u.until(lambda: "03:00 to " in u.row_label("Night task", 0.5), 6, "the block does not start at 03:00")
    assert context.w.entry("Night task", "2027-03-28")["start"] == "03:00"


# ---------- US-17, US-18: sleep, wake, time zone (E6) ----------
@st("an armed task is on the day from 10:00 to 11:00 and the Mac sleeps from 09:50")
def armed_sleeps(context):
    add(context, "Slot task")
    context.w.arm_task("Slot task", "10:00", "11:00")
    start_app(context, "09:50")
    sleep_mac(context)


@st("the Mac wakes at 10:20")
def wakes_1020(context):
    wake_mac(context, DAY, "10:20")


@st("the Mac wakes at 11:05")
def wakes_1105(context):
    wake_mac(context, DAY, "11:05")


@st("the Mac wakes at 10:57")
def wakes_1057(context):
    wake_mac(context, DAY, "10:57")


@st("the Stint stand-in receives one request that runs only the break, until 11:00")
def break_only_ui(context):
    r = wait_start(context)
    assert "--until" not in r and hm_of(opt(r, "--break-until")) == "11:00", r


@st("no request is sent to the Stint stand-in")
def no_request(context):
    time.sleep(3.0)
    assert not context.w.requests(), context.w.requests()


@st("the task shows as missed with the missed-slot notice")
def missed_with_notice(context):
    context.execute_steps("Then the task shows as missed")
    u = a(context)
    u.popover()
    u.see(T["notice.missedSlot"].replace("{title}", "Slot task").replace("{start}", "10:00")
          .replace("{end}", "11:00"), 6)


@st("Stint is not installed and a task is armed for 10:00 to 11:00")
def no_stint_armed(context):
    add(context, "Slot task")
    context.w.arm_task("Slot task", "10:00", "11:00")
    os.rename(context.w.stint_path, context.w.stint_path + ".away")
    near(context, DAY, "10:00", 8)


@st("the failed-request notice names what failed and the task")
def failed_names_task(context):
    u = a(context)
    u.popover()
    u.see_re(r"Stint could not .*Slot task|Slot task.*Stint could not", 10)


@st("an armed task is on the day from 10:00 to 11:00")
def armed_1000(context):
    add(context, "Slot task")
    context.w.arm_task("Slot task", "10:00", "11:00")
    near(context, DAY, "10:00", 8)


@st("the timer starts at 10:00")
def timer_starts(context):
    day(context)
    move_clock(context, DAY, "10:00")
    wait_start(context)


@st("Quadrant sends no system notification for the start")
def no_start_note(context):
    time.sleep(3.0)
    assert not seams.notifications(context.w), seams.notifications(context.w)


@st("the clock reads 09:00 in Brussels and a task is armed for 10:00 to 11:00")
def armed_0900(context):
    add(context, "Slot task")
    context.w.arm_task("Slot task", "10:00", "11:00")
    start_app(context, "09:00", view="My day")
    block_times(context, "Slot task", "10:00", "11:00")


@st("the time zone of the Mac changes to London")
def to_london(context):
    set_clock(context, tz="Europe/London")


@st("the task stays armed for 10:00 to 11:00 London time")
def stays_london(context):
    day(context)
    block_times(context, "Slot task", "10:00", "11:00")
    stored_times(context, "Slot task", "10:00", "11:00")
    assert context.w.arm("Slot task") == "armed", context.w.arm("Slot task")
    assert not starts(context), "a start before 10:00 London time: %s" % starts(context)
    set_clock(context, DAY, "09:59:57")  # London time now
    check_start(context, "10:55", "11:00")


@st("the entry shows `arm` missed")
def arm_missed(context):
    a(context).until(lambda: context.w.arm("Slot task") == "missed", 6, "the entry is not missed")


@st("the Stint status shows a timer that ends at 10:30:00 and the Mac sleeps from 10:00")
def status_1030(context):
    boards(context, "A")
    context.w.ready()
    context.w.now = context.w.at(DAY, "10:00")
    running(context, "10:30", task="Other work")
    start_app(context, "10:00", view="My day")
    u = a(context)
    u.see_re(r"(29|30) min left", 8)
    sleep_mac(context)


@st("the Mac wakes at 10:20:00")
def wakes_102000(context):
    wake_mac(context, DAY, "10:20:00")


@st("the app shows 10 minutes left, right within 1 second")
def ten_left(context):
    u = a(context)
    u.popover()
    end = context.w.at(DAY, "10:30")

    def look():
        texts = u.texts() + macax.names(u.status_item())
        for t in texts:
            clock = re.fullmatch(r"(\d{1,2}):(\d\d)", t)
            if clock and int(clock.group(1)) <= 10:
                left = int(clock.group(1)) * 60 + int(clock.group(2))
                return abs(left - (end - u.run.now()).total_seconds()) <= 1.5
        return any(re.search(r"(?<!\d)(10|9) min left", t) for t in texts)
    u.until(look, 4, "no 10 minutes left")


# ---------- US-19 refusals (E13) ----------
@st("the weather seam finds no place for the name entered")
def no_place(context):
    f = context.w.root / "places.json"
    f.write_text(json.dumps([{"name": "Ghent", "latitude": 51.05, "longitude": 3.72}]))
    context.w.extra_env["QUADRANT_PLACES_FIXTURE"] = str(f)
    weather_file(context)
    boards(context, "A")


@st("Barry sets that name as the weather place")
def sets_place(context):
    start_app(context, "10:00")
    u, win = settings_home(context)
    u.type_into(u.field(T["settings.weatherPlace"], root=win), "Nowhereville", "return")


@st("the old place stays")
def old_place(context):
    u = a(context)
    u.close_settings()
    u, win = settings_home(context)
    u.until(lambda: u.value(u.field(T["settings.weatherPlace"], root=win)) == "Brussels", 5,
            "the weather place field does not show Brussels")


@st("the photo album Barry picked earlier no longer exists")
def album_vanishes(context):
    boards(context, "A")
    folder = photos(context)
    seams.album(folder, "Holiday", "red")
    seams.album(folder, "Family", "green")
    start_app(context, "10:00")
    pick_album(context, "Holiday", close=False)
    pick_album(context, "Family", close=False)


@st("Barry selects that album in settings")
def selects_gone(context):
    import shutil
    u, win = settings_home(context)
    u.press_el(u.popup(T["settings.album"], root=win))
    item = u.find("Holiday", "AXMenuItem", True)
    shutil.rmtree(context.w.root / "photos" / "Holiday")  # gone between the list and the choice
    time.sleep(0.5)
    u.press_el(item)


@st("the old photo setting stays")
def old_photo(context):
    u = a(context)
    popup = u.popup(T["settings.album"], root=u.window(T["settings.title"]))
    u.until(lambda: "Family" in " ".join(macax.names(popup)), 5, "the album pop-up does not show Family")


# ---------- US-21, US-37: loading and a folder that is gone ----------
def gone_folder(context):
    add(context, "Errand one", "Errands")
    boards(context, "Garden")
    context.w.ready()
    context.kb_away = context.w.root / "kb-away"
    os.rename(context.w.kb, context.kb_away)


def state_files(context):
    w = context.w
    return {str(p): p.read_bytes() for p in (w.state / "settings.json", w.state / "day.json") if p.exists()}


@st("the boards are still loading")
def still_loading(context):
    gone_folder(context)  # US-37 AC16: loading while the saved folder may still appear


@st("the popover shows the loading state")
def popover_loading(context):
    u = a(context)
    u.until(lambda: u.popover_el() is not None, 3, "no popover")
    u.see(T["common.loading"], 3)


@st("the saved KB folder is gone at launch and stays gone")
def gone_stays(context):
    gone_folder(context)
    context.files_before = state_files(context)
    start_app(context, "10:00")


@st("the clock moves 60 seconds past the launch")
def past_60(context):
    set_clock(context, DAY, "10:01:01")


@st("the app shows the state without boards with one line and the choose-folder-again action")
def folder_gone_state(context):
    u = a(context)
    u.popover()
    u.see(T["storage.folderGone"].split("{folder}")[1].strip(), 8)
    u.find(T["storage.chooseAgain"], "AXButton", True)


@st("nothing is written")
def nothing_written(context):
    time.sleep(1.0)
    assert not context.w.kb.exists(), "the app made the gone folder again"
    assert sorted(p.name for p in context.kb_away.iterdir()) == ["Errands.md", "Garden.md", "boards.json"]
    assert state_files(context) == context.files_before, "a state file changed"


@st("the saved KB folder is gone at launch")
def gone_at_launch(context):
    gone_folder(context)
    start_app(context, "10:00")


@st("the folder appears 20 seconds after the launch")
def appears(context):
    set_clock(context, DAY, "10:00:20")
    os.rename(context.kb_away, context.w.kb)


@st("the boards load without any action from Barry")
def loads(context):
    u = a(context)
    u.popover()
    u.row("Errand one", 12)


@st("the clock moves 30 seconds past the launch")
def past_30(context):
    set_clock(context, DAY, "10:00:30")


@st("Barry refuses photo access during the first run and the photo source is Apple Photos")
def photos_refused(context):
    context.w.extra_env["QUADRANT_PHOTO_FIXTURE"] = "refused"
    context.execute_steps("Given the Mac has no Quadrant settings\n"
                          "Given Barry picked a test KB folder whose `boards.json` lists two invented boards\n"
                          "When Barry confirms the KB backend")


@st("the home view shows no photo and the rest shows as usual")
def no_photo(context):
    u = a(context)
    u.row("Errand one", 8)
    u.row("Garden one")
    u.find("Start a Pomodoro", "AXButton")
    u.never(T["home.photo.aria"], 1.0)
