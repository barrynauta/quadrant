"""Stint stand-in, day plan and timer steps (US-29 to US-32, US-50, US-51, US-54)."""
import datetime as dt
import json
import re
import time

from behave import step, use_step_matcher

import kbfile as kf
from helpers import T as TEXTS
import stint_standin
from helpers import start_lazy

use_step_matcher("re")

HM = r"(\d\d:\d\d)"
D = r"(\d{4}-\d\d-\d\d)"


def w_(context):
    return context.w


def add(context, name, **kw):
    kw.setdefault("title", "Task " + name)
    return context.w.add_task(name, **kw)


def ensure(context, name):
    if not context.w.where(name):
        add(context, name)
    context.w.current = name


def script(context, **verbs):
    context.w.stint["script"].update(verbs)


def plan_unless_there(context, name, a, b):
    es = context.w.entries(name) if context.w.where(name) else []
    if not es:
        context.w.plan(name, a, b)
    else:
        assert (es[0]["start"], es[0]["end"]) == (a, b), "setup: entry is %s" % es[0]


def clock(context, hm, date=None):
    context.w.clock(hm, date)


def pre_clock(context, default):
    """The scenario names the clock after this step, or not at all."""
    context.w.clock(default)


def when(context, text):
    """An ISO time of a request as an aware datetime."""
    return dt.datetime.fromisoformat(text)


def opts(argv):
    return stint_standin.parse_args(argv[1:])


def one(context, verb):
    reqs = context.w.requests(verb)
    assert len(reqs) == 1, "expected one %s request, got %s %s" % (verb, context.w.requests(),
                                                               context.w.last and context.w.last.describe())
    return reqs[0]


def at_time(context, value, hm):
    want = context.w.at(context.w.today().isoformat(), hm)
    assert value and when(context, value) == want, "expected %s, got %s" % (want.isoformat(), value)


def new_requests(context):
    return context.w.requests()[context.w.log_before:]


# stand-in modes

@step(r"the Stint stand-in plays contract v(\d)")
def mode(context, v):
    context.w.stint["mode"] = "v" + v


@step(r"the Stint stand-in plays contract v(\d) with no timer running")
def mode_idle(context, v):
    context.w.stint["mode"] = "v" + v
    context.w.idle()


@step(r"(?:" r"the Stint stand-in has no timer running|no timer runs in the Stint stand-in" r")")
def idle(context):
    context.w.idle()


# entries

@step(r"(?:task )?X is on (?:today's day plan|the day) from " + HM + " to " + HM)
def x_day(context, a, b):
    context.w.plan("X", a, b)


@step(r"task X is on today's day plan")
def x_today(context):
    context.w.plan("X", "12:00", "12:30")


@step(r"the clock reads " + D + " " + HM + r"(?: in time zone ([\w/]+))? and task X is on (?:today's day plan|the day) from " + HM + " to " + HM)
def clock_x_day(context, date, hm, tz, a, b):
    if tz:
        context.w.tz = tz
    context.w.now = context.w.at(date, hm)
    plan_unless_there(context, "X", a, b)


@step(r"the clock reads " + HM + " and task X is on (?:today's day plan|the day) from " + HM + " to " + HM)
def hm_x_day(context, hm, a, b):
    context.w.clock(hm)
    context.w.plan("X", a, b)


@step(r"the clock reads " + HM + " and task B is on today's day plan from " + HM + " to " + HM)
def hm_b_day(context, hm, a, b):
    context.w.clock(hm)
    context.w.plan("B", a, b)


@step(r"X is on the day from " + HM + " to " + HM + " and the clock reads " + HM)
def x_day_clock(context, a, b, hm):
    context.w.clock(hm)
    if not context.w.entries("X"):
        context.w.plan("X", a, b)
    else:
        e = context.w.entry("X")
        assert (e["start"], e["end"]) == (a, b), "setup: entry is %s" % e


@step(r"task X has the duration (\d+) minutes and is on the day from " + HM + " to " + HM)
def x_dur(context, n, a, b):
    add(context, "X", dur=int(n))
    pre_clock(context, "09:00")
    context.w.plan("X", a, b)


@step(r"the short-task threshold is (\d+) minutes and the break length is (\d+) minutes")
def thr_brk(context, t, b):
    context.w.setting_named(int(t), "threshold", "short task")
    context.w.setting_named(int(b), "break length", "breaklength", "break minutes")


@step(r"the short-task threshold is (\d+) minutes")
def thr(context, t):
    context.w.setting_named(int(t), "threshold", "short task")


# request checks

@step(r"the Stint stand-in receives one `start` request with `--until (\S+)`, `--break-until (\S+)`, `--from quadrant` and `--ref <id of X>`")
def start_full(context, u, b):
    o, _ = opts(one(context, "start"))
    assert when(context, o.get("--until")) == when(context, u), o
    assert when(context, o.get("--break-until")) == when(context, b), o
    assert o.get("--from") == "quadrant" and o.get("--ref") == context.w.task_id("X"), o


@step(r"the start request has `--until` at " + HM + " and `--break-until` at " + HM)
def until_brk(context, u, b):
    o, _ = opts(one(context, "start"))
    at_time(context, o.get("--until"), u)
    at_time(context, o.get("--break-until"), b)


