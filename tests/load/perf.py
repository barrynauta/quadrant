"""The full fixture of ARCHITECTURE section 7 and the timing of the CLI (Q1, AD-43).

Seeded, invented data. 10 boards of 500 tasks and one done file of 20,000 tasks.
The results go to reports/load-timings.json; run.sh merges them into load.json.
"""
import datetime as dt
import json
import math
import random
import subprocess
import time
from pathlib import Path

import world as W

REPORT = Path(__file__).resolve().parents[1] / "reports" / "load-timings.json"
BOARDS = ["Board%02d" % i for i in range(1, 11)]
RUNS = 20
LIMIT = 0.5
KEYS = ["#urgent", "#important", "#followup", "#low", None]


def ident(n):
    return "%010d" % n


def build(w):
    rnd = random.Random(20261221)
    today = dt.date(2026, 12, 21)
    n = 0
    for b in BOARDS:
        lines = ["## Heading of %s" % b]
        for i in range(500):
            n += 1
            key = KEYS[i % 5]
            line = "- [%s] Task %d of %s" % ("~" if i % 17 == 0 else " ", i, b)
            if key:
                line += " " + key
            if i % 3 == 0:
                line += " (due %s)" % (today + dt.timedelta(days=rnd.randint(-30, 180)))
            if i % 7 == 0:
                line += " (dur %dm)" % rnd.choice((15, 30, 45, 90))
            line += " (added 2026-11-%02d) <!-- id:%s -->" % (1 + i % 28, ident(n))
            lines.append(line)
            if i % 4 == 0:
                lines += ["  A line of description.", "  - [ ] A subtask", "  note: A note."]
            if i % 100 == 99:
                lines.append("A line no program knows.")
        w.add_board(b, lines)
    done = []
    for i in range(20000):
        day = today - dt.timedelta(days=i // 60)
        done.append("- [x] Finished %d #low (added 2025-01-01) (done %d %s %d) <!-- id:%s -->"
                    % (i, day.day, day.strftime("%b"), day.year, ident(100000 + i)))
    w.bpath(BOARDS[0], True).write_text("".join(l + "\n" for l in done))


def p95(times):
    s = sorted(times)
    return s[math.ceil(0.95 * len(s)) - 1]


def timed(w, name, args, results):
    r = w.raw(args, timeout=60)
    results.setdefault(name, {"seconds": [], "failures": []})
    results[name]["seconds"].append(round(r.seconds, 4))
    if r.code != 0:
        results[name]["failures"].append(r.describe())
    return r


def standin_start_cost(w):
    """Median time the Python stand-in needs just to start: it is part of each KB write."""
    times = []
    for _ in range(RUNS):
        start = time.monotonic()
        subprocess.run([w.kbw_path, "--version"], input=b"", capture_output=True, env=w.env(), timeout=10)
        times.append(time.monotonic() - start)
    return round(sorted(times)[RUNS // 2], 4)


def throughput(results):
    """Sequential commands per second, from the timed commands only (no setup)."""
    times = [t for k, v in results.items() if not k.startswith("_") for t in v["seconds"]]
    return {"commands": len(times), "commandsPerSecond": round(len(times) / sum(times), 2)}


def reads(w):
    results = {}
    for _ in range(RUNS):
        for name, args in (("boards", ["boards"]), ("matrix", ["matrix"]), ("home", ["home"]),
                           ("list", ["list"]), ("show", ["show", ident(1234)]), ("completed", ["completed"]),
                           ("day", ["day"]), ("status", ["status"]), ("log", ["log"]), ("backend", ["backend"])):
            timed(w, name, args, results)
    results["_throughput"] = throughput(results)
    return results


def writes(w):
    results = {}
    w.idle()
    for i in range(RUNS):
        tid = ident(900000 + i)
        later = "%02d:%02d" % (13 + i // 4, 15 * (i % 4))
        current = ident(2 + i)  # planned in the running slot, for start and stop
        timed(w, "add", ["add", "Load %d" % i, "--id", tid, "--board", BOARDS[1]], results)
        timed(w, "edit", ["edit", tid, "--title", "Load %d edited" % i], results)
        timed(w, "move", ["move", tid, "--quadrant", "urgent"], results)
        timed(w, "state", ["state", tid, "in-progress"], results)
        timed(w, "due", ["due", tid, "tomorrow"], results)
        timed(w, "plan", ["plan", tid, "--at", later, "--length", "15"], results)
        timed(w, "start (arm)", ["start", tid], results)
        timed(w, "disarm", ["disarm", tid], results)
        timed(w, "unplan", ["unplan", tid], results)
        w.ok("plan", current, "--at", "10:00", "--length", "60")
        w.idle()
        timed(w, "start (timer)", ["start", current], results)
        timed(w, "stop", ["stop"], results)
        w.idle()
        w.ok("unplan", current)
        timed(w, "done", ["done", tid], results)
        timed(w, "restore", ["restore", tid], results)
        timed(w, "boards hide", ["boards", "hide", BOARDS[9]], results)
        timed(w, "boards show", ["boards", "show", BOARDS[9]], results)
        timed(w, "backend set", ["backend", "set", "kb", str(w.kb)], results)
        w.settings_put(stintCommand=w.stint_path)
    results["_throughput"] = throughput(results)
    return results


def report(section, results, extra=None):
    data = json.loads(REPORT.read_text()) if REPORT.exists() else {}
    rows = {}
    for name, v in results.items():
        if name.startswith("_"):
            rows[name] = v
            continue
        s = v["seconds"]
        rows[name] = {"runs": len(s), "p95": p95(s), "median": sorted(s)[len(s) // 2], "max": max(s),
                      "failures": len(v["failures"]), "seconds": s}
    data[section] = dict(limitSeconds=LIMIT, commands=rows, **(extra or {}))
    REPORT.parent.mkdir(exist_ok=True)
    REPORT.write_text(json.dumps(data, indent=2) + "\n")
    return rows


def check(results):
    bad = []
    for name, v in results.items():
        if name.startswith("_"):
            continue
        if v["failures"]:
            bad.append("%s failed: %s" % (name, v["failures"][0]))
        elif p95(v["seconds"]) >= LIMIT:
            bad.append("%s p95 %.3f s" % (name, p95(v["seconds"])))
    if results["_throughput"]["commandsPerSecond"] < 2:
        bad.append("throughput %s commands per second" % results["_throughput"]["commandsPerSecond"])
    assert not bad, "; ".join(bad)
