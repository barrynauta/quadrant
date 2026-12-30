"""Helpers shared by the step modules."""
import json
import re

import kbfile as kf
import world as W

T = W.TEXTS


def pattern_of(key):
    parts = re.split(r"\{\w+\}", T[key])
    return ".*".join(re.escape(p) for p in parts)


CLASS_KEYS = {
    "notConfigured": ["error.notConfigured"], "folderGone": ["error.folderGone"],
    "commandMissing": ["error.commandMissing.kb", "error.commandMissing.kbNotTrusted",
                       "error.commandMissing.stint", "error.commandMissing.stintNotTrusted"],
    "restoreWindowPassed": ["error.restoreWindowPassed"], "timedOut": ["error.timedOut"],
    "busy": ["error.busy", "error.busyState"], "newerVersion": ["error.newerVersion"],
    "unreadable": ["error.unreadable"], "notDownloaded": ["error.notDownloaded"],
    "boardsListUnreadable": ["error.boardsListUnreadable"], "quarantined": ["error.quarantined"],
    "writeFailed": ["error.writeFailed"],
}


def assert_class(r, cls):
    lines = r.err_lines()
    for l in lines:
        if l.startswith("{"):
            if json.loads(l).get("error", {}).get("class") == cls:
                return
        elif any(re.search(pattern_of(k), l) for k in CLASS_KEYS[cls]):
            return
    raise AssertionError("no error of class %s on stderr %s" % (cls, r.describe()))


def json_error(r):
    lines = [json.loads(l) for l in r.err_lines() if l.startswith("{")]
    errs = [l for l in lines if "error" in l]
    assert len(errs) == 1 and errs[0].get("schema") == 1, "no single JSON error line " + r.describe()
    return errs[0]["error"]


def start_lazy(context, a="10:00", b="11:00"):
    n = context.lazy_timer
    context.lazy_timer = None
    keep = context.w.now
    es = context.w.entries(n)
    if es:
        a, b = es[0]["start"], es[0]["end"]
    if not (a <= context.w.now.strftime("%H:%M") < b):
        context.w.clock(a)
    if not es:
        context.w.plan(n, a, b)
    context.w.ok("start", context.w.task_id(n))
    assert context.w.requests("start"), "setup: no start request"
    context.w.now = keep
    context.setup_requests = len(context.w.requests())


COMMANDS = ["boards", "boards show", "boards hide", "matrix", "home", "list", "show", "add", "edit", "move",
            "state", "done", "restore", "due", "completed", "day", "plan", "unplan", "start", "stop",
            "disarm", "status", "backend", "backend set", "log"]


def retitle(context, name, title):
    w = context.w
    tid = w.task_id(name)
    for p in w.kb.glob("*.md"):
        lines = kf.read_lines(str(p))
        hit = kf.find(lines, tid)
        if hit:
            a = hit[0]
            blk = lines[a:hit[1]]
            lines[a:hit[1]] = kf.apply_fields(blk, {"title": title})
            p.write_bytes("".join(lines).encode())
            return
    raise AssertionError("no task " + name)


def set_arm(context, name, arm):
    data = context.w.day_file()
    tid = context.w.task_id(name)

    def walk(node):
        if isinstance(node, list):
            return any(walk(x) for x in node)
        if isinstance(node, dict):
            if node.get("taskId") == tid and "arm" in node:
                node["arm"] = arm
                return True
            return any(walk(v) for v in node.values())
        return False

    assert walk(data), "setup: no entry of %s with an arm field in day.json" % name
    (context.w.state / "day.json").write_text(json.dumps(data))