@step(r"the start request has `--until` at " + HM)
def until_only(context, u):
    o, _ = opts(one(context, "start"))
    at_time(context, o.get("--until"), u)


@step(r"it has no `--break-until`")
def no_brk(context):
    assert "--break-until" not in opts(one(context, "start"))[0]


@step(r"the start request has `--until` at " + HM + " and no `--break-until`")
def until_no_brk(context, u):
    o, _ = opts(one(context, "start"))
    at_time(context, o.get("--until"), u)
    assert "--break-until" not in o, o


@step(r"Quadrant asks Stint for the break only, ending at " + HM + ", with no focus time")
def break_only(context, b):
    o, _ = opts(one(context, "start"))
    assert "--until" not in o, o
    at_time(context, o.get("--break-until"), b)


@step(r"the Stint stand-in receives one `start` request with `--until` at " + HM + ", `--from quadrant` and no `--break-until` or `--ref`")
def v1_start(context, u):
    o, _ = opts(one(context, "start"))
    at_time(context, o.get("--until"), u)
    assert o.get("--from") == "quadrant" and "--break-until" not in o and "--ref" not in o, o


@step(r"`day.json` holds the link record of X with `from` quadrant and the request time")
def link(context):
    text = json.dumps(context.w.day_file())
    assert context.w.task_id("X") in text and '"quadrant"' in text, text
    stamps = []
    for s in re.findall(r'"(\d{4}-\d\d-\d\dT[^"]+)"', text):
        try:
            stamps.append(dt.datetime.fromisoformat(s.replace("Z", "+00:00")))
        except ValueError:
            pass
    # other common encodings of the same instant: Unix or Apple reference seconds, milliseconds
    now = context.w.now.timestamp()
    forms = (now, now - 978307200, now * 1000)
    numbers = [float(x) for x in re.findall(r':\s*(-?\d+(?:\.\d+)?)\b', text)]
    assert context.w.now in stamps or any(abs(n - f) < 1 for n in numbers for f in forms), \
        "request time not in day.json: " + text


# arm states

@step(r"`focus day --json` shows the entry of (\w) with `arm` (\w+)")
def arm_is(context, n, a):
    def check():
        assert context.w.arm(n) == a, context.w.entry(n)

    app = getattr(context, "app", None)
    app.eventually(check) if app and app.proc.poll() is None else check()


@step(r"the entry of (\w) shows `arm` (\w+)")
def entry_shows(context, n, a):
    arm_is(context, n, a)


@step(r"the entry of (\w) is waiting")
def is_waiting(context, n):
    arm_is(context, n, "waiting")
    app = getattr(context, "app", None)
    if app:  # a refused start also gives `waiting`: none may have been sent (FOC-R47)
        app.wait_until(min(context.event + dt.timedelta(seconds=2.5), app.now() + dt.timedelta(seconds=5)))
        tid = context.w.task_id(n)
        sent = [a for a in context.w.requests("start")
                if tid in a or "--ref=" + tid in a or "Task " + n in a or "--title=Task " + n in a or n in a]
        assert not sent, context.w.requests()
        app.sync()


@step(r"the entry shows `arm` unarmed")
def shows_unarmed(context):
    assert context.w.arm("X") == "unarmed", context.w.entry("X")


@step(r"the entry shows `arm` armed for " + HM + " to " + HM)
def armed_for(context, a, b):
    e = context.w.entry("X")
    assert (e["arm"], e["start"], e["end"]) == ("armed", a, b), e


@step(r"`focus day --json` shows the entry from " + HM + " to " + HM + r" with `arm` (\w+)")
def from_to_arm(context, a, b, arm):
    e = context.w.entry("X")
    assert (e["arm"], e["start"], e["end"]) == (arm, a, b), e


# US-30 AC7 and AC9

@step(r"the Stint stand-in status shows no timer, yet the stand-in runs one that Quadrant does not know of and refuses a second start with exit 2 and the message \"([^\"]+)\"")
def hidden_timer(context, msg):
    context.w.idle()
    script(context, start=[{"kind": "refuse", "exit": 2, "message": msg}])


@step(r"the Stint stand-in status shows a timer running, started by another app, and refuses a second start with exit 2 and the message \"([^\"]+)\"")
def other_refuses(context, msg):
    context.w.other_timer()
    script(context, start=[{"kind": "refuse", "exit": 2, "message": msg}])


@step(r"stderr shows the message \"([^\"]+)\".*")
def shows_msg(context, msg):
    assert msg in context.w.last.err, context.w.last.describe()


@step(r"the command exits 7 and stderr shows the message \"([^\"]+)\"")
def exit7_msg(context, msg):
    assert context.w.last.code == 7 and msg in context.w.last.err, context.w.last.describe()


@step(r"stdout shows the `done.waiting` text")
def waiting_text(context):
    from helpers import pattern_of
    assert re.search(pattern_of("done.waiting"), context.w.last.out), context.w.last.describe()


