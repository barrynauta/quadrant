import json
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "support"))
import world as W  # noqa: E402


def _probe_world(boards=("Errands", "Garden")):
    w = W.World()
    for b in boards:
        w.add_board(b)
    return w


def before_all(context):
    if context.config.dry_run:
        return
    # 1. The test seams of decision E1 must be active. HOME is a temporary folder
    #    too, so a build that ignores them cannot reach the real state folder.
    ok = False
    for i in range(5):
        W.BOARDS_FORMAT["index"] = i
        order = ["Garden", "Errands", "Attic"]  # a keyed object that loses the order fails
        w = _probe_world(order)
        try:
            r = w.raw(["backend", "set", "kb", str(w.kb), "--write-command", w.kbw_path])
            if r.code == 0 and not (w.state / "settings.json").exists():
                raise RuntimeError("APP_CLI ignores QUADRANT_STATE_DIR (a release build?). "
                                   "The suite needs a build with the test seams of decision E1.")
            if r.code == 0:
                b = w.raw(["boards", "--json"])
                try:
                    got = [x["id"] for x in json.loads(b.out)["boards"] if x.get("health") == "ok"]
                except (ValueError, KeyError):
                    got = []
                ok = got == order
        finally:
            w.close()
        if ok:
            break
    if not ok:
        W.BOARDS_FORMAT["index"] = 0
        print("WARNING: no candidate boards.json shape was accepted; using the first", file=sys.stderr)
    # 2. The calendar fixture shape.
    for i in range(4):
        W.CALENDAR_FORMAT["index"] = i
        w = _probe_world()
        try:
            w.events = [{"title": "Probe", "start": "2026-12-21T11:00:00+01:00",
                         "end": "2026-12-21T11:30:00+01:00", "allDay": False}]
            w.ready()
            r = w.raw(["day", "--json"])
            found = [e for e in json.loads(r.out).get("events", []) if e.get("title") == "Probe"
                     and e.get("start") == "11:00"]
        except (AssertionError, ValueError):
            found = []
        finally:
            w.close()
        if found:
            break
    else:
        W.CALENDAR_FORMAT["index"] = 0


# What the CLI must send to the KB write command (I5), where the stand-in's own
# writing would otherwise decide the outcome.
REQUESTS = {
    "AC_US-45_AC1": ("update", {"title": "New title"}),
    "AC_US-45_AC3": ("update", {"due": "2027-01-05"}),
    "AC_US-45_AC4": ("update", {"notes": "call first"}),
    "AC_US-45_AC8": ("update", {"title": "New title"}),
    "AC_US-45_AC13": ("update", {"title": "New title"}),
    "AC_US-39_AC1": ("add", {"title": "Book the train"}),
    "AC_US-39_AC2": ("add", {"title": "Book the train", "quadrant": "#important", "due": "2026-12-22",
                             "durationMinutes": 45, "description": ["Leave before nine"], "notes": "window seat",
                             "links": ["https://example.org/trains"], "subtasks": ["Compare prices"]}),
    "AC_US-39_AC7": ("add", {"title": "Read chapter (due 2026-01-01)", "due": None}),
}


def before_scenario(context, scenario):
    context.w = W.World()
    context.title = None
    for tag in scenario.effective_tags:
        if tag in REQUESTS:
            context.w.expect_request = REQUESTS[tag]


def after_scenario(context, scenario):
    app = getattr(context, "app", None)
    if app:
        app.stop()
    w = getattr(context, "w", None)
    if w:
        w.close()


def after_step(context, step):
    """The JSON report keeps no traceback for a step that raised: write it beside the reports."""
    error = getattr(step, "exception", None)
    if error is not None and not isinstance(error, AssertionError):
        import traceback
        report = Path("reports") / "errors.txt"
        report.parent.mkdir(exist_ok=True)
        with open(report, "a") as f:
            f.write("== %s: %s\n" % (context.scenario.name, step.name))
            f.write("".join(traceback.format_exception(type(error), error, error.__traceback__)))
