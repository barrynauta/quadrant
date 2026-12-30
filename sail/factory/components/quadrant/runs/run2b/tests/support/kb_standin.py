"""KB write stand-in (ARCHITECTURE 5.5, I5), written from the specification.
One JSON request on stdin; writes the real board files of the test KB.
Assumption, since I5 does not say it: a key in `fields` replaces the stored value
(null or [] clears it), an absent key keeps it. A request that carries the whole
task (title, description, notes, links, subtasks) clears an absent due,
duration or quadrant."""
import datetime as dt
import fcntl
import json
import os
import sys
import time

import kbfile as kf


def log(cfg, name, obj):
    with open(os.path.join(cfg["dir"], name), "a") as f:
        f.write(json.dumps(obj) + "\n")


def take(cfg, op):
    """Next scripted outcome for this op; the last one repeats."""
    seq = cfg.get("script", {}).get(op) or cfg.get("script", {}).get("*")
    if not seq:
        return {}
    path = os.path.join(cfg["dir"], "count-" + op)
    n = int(open(path).read()) if os.path.exists(path) else 0
    with open(path, "w") as f:
        f.write(str(n + 1))
    return seq[min(n, len(seq) - 1)]


def fail(code, cls, extra=None):
    if extra:
        print(json.dumps(dict({"version": 1, "ok": False}, **extra)))
    sys.stderr.write(cls + "\n")
    sys.exit(code)


def board_path(cfg, board, done=False):
    return os.path.join(cfg["kb"], board + ("-done.md" if done else ".md"))


def boards(cfg):
    out = []
    for f in sorted(os.listdir(cfg["kb"])):
        if f.endswith(".md") and not f.endswith("-done.md"):
            out.append(f[:-3])
    return out


def locate(cfg, tid, prefer=None):
    order = ([prefer] if prefer else []) + [b for b in boards(cfg) if b != prefer]
    for done in (False, True):
        for b in order:
            p = board_path(cfg, b, done)
            if os.path.exists(p):
                lines = kf.read_lines(p)
                hit = kf.find(lines, tid)
                if hit:
                    return b, done, p, lines, hit
    return None


def reply(task, blk, gate="unchanged"):
    print(json.dumps({"version": 1, "ok": True, "gate": gate, "task": task,
                      "block": "".join(kf.body(l) + "\n" for l in blk)}))


def eol_of(lines):
    return "\r\n" if lines and lines[0].endswith("\r\n") else "\n"