@step(r"the Stint stand-in receives one start request for (\w)")
def one_start_for(context, n):
    argv = one(context, "start")
    o, rest = opts(argv)
    title = context.w.task(n)["title"]
    assert o.get("--ref") == context.w.task_id(n) or o.get("--title") == title or title in rest, argv


# US-31 moves through `focus plan`

def plan_move(context, a, b):
    if getattr(context, "lazy_timer", None):
        start_lazy(context)
    h = lambda s: int(s[:2]) * 60 + int(s[3:])
    context.w.run("focus plan %s --at %s --length %d" % (context.w.task_id("X"), a, h(b) - h(a)))
    assert context.w.last.code == 0, context.w.last.describe()


@step(r"the entry of X is (?:moved|resized) to " + HM + " to " + HM + " through the core day plan")
def move(context, a, b):
    plan_move(context, a, b)


@step(r"the clock reads " + D + " " + HM + r"\s+and task X is armed on the day from " + HM + " to " + HM)
def clock_armed(context, date, hm, a, b):
    context.w.now = context.w.at(date, hm)
    context.w.plan("X", a, b)
    context.w.ok("start", context.w.task_id("X"))


@step(r"task X is armed on the day from " + HM + " to " + HM)
def x_armed_day(context, a, b):
    context.w.plan("X", a, b)
    context.w.ok("start", context.w.task_id("X"))


@step(r"the Stint stand-in receives no request")
def no_request(context):
    assert not context.w.requests(), context.w.requests()


@step(r"the Stint stand-in receives one start request for X with `--until` at " + HM + " and `--break-until` at " + HM)
def start_x_times(context, u, b):
    one_start_for(context, "X")
    until_brk(context, u, b)


@step(r"the Stint stand-in (?:plays contract v(\d) and )?(?:runs|ran) the timer Quadrant started for task (\w)")
def runs_timer(context, v, n):
    if v:
        context.w.stint["mode"] = "v" + v
    context.scenario.timer_task = n
    ensure(context, n)
    context.lazy_timer = n


@step(r"the Stint stand-in plays contract v(\d), runs the timer Quadrant started for task X, and fails every `?(\w+)`?")
def runs_fails(context, v, verb):
    context.w.stint["mode"] = "v" + v
    ensure(context, "X")
    context.lazy_timer = "X"
    fail = {"kind": "fail", "exit": 1, "message": "retime failed"}
    if verb == "start":
        script(context, start=[{}, fail])
    else:
        script(context, **{verb: [fail]})


@step(r"the Stint stand-in receives one `retime` request with `--until` at " + HM + " and `--break-until` at " + HM)
def retime(context, u, b):
    o, _ = opts(one(context, "retime"))
    at_time(context, o.get("--until"), u)
    at_time(context, o.get("--break-until"), b)


@step(r"the Stint stand-in receives one `retime` request with `--until` at " + HM + " and no `--break-until`")
def retime_nobrk(context, u):
    o, _ = opts(one(context, "retime"))
    at_time(context, o.get("--until"), u)
    assert "--break-until" not in o, o


@step(r"it receives no stop and no start request")
def no_stop_start(context):
    new = new_requests(context)
    assert not [a for a in new if a[0] in ("stop", "start")], new


def notices_name_x(context):
    """COMMANDS 5 (US-31 AC5, AC10): the notice lives in the core list, with no
    CLI output. None is required. One that is printed (stderr or `notices`, never
    the main line) must name X."""
    r, tid = context.w.last, context.w.task_id("X")
    found = [l for l in r.err_lines() if "Stint" in l or "stintRequestFailed" in l]
    try:
        found += [json.dumps(n) for n in json.loads(r.out).get("notices", []) if n.get("kind") == "stintRequestFailed"]
    except (ValueError, AttributeError):
        pass
    for n in found:
        assert tid in n, "a Stint notice does not name X: " + r.describe()
    failed = [e for e in context.w.log_events() if e.get("event") == "stintRequestFailed"]
    assert any(e.get("taskId") == tid for e in failed), "no stintRequestFailed event names X: %s" % failed


@step(r"a notice of kind `stintRequestFailed` names X")
def notice_x(context):
    notices_name_x(context)
    if "AC_US-31_AC5" in context.scenario.effective_tags:
        assert len(context.w.requests("retime")) == 1, context.w.requests()


@step(r"the Stint stand-in status keeps `ends` at " + HM)
def keeps_ends(context, hm):
    st = json.loads(context.w.status_file.read_text())
    at_time(context, st.get("ends"), hm)


@step(r"the Stint stand-in receives one stop request")
def one_stop(context):
    ui = getattr(context, "ui", None)
    if ui is not None and ui.app is not None:  # the app sends it after the action: wait
        ui.until(lambda: context.w.requests("stop"), 8, "no stop request")
    one(context, "stop")


@step(r"the Stint stand-in receives one stop request and then one start request with `--until` at " + HM)
def stop_start(context, u):
    new = new_requests(context)
    assert [a[0] for a in new] == ["stop", "start"], new
    o, _ = opts(new[1])
    at_time(context, o.get("--until"), u)


@step(r"the entry of X shows `arm` missed with a notice that names X")
def missed_notice(context):
    notices_name_x(context)
    arm_is(context, "X", "missed")


