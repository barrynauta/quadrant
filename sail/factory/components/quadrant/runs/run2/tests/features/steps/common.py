"""Running commands, exit codes, errors, files."""
import datetime as dt
import hashlib
import json
import re

from behave import step, use_step_matcher

import world as W
from helpers import assert_class, pattern_of

use_step_matcher("re")

T = W.TEXTS


def exit_is(context, n):
    r = context.w.last
    assert r.code == int(n), "expected exit %s %s" % (n, r.describe())
    tags = context.scenario.effective_tags
    if "AC_US-16_AC8" in tags or "AC_US-16_AC9" in tags:  # the one error format (FD1)
        assert r.out == "" and len(r.err_lines()) == 1 and r.err.startswith("focus: "), r.describe()
    if "AC_US-39_AC13" in tags:
        assert not context.w.board_changes(), context.w.board_changes()
    return r


@step(r"I run `(focus[^`]*)`")
def run_cmd(context, cmd):
    # "the Stint stand-in runs the timer Quadrant started": start it just before the When.
    if getattr(context, "lazy_timer", None):
        from helpers import start_lazy
        start_lazy(context)
    if getattr(context, "release", None):  # the helper that releases state.lock
        context.release.start()
    env = getattr(context, "tty_env", None)
    if env is None:
        context.w.run(cmd)
    else:  # "stdout is a terminal"
        import shlex
        context.w.run_tty(shlex.split(context.w.expand(cmd))[1:], env=env)


@step(r"the command exits (\d+)")
def exits(context, n):
    exit_is(context, n)


@step(r"the command exits (\d+) with one line on stderr")
def exits_one_line(context, n):
    r = exit_is(context, n)
    assert len(r.err_lines()) == 1, "expected one stderr line " + r.describe()


FIELD_WORDS = {"duration": "duration", "title": "title", "links": "link", "notes": "note",
               "quadrant": "quadrant", "subtasks": "subtask"}


@step(r"the command exits (\d+) with an error that names the field (\w+)")
def exits_field(context, n, field):
    r = exit_is(context, n)
    assert FIELD_WORDS.get(field, field) in r.err.lower(), "error does not name %s %s" % (field, r.describe())


@step(r"the command exits (\d+) with an error that names `boards.json`")
def exits_boardsjson(context, n):
    r = exit_is(context, n)
    assert "boards.json" in r.err, r.describe()


@step(r"the command exits (\d+) with (?:the|an) error class `(\w+)`")
def exits_class(context, n, cls):
    assert_class(exit_is(context, n), cls)


@step(r"the command exits (\d+) with a message that says to plan it first")
def exits_plan_first(context, n):
    r = exit_is(context, n)
    assert "Plan it first" in r.err, r.describe()


@step(r"the command exits (\d+) with a message that names the board \"([^\"]+)\"")
def exits_names_board(context, n, board):
    r = exit_is(context, n)
    assert board in r.err, r.describe()
    if "AC_US-42_AC8" in context.scenario.effective_tags:
        assert re.search(pattern_of("error.boardGone"), r.err), r.describe()


@step(r"stdout is empty")
def stdout_empty(context):
    assert context.w.last.out == "", context.w.last.describe()


@step(r"stderr holds one line")
def stderr_one(context):
    r = context.w.last
    assert len(r.err_lines()) == 1, "expected one stderr line " + r.describe()


@step(r"the board file is unchanged")
def board_unchanged(context):
    assert not context.w.board_changes(), "board files changed: %s %s" % (
        context.w.board_changes(), context.w.last.describe())


@step(r"no board file changes")
def no_board_change(context):
    board_unchanged(context)


@step(r"(?:" r"no file changes|no board file and no done file changes" r")")
def no_file_change(context):
    board_unchanged(context)


@step(r"the board file is unchanged by the second run")
def unchanged_second(context):
    board_unchanged(context)


@step(r"the board file of A is unchanged")
def a_unchanged(context):
    board_unchanged(context)


@step(r"`settings.json` is unchanged")
def settings_unchanged(context):
    ch = context.w.changed(lambda p: p.name == "settings.json")
    assert not ch, "settings.json changed " + context.w.last.describe()


@step(r"(?:" r"`day.json` is unchanged|`day.json` is byte for byte as before" r")")
def day_unchanged(context):
    ch = context.w.changed(lambda p: p.name == "day.json")
    assert not ch, "day.json changed " + context.w.last.describe()


@step(r"(?:" r"the hash of (?:the file|its file) is noted|the hash of every (?:KB file|board file|file of the test KB) is noted.*" r")")
def note_hashes(context):
    context.w.ready()
    context.w.noted = {p: p.read_bytes() for p in context.w.kb.rglob("*") if p.is_file()}


def assert_noted(context, path=None):
    for p, data in context.w.noted.items():
        if path is None or p == path:
            assert p.exists() and p.read_bytes() == data, "file changed: %s" % p.name


@step(r"(?:" r"every KB file has the same hash as before|every board file has the same hash as before"
      r"|every board file keeps its hash|every file of the test KB keeps its hash" r")")
def all_noted(context):
    assert context.w.noted, "no hashes were noted"
    assert_noted(context)


@step(r"the file of \"([^\"]+)\" has the same hash as before")
def one_noted(context, board):
    assert_noted(context, context.w.bpath(board))


@step(r"(?:" r"the file has the same hash as before|the board file has the same hash as before" r")")
def x_noted(context):
    assert_noted(context)


# the clock

DATE = r"(\d{4}-\d\d-\d\d)"
HM = r"(\d\d:\d\d)"


def set_clock(context, date, hm, tz=None):
    if tz:
        context.w.tz = tz
    context.w.now = context.w.at(date, hm)


@step(r"the clock reads " + DATE + " " + HM + r"(?: in time zone ([\w/]+))?")
def clock_full(context, date, hm, tz=None):
    set_clock(context, date, hm, tz)


@step(r"the clock reads " + HM)
def clock_hm(context, hm):
    context.w.clock(hm)


@step(r"the time zone is ([\w/]+) and the clock reads " + DATE + " " + HM)
def tz_clock(context, tz, date, hm):
    set_clock(context, date, hm, tz)


@step(r"the time zone of the Mac is changed to ([\w/]+)(?:, where the local time is .*)?")
def tz_change(context, tz):
    # The instant stays; only the zone of the next command changes.
    context.w.tz = tz


@step(r"the clock reads " + DATE + " " + HM + r", which is \S+, [\d.]+ hours later")
def clock_later(context, date, hm):
    set_clock(context, date, hm)