def main(config):
    cfg = json.load(open(config))
    raw = sys.stdin.read()
    req = json.loads(raw)
    op = req.get("op")
    log(cfg, "kb-requests.jsonl", dict(req, argv=sys.argv[1:]))
    with open(os.path.join(cfg["dir"], "kb.pid"), "w") as f:
        f.write(str(os.getpid()))
    out = take(cfg, op)
    if out.get("delay"):
        time.sleep(out["delay"])
    if out.get("stderr"):
        sys.stderr.write(out["stderr"] + "\n")
    if out.get("exit") in (5, 6) and req.get("expect"):
        hit = locate(cfg, req.get("id"), req.get("board"))
        if hit and kf.block_hash(hit[3][hit[4][0]:hit[4][1]]) != req["expect"]:
            fail(3, "conflict", {"hash": kf.block_hash(hit[3][hit[4][0]:hit[4][1]])})
    if out.get("exit"):
        fail(out["exit"], out.get("class", "writeFailed"))
    if out.get("noWrite"):
        task = {"id": req.get("id"), "title": (req.get("fields") or {}).get("title"),
                "description": [], "due": None, "durationMinutes": None, "quadrant": None,
                "state": "open", "added": cfg["now"][:10], "completedAt": None,
                "board": req.get("board"), "notes": [], "links": [], "subtasks": [],
                "hash": "0" * 64}
        reply(task, ["- [ ] %s <!-- id:%s -->\n" % (task["title"], task["id"])])
        return
    with open(os.path.join(cfg["dir"], "kb.lock"), "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        run(cfg, req, out)


def run(cfg, req, out):
    op, tid, board = req.get("op"), req.get("id"), req.get("board")
    fields = dict(req.get("fields") or {})
    now = cfg["now"]
    gate = "unchanged"
    if out.get("redact"):
        fields["title"], gate = out["redact"], "changed"

    if op == "assignIds":
        p = board_path(cfg, board)
        if not os.path.exists(p):
            fail(2, "boardNotFound")
        for path in (p, board_path(cfg, board, True)):
            if not os.path.exists(path):
                continue
            lines, changed = kf.read_lines(path), False
            for a, _ in kf.blocks(lines):
                state, _, tokens, i = kf.split_line(lines[a])
                end = lines[a][len(kf.body(lines[a])):]
                line = kf.body(lines[a])
                if state == "done" and not any(t.startswith("(done ") for t in tokens):
                    when = dt.datetime.fromisoformat(fields.get("completedAt") or now)
                    tok = "(done %s)" % when.isoformat(timespec="minutes")
                    mark = kf.ID_MARK.search(line)
                    line = (line[: mark.start()] + " " + tok + line[mark.start():]) if mark else line + " " + tok
                    changed = True
                if not i:
                    line += " <!-- id:%s -->" % kf.new_id()
                    changed = True
                lines[a] = line + end
            if changed:
                kf.write_atomic(path, lines)
        print(json.dumps({"version": 1, "ok": True, "gate": "unchanged", "task": None, "block": ""}))
        return

    found = locate(cfg, tid, board)
    if op == "add":
        if found:
            b, _, _, lines, (a, z) = found
            reply(kf.parse_block(lines[a:z], b), lines[a:z])
            return
        if not os.path.exists(board_path(cfg, board)):
            fail(2, "boardNotFound")
        fields.setdefault("added", now[:10])
        state = (fields.get("state") or "open").replace("-", "_")
        blk = ["- [%s] x <!-- id:%s -->\n" % (kf.MARKS[state], tid)]
        blk = kf.apply_fields(blk, fields)
        kf.append_block(board_path(cfg, board), blk)
        reply(kf.parse_block(blk, board), blk, gate)
        return

    if not found:
        fail(2, "notFound")
    b, done, path, lines, (a, z) = found
    blk = lines[a:z]
    current = kf.block_hash(blk)
    target = req.get("toBoard")
    if op == "move" and b == target and not done:
        reply(kf.parse_block(blk, b), blk)
        return
    if req.get("expect") and req["expect"] != current:
        fail(3, "conflict", {"hash": current})
    eol = eol_of(lines)

    if op == "move":
        there = kf.read_lines(board_path(cfg, target)) if os.path.exists(board_path(cfg, target)) else []
        held = kf.find(there, tid)
        if held and b != target:  # AD-06: the target has it, drop the source copy only
            if kf.block_hash(blk) != kf.block_hash(there[held[0]:held[1]]):
                # The source changed outside after the target was written (FOC-R30,
                # FOC-R75): the outside change wins, it is never dropped.
                new = kf.apply_fields(blk, fields, eol) if fields else blk
                there[held[0]:held[1]] = [kf.body(l) + "\n" for l in new]
                kf.write_atomic(board_path(cfg, target), there)
                del lines[a:z]
                kf.write_atomic(path, lines)
                reply(kf.parse_block(new, target), new, gate)
                return
            del lines[a:z]
            kf.write_atomic(path, lines)
            reply(kf.parse_block(there[held[0]:held[1]], target), there[held[0]:held[1]])
            return
        new = kf.apply_fields(blk, fields, eol) if fields else blk
        if not os.path.exists(board_path(cfg, target)):
            fail(2, "boardNotFound")
        kf.append_block(board_path(cfg, target), new)
        if out.get("crash"):
            fail(5, "writeFailed")
        del lines[a:z]
        kf.write_atomic(path, lines)
        reply(kf.parse_block(new, target), new, gate)
        return

    if op == "restore":
        fields.pop("completedAt", None)
        state = (fields.get("state") or "open").replace("-", "_")
        state = "open" if state == "done" else state
        new = kf.apply_fields(blk, dict(fields, state=state), eol)
        if done:
            kf.append_block(board_path(cfg, b), new)
            if out.get("crash"):
                fail(5, "writeFailed")
            del lines[a:z]
        else:
            lines[a:z] = new
        kf.write_atomic(path, lines)
        reply(kf.parse_block(new, b), new)
        return

    if op == "complete" or fields.get("state") == "done":
        if kf.split_line(blk[0])[0] == "done":
            reply(kf.parse_block(blk, b), blk)
            return
        fields["state"] = "done"
        fields.setdefault("completedAt", now)
        if not fields["completedAt"]:
            fields["completedAt"] = now
        new = kf.apply_fields(blk, fields, eol)
        if cfg.get("archiveOnComplete") and not done:
            dp = board_path(cfg, b, True)
            if os.path.exists(dp):
                raw_done = open(dp, "rb").read()
                try:
                    raw_done.decode("utf-8")
                except UnicodeDecodeError:
                    fail(5, "unreadable")  # I3: invalid UTF-8 is unreadable, never rewritten
                if raw_done.startswith(b"\xef\xbb\xbf"):
                    fail(5, "unreadable")
                dl = kf.read_lines(dp)
                again = kf.find(dl, tid)
                if again and cfg.get("keepDoneCopy"):  # FD13: the done copy wins (AD-06)
                    del lines[a:z]
                    kf.write_atomic(path, lines)
                    reply(kf.parse_block(dl[again[0]:again[1]], b), dl[again[0]:again[1]])
                    return
                if again:  # a first try wrote the done file and stopped: one copy only
                    del dl[again[0]:again[1]]
                    kf.write_atomic(dp, dl)
            kf.append_block(dp, new)
            if out.get("crash"):
                fail(5, "writeFailed")
            del lines[a:z]
        else:
            lines[a:z] = new
        kf.write_atomic(path, lines)
        reply(kf.parse_block(new, b), new, gate)
        return

    # A request that carries the whole task may omit cleared values.
    if all(k in fields for k in ("title", "description", "notes", "links", "subtasks")):
        for k in ("due", "durationMinutes", "quadrant"):
            fields.setdefault(k, None)
    new = kf.apply_fields(blk, fields, eol)
    lines[a:z] = new
    kf.write_atomic(path, lines)
    reply(kf.parse_block(new, b), new, gate)