@step(r"no further request is sent")
def no_further(context):
    context.w.cli("status")
    assert [a[0] for a in new_requests(context)] == ["stop", "start"], new_requests(context)


@step(r"the entry of task X from " + HM + " to " + HM + " shows `arm` missed and the clock reads " + HM)
def missed_entry(context, a, b, hm):
    context.w.clock("09:05")
    context.w.plan("X", a, b)
    script(context, start=[{"kind": "fail", "exit": 1, "message": "no"}])
    context.w.cli("start", context.w.task_id("X"))
    assert context.w.arm("X") == "missed", "setup: entry not missed"
    context.w.stint["script"] = {}
    context.w.clock(hm)


@step(r"its status now shows no timer")
def now_idle(context):
    context.w.idle()


@step(r"the Stint stand-in ran the timer Quadrant started for task X and its status now shows no timer")
def ran_idle(context):
    ensure(context, "X")
    context.w.run_timer("X", "10:00", "11:00", at="10:00")
    context.w.idle()
    context.setup_requests = len(context.w.requests())


@step(r"after `focus start <id of X>` the entry of X shows `arm` running and the Stint stand-in receives one start request")
def restart(context):
    n = len(context.w.requests("start"))
    context.w.ok("start", context.w.task_id("X"))
    assert context.w.arm("X") == "running"
    assert len(context.w.requests("start")) == n + 1


# US-32

@step(r"the Stint stand-in (?:plays contract v2 and )?runs a timer with `ref` equal to the id of task (\w)")
def ref_timer(context, n):
    ensure(context, n)
    end = context.w.now + dt.timedelta(minutes=30)
    context.w.status_write(state="running", phase="focus", ends=context.w.iso(end), started=context.w.iso(),
                           remaining=1800, ref=context.w.task_id(n), **{"from": "quadrant"})


@step(r"(?:" r"(\w) is on today's day plan|task (\w) is on today's day plan" r")")
def on_today(context, a=None, b=None):
    n = a or b
    keep = context.w.now
    context.w.plan(n, "12:00", "12:30")
    context.w.now = keep


@step(r"`effects` lists the stopped timer")
def eff_stop(context):
    ef = context.w.last.json()["effects"]
    assert [e for e in ef if e["kind"] == "timerStopped"], ef


@step(r"task (\w) is armed on today's day plan and no timer runs")
def armed_idle(context, n):
    context.w.idle()
    context.w.arm_task(n, "12:00", "12:30", at="10:00")


@step(r"`effects` lists the entry of (\w) as disarmed")
def eff_disarm(context, n):
    ef = context.w.last.json()["effects"]
    assert [e for e in ef if e["kind"] == "entryDisarmed" and e["taskId"] == context.w.task_id(n)], ef


@step(r"a classic Pomodoro without a task runs in the Stint stand-in")
def pomodoro(context):
    end = context.w.now + dt.timedelta(minutes=25)
    context.w.status_write(state="running", phase="focus", ends=context.w.iso(end), started=context.w.iso(),
                           remaining=1500, **{"from": "quadrant"})


@step(r"the Stint stand-in receives no stop request")
def no_stop(context):
    if getattr(context, "app", None):
        context.app.alive()
    else:
        assert context.w.last.code == 0, context.w.last.describe()
    assert not context.w.requests("stop"), context.w.requests()


@step(r"the plain output lists the stopped timer and the removed entry, one line each")
def plain_two(context):
    from helpers import pattern_of
    out = context.w.last.out.splitlines()
    assert sum(bool(re.search(pattern_of("effect.timerStopped"), l)) for l in out) == 1, context.w.last.describe()
    assert sum(bool(re.search(pattern_of("done.unplanned"), l) or re.search(pattern_of("effect.entryRemoved"), l))
               for l in out) == 1, context.w.last.describe()


@step(r"task A of the board \"Garden\" is armed on today's day plan")
def garden_armed(context):
    context.w.default_boards()
    add(context, "A", board="Garden")
    context.w.arm_task("A", "12:00", "12:30", at="10:00")


@step(r"`effects` lists the entry of (\w) as disarmed and removed from the day")
def eff_both(context, n):
    ef = context.w.last.json()["effects"]
    kinds = [e["kind"] for e in ef if e["taskId"] == context.w.task_id(n)]
    assert kinds == ["entryDisarmed", "entryRemoved"], ef


@step(r"`focus day` no longer lists (\w)")
def day_gone(context, n):
    r = context.w.cli("day")
    assert r.code == 0 and context.w.task_id(n) not in r.out, r.describe()


@step(r"the board \"Books\" is hidden")
def books_hidden(context):
    context.w.default_boards()
    context.w.add_board("Books")
    context.w.ok("boards", "hide", "Books")


@step(r"the Stint stand-in runs the timer Quadrant started for task A of the shown board \"Errands\"")
def timer_errands(context):
    ensure(context, "A")
    context.w.run_timer("A", "10:00", "11:00")


@step(r"the Stint stand-in plays contract v1 and runs a timer with `from` quadrant and `started` equal to the link record of task A in `day.json`")
def v1_link(context):
    context.w.stint["mode"] = "v1"
    context.w.idle()
    ensure(context, "A")
    context.w.run_timer("A", "10:00", "11:00")


@step(r"the Stint stand-in runs the timer Quadrant started for task A and fails every stop request")
def fail_stop(context):
    ensure(context, "A")
    context.w.run_timer("A", "10:00", "11:00")
    script(context, stop=[{"kind": "fail", "exit": 1, "message": "stop failed"}])


@step(r"the command exits 0 and A is done")
def a_done(context):
    assert context.w.last.code == 0, context.w.last.describe()
    assert context.w.task("A")["state"] == "done"


@step(r"`focus day --json` shows the entry of A marked done with no `arm` state")
def a_marked(context):
    e = context.w.entry("A")
    assert e["state"] == "done" and e.get("arm") in (None, "unarmed"), e


@step(r"A is done and the entry of A is marked done with no `arm` state")
def a_done_marked(context):
    assert context.w.task("A")["state"] == "done"
    a_marked(context)


@step(r"`focus status --json` shows the timer with `taskId` null, a timer without a task")
def no_task_timer(context):
    t = context.w.cli("status", "--json").json()["timer"]
    assert t["state"] == "running" and t["taskId"] is None, t


@step(r"the Stint stand-in runs the timer Quadrant started for task A and fails the first stop request, then accepts")
def first_stop(context):
    ensure(context, "A")
    context.w.run_timer("A", "10:00", "11:00")
    script(context, stop=[{"kind": "fail", "exit": 1, "message": "stop failed"}, {}])


@step(r"I run `focus done <id of A>` and then `focus status --json`, and the Stint status is read once more")
def done_status(context):
    context.w.run("focus done <id of A>")
    assert context.w.last.code == 0, context.w.last.describe()
    context.w.cli("status", "--json")
    context.w.cli("status", "--json")


@step(r"the Stint stand-in receives one more stop request after that status read and no further one")
def one_more(context):
    assert len(context.w.requests("stop")) == 2, context.w.requests()


@step(r"the timer then no longer shows")
def no_longer(context):
    t = context.w.cli("status", "--json").json()["timer"]
    assert t["state"] == "idle", t


@step(r"task A is armed from " + HM + " to " + HM + r" and the Stint stand-in delays its answer to the start request by 2 seconds, so the entry of A shows `arm` requested")
def delayed(context, a, b):
    context.w.idle()
    ensure(context, "A")
    context.w.clock(a)
    context.w.plan("A", a, b)
    script(context, start=[{"delay": 2}])
    context.starting = context.w.spawn(["start", context.w.task_id("A")])
    end = time.monotonic() + 1.8
    while time.monotonic() < end:
        if context.w.requests("start") and context.w.arm("A") == "requested":
            return
        time.sleep(0.05)
    raise AssertionError("the entry never showed requested")


@step(r"I run `(focus (?:disarm|done) <id of A>)` during the delay")
def during(context, cmd):
    context.w.run(cmd)
    assert context.w.last.code == 0, context.w.last.describe()


@step(r"after the Stint stand-in accepts, it receives one stop request")
def after_accept(context):
    context.w.finish(context.starting)
    one(context, "stop")


@step(r"`focus status --json` shows no timer")
def status_idle(context):
    t = context.w.cli("status", "--json").json()["timer"]
    assert t["state"] == "idle", t


# US-34 AC8

@step(r"task A of the board \"Garden\" was on today's day plan, and `focus boards hide Garden` took it off")
def took_off(context):
    context.w.default_boards()
    add(context, "A", board="Garden")
    context.w.plan("A", "12:00", "12:30")
    context.w.ok("boards", "hide", "Garden")


# US-16

@step(r"`focus day` lists \"([^\"]+)\" from " + HM + " to " + HM)
def day_title(context, title, a, b):
    r = context.w.cli("day")
    assert [l for l in r.out.splitlines() if title in l and l.startswith("%s-%s" % (a, b))], r.describe()


@step(r"`focus day` lists the entry from " + HM + " to " + HM)
def day_entry(context, a, b):
    r = context.w.cli("day")
    assert [l for l in r.out.splitlines() if l.startswith("%s-%s" % (a, b)) and " task " in l], r.describe()


# US-50

def day_lines(context, name, date=None):
    r = context.w.cli("day", *(["--date", date] if date else []))
    assert r.code == 0, r.describe()
    return [l for l in r.out.splitlines() if context.w.task_id(name) in l], r


@step(r"`focus day` lists X from " + HM + "(?: to " + HM + ")?")
def day_x(context, a, b=None):
    lines, r = day_lines(context, "X")
    assert len(lines) == 1 and lines[0].startswith(a + "-" + (b or "")), r.describe()


@step(r"`focus day --date " + D + "` lists X from " + HM + "(?: to " + HM + ")?")
def day_x_date(context, date, a, b=None):
    lines, r = day_lines(context, "X", date)
    assert len(lines) == 1 and lines[0].startswith(a + "-" + (b or "")), r.describe()


@step(r"`focus day` lists X once, from " + HM + " to " + HM)
def day_once(context, a, b):
    day_x(context, a, b)


@step(r"`focus day` does not list X")
def day_no_x(context):
    lines, r = day_lines(context, "X")
    assert not lines, r.describe()


@step(r"`focus day --date " + D + "` no longer lists X and `focus day` still lists X from " + HM)
def date_gone(context, date, a):
    lines, r = day_lines(context, "X", date)
    assert not lines, r.describe()
    day_x(context, a)


@step(r"today holds an entry from " + HM + " to " + HM)
def holds_entry(context, a, b):
    add(context, "Y")
    context.w.plan("Y", a, b)


@step(r"task X has no duration and the default block is 30 minutes")
def no_duration(context):
    add(context, "X")


@step(r"the clock reads " + D + " " + HM + " and task X is not on the day")
def not_on_day(context, date, hm):
    context.w.now = context.w.at(date, hm)
    add(context, "X")


@step(r"the clock reads " + D + " " + HM + " and today holds no entry")
def no_entry(context, date, hm):
    context.w.now = context.w.at(date, hm)
    add(context, "X")


@step(r"task X is not on today's day plan")
def x_not_today(context):
    add(context, "X")


@step(r"stderr holds one line that the day plan was reset")
def one_line(context):
    assert len(context.w.last.err_lines()) == 1, context.w.last.describe()


@step(r"task X is on today's day plan and the hash of its board file is noted")
def x_noted(context):
    context.w.plan("X", "12:00", "12:30")
    p = context.w.bpath("Errands")
    context.w.noted = {p: p.read_bytes()}


@step(r"task X is on today's day plan from " + HM + " to " + HM + " and the clock reads " + HM)
def x_day_and_clock(context, a, b, hm):
    # the task keeps the suite's usual title "Task X", which the Then step reads back
    ensure(context, "X")
    context.w.plan("X", a, b)
    context.w.clock(hm)


@step(r"`focus day --json` still lists the entry of X, marked done, with the title X had at completion")
def marked(context):
    e = context.w.entry("X")
    assert e["state"] == "done" and e["title"] == "Task X", e


def event(context, title, a, b, date=None):
    d = date or context.w.today().isoformat()
    context.w.events.append({"title": title, "start": context.w.iso(context.w.at(d, a)),
                             "end": context.w.iso(context.w.at(d, b)), "allDay": False})


@step(r"the clock reads " + D + " " + HM + ", calendar inclusion is on, and the CLI may read the calendar")
def cal_on(context, date, hm):
    context.w.now = context.w.at(date, hm)
    add(context, "X")


@step(r"the calendar source holds an event from " + HM + " to " + HM)
def cal_event(context, a, b):
    event(context, "Meeting", a, b)


@step(r"task X is on the day of " + D + " from " + HM + " to " + HM + r" in time zone ([\w/]+)")
def day_tz(context, date, a, b, tz):
    context.w.tz = tz
    context.w.now = context.w.at(date, "08:00")
    context.w.plan("X", a, b)


@step(r"X is listed from " + HM + " to " + HM)
def x_listed(context, a, b):
    lines = [l for l in context.w.last.out.splitlines() if context.w.task_id("X") in l]
    assert len(lines) == 1 and lines[0].startswith(a + "-" + b), context.w.last.describe()


@step(r"`day.json` holds the quick item \"Lunch\" on " + D)
def lunch_on(context, date):
    context.w.now = context.w.at(date, "08:00")
    context.w.quick_item("Lunch", "12:00", "12:30")


@step(r"\"Lunch\" is not listed")
def lunch_not(context):
    assert context.w.last.code == 0 and "Lunch" not in context.w.last.out, context.w.last.describe()


@step(r"`day.json` no longer holds \"Lunch\"")
def lunch_gone(context):
    assert '"Lunch"' not in json.dumps(context.w.day_file())


@step(r"today holds task Y from " + HM + " to " + HM)
def y_today(context, a, b):
    add(context, "Y")
    context.w.plan("Y", a, b)


@step(r"`focus day` lists both X and Y")
def x_and_y(context):
    r = context.w.cli("day")
    assert context.w.task_id("X") in r.out and context.w.task_id("Y") in r.out, r.describe()


@step(r"the board \"Garden\" is hidden and holds task X")
def garden_x(context):
    context.w.default_boards()
    add(context, "X", board="Garden")
    context.w.ok("boards", "hide", "Garden")


@step(r"`focus day` lists X with the board name \"Garden\"")
def x_garden(context):
    lines, r = day_lines(context, "X")
    assert lines and "Garden" in lines[0], r.describe()


@step(r"task X is on the day of " + D + " from " + HM + " to " + HM + " and on today's day from " + HM + " to " + HM)
def two_days(context, date, a, b, c, d):
    context.w.plan("X", a, b, date=date)
    context.w.plan("X", c, d)


# US-51

@step(r"no program exists at the configured Stint command path")
def no_stint(context):
    context.w.stint_path = str(context.w.bin / "no-such-stint")
    context.w.status_file.unlink(missing_ok=True)  # never installed: no status file either


@step(r"the command exits 7 with the error class `commandMissing` naming the Stint command setting")
def missing_stint(context):
    from helpers import assert_class
    r = context.w.last
    assert r.code == 7, r.describe()
    assert_class(r, "commandMissing")
    assert "stintCommand" in r.err, r.describe()


@step(r"the Stint stand-in gives no answer to a start request within 3 seconds, and its status then shows no timer")
def no_answer(context):
    context.w.idle()
    script(context, start=[{"kind": "silent"}])


@step(r"stderr holds one error line with the class of the failure and the id of X")
def failure_line(context):
    from helpers import json_error
    e = json_error(context.w.last)
    assert e["class"] == "stintNoAnswer" and e["taskId"] == context.w.task_id("X"), e


@step(r"the Stint stand-in refuses a start with exit 1 and the message \"([^\"]+)\" while no timer runs")
def refuse1(context, msg):
    context.w.idle()
    script(context, start=[{"kind": "refuse", "exit": 1, "message": msg}])


@step(r"stderr shows \"([^\"]+)\" unchanged")
def unchanged_msg(context, msg):
    assert msg in context.w.last.err, context.w.last.describe()


@step(r"the Stint stand-in plays contract v2, starts the timer, but its answer is lost")
def lost_v2(context):
    context.w.idle()
    script(context, start=[{"lost": True}])
    context.w.clock("10:05")
    context.w.plan("X", "10:00", "10:30")


@step(r"its status then shows a running timer with `ref` equal to the id of task X")
def lost_ref(context):
    pass  # the stand-in writes this status before the answer is lost


@step(r"the Stint stand-in plays contract v1, starts the timer, but its answer is lost")
def lost_v1(context):
    context.w.stint["mode"] = "v1"
    context.w.idle()
    script(context, start=[{"lost": True, "startedOffset": 3}])
    context.w.clock("10:05")
    context.w.plan("X", "10:00", "10:30")


@step(r"its status then shows a running timer with `from` quadrant and `started` 3 seconds after the request time")
def lost_from(context):
    pass  # the stand-in writes `started` = request time + 3 s


@step(r"the Stint status file carries no contract version and `stint --version` reports contract 2")
def no_field(context):
    context.w.stint["noVersionField"] = True
    context.w.idle()


@step(r"the start request carries `--break-until` and `--ref`")
def carries_both(context):
    o, _ = opts(one(context, "start"))
    assert "--break-until" in o and "--ref" in o, o


@step(r"the Stint status file holds text that is not JSON")
def bad_status(context):
    context.w.status_file.write_text("{ not json")
    # the start request fails and the status stays unreadable
    script(context, start=[{"kind": "fail", "exit": 1, "message": "cannot read the status"}])


@step(r"the timer part says Stint is not installed")
def not_installed(context):
    assert context.w.last.json()["timer"]["state"] == "notInstalled", context.w.last.describe()


@step(r"the backend part is shown as usual")
def backend_part(context):
    j = context.w.last.json()
    assert j["backend"] == "kb" and j["folder"] and str(context.w.root.name) in j["folder"], j


@step(r"the Stint stand-in plays contract v2 and task X has the title \"([^\"]+)\"")
def dash_title(context, title):
    context.w.idle()
    context.w.add_task("X", title=title)


@step(r"the Stint stand-in receives the title only after `--`, as one argument")
def after_dashes(context):
    argv = one(context, "start")
    title = "--until=2030-01-01T00:00+01:00"
    ok = "--" in argv and argv[argv.index("--") + 1:] == [title]
    assert ok, argv


@step(r"the request's `--until` is " + HM)
def req_until(context, hm):
    argv = one(context, "start")
    head = argv[:argv.index("--")] if "--" in argv else [a for a in argv if not a.startswith("--title=")]
    o, _ = stint_standin.parse_args(head[1:])
    at_time(context, o.get("--until"), hm)


# US-54

@step(r"the CLI may read the calendar and the calendar source holds the event \"Dentist\" from " + HM + " to " + HM + " today")
def dentist(context, a, b):
    event(context, "Dentist", a, b)


@step(r"today holds task X from " + HM + " to " + HM + r" and the quick item \"Lunch\" from " + HM + " to " + HM)
def x_and_lunch(context, a, b, c, d):
    context.w.quick_item("Lunch", c, d)
    add(context, "X")
    context.w.plan("X", a, b)


@step(r"the output lists \"Dentist\", X and \"Lunch\" in time order, one block per line, with start and end times")
def ordered(context):
    lines = context.w.last.out.splitlines()
    def idx(s, t):
        hits = [i for i, l in enumerate(lines) if s in l and l.startswith(t)]
        assert len(hits) == 1, context.w.last.describe()
        return hits[0]
    a, b, c = idx("Dentist", "09:00-09:30"), idx("Task X", "10:00-10:30"), idx("Lunch", "12:00-12:30")
    assert a < b < c


@step(r"macOS has not yet determined calendar access for the CLI")
def not_det(context):
    context.w.calendar = "notDetermined"
    add(context, "X")
    context.w.plan("X", "12:00", "12:30")


@step(r"macOS has refused calendar access for the CLI")
def refused(context):
    context.w.calendar = "refused"


@step(r"the command exits 0 and lists the scheduled tasks and quick items")
def lists_day(context):
    r = context.w.last
    assert r.code == 0 and context.w.task_id("X") in r.out, r.describe()


# Latest information wins (owner decision 21 Dec 2026): where the story text and the
# CLI contract (COMMANDS 2.10, texts.json) differ, the step asserts the contract text.
CONTRACT_TEXT = {"open Quadrant to allow the calendar": "day.calendar.notAllowed"}


@step(r"one line says \"([^\"]+)\"")
def one_says(context, text):
    r = context.w.last
    key = CONTRACT_TEXT.get(text)
    want = TEXTS[key] if key else text
    hits = [l for l in (r.out + r.err).splitlines() if want in l]
    assert len(hits) == 1, "expected exactly one line with %r: %s" % (want, r.describe())


@step(r"the calendar source received no access request")
def no_access_request(context):
    """The CLI only reads the status (COMMANDS 2.10, FOC-R61). Observable: it
    exits 0 without waiting, shows no events, reports the calendar as not
    allowed, and logs exactly one permissionRefused event for the run."""
    r = context.w.last
    assert r.code == 0, r.describe()
    added = context.w.refused() - context.w.refused_before
    assert added == 1, "the run added %d permissionRefused events: %s" % (added, context.w.log_events())
    j = context.w.cli("day", "--json")
    assert j.code == 0, j.describe()
    d = j.json()
    assert d["calendar"] == "notAllowed" and d["events"] == [], d


@step(r"task X is armed on today's day plan")
def x_armed(context):
    context.w.arm_task("X", "12:00", "12:30", at="09:00")


@step(r"task X is on today's day plan and not armed")
def x_not_armed(context):
    context.w.plan("X", "12:00", "12:30")


@step(r"the app is closed and the Stint stand-in status shows a focus phase that ends at " + HM + ", with the clock at " + HM)
def status_focus(context, end, hm):
    context.w.clock(hm)
    add(context, "X")
    e = context.w.at(context.w.today().isoformat(), end)
    context.w.status_write(state="running", phase="focus", ends=context.w.iso(e), remaining=1200,
                           started=context.w.iso(), ref=context.w.task_id("X"), **{"from": "quadrant"})


@step(r"the JSON shows the timer in the focus phase with 20 minutes left")
def focus_left(context):
    t = context.w.last.json()["timer"]
    assert t["state"] == "running" and t["phase"] == "focus" and t["remaining"] == 1200, t


@step(r"it shows the backend and its folder, watching or polling, the last 5 events, the count of failed event log appends, and the app and CLI versions")
def status_parts(context):
    j = context.w.last.json()
    assert j["backend"] == "kb" and j["folder"], j
    assert j["watching"] == "appNotRunning", j
    assert isinstance(j["events"], list) and len(j["events"]) <= 5, j
    assert j["failedLogAppends"] == 0 and j["versions"]["cli"] and j["versions"]["app"] is None, j


@step(r"the Stint stand-in runs a timer started by another app")
def another_app(context):
    context.w.other_timer()


@step(r"the board \"Garden\" is hidden, its task X is on today's day plan from " + HM + " to " + HM + ", and the clock reads " + HM)
def hidden_planned(context, a, b, hm):
    context.w.default_boards()
    add(context, "X", board="Garden")
    context.w.ok("boards", "hide", "Garden")
    context.w.clock(hm)
    context.w.plan("X", a, b)


@step(r"the command exits 0 and the Stint stand-in receives one start request for X")
def exit0_start(context):
    assert context.w.last.code == 0, context.w.last.describe()
    one_start_for(context, "X")


@step(r"task X is running in the Stint stand-in")
def x_is_running(context):
    ensure(context, "X")
    context.w.run_timer("X", "10:00", "11:00")


@step(r"I run every command of I2 that acts on the timer")
def every_timer(context):
    w = context.w
    x = w.task_id("X")
    for args in (["start", x], ["plan", x, "--at", "10:00", "--length", "90"], ["status"], ["disarm", x],
                 ["start", x], ["stop"], ["start", x], ["unplan", x], ["plan", x, "--at", "10:00"],
                 ["start", x], ["done", x], ["restore", x], ["boards", "hide", "Errands"]):
        w.cli(*args)


@step(r"the Stint stand-in never receives `pause` or `resume`")
def no_pause(context):
    assert context.w.requests("start"), "no timer request at all"
    assert not [a for a in context.w.requests() if a[0] in ("pause", "resume")], context.w.requests()


@step(r"the clock reads " + D + " " + HM + " and X is on the day from " + HM + " to " + HM)
def clock_and_x(context, date, hm, a, b):
    context.w.now = context.w.at(date, hm)
    plan_unless_there(context, "X", a, b)


@step(r"stderr holds one notice line that the day plan was reset")
def reset_line(context):
    lines = context.w.last.err_lines()
    assert len(lines) == 1 and "reset" in lines[0], context.w.last.describe()


@step(r"`focus day --json` shows the entry of X on " + D + " starting at " + HM)
def starting(context, date, hm):
    e = context.w.entry("X", date)
    assert (e["date"], e["start"]) == (date, hm), e
