"""One World per scenario: its own folders, clock and stand-ins."""
import datetime as dt
import json
import os
import pty
import re
import select
import shlex
import shutil
import stat
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from zoneinfo import ZoneInfo

import kbfile as kf

SUPPORT = Path(__file__).resolve().parent
ROOT = SUPPORT.parent
TEXTS = json.load(open(SUPPORT / "texts.json"))
BOARDS_FORMAT = {"index": 0}
CALENDAR_FORMAT = {"index": 0}
SETTING_NAMES = {
    "defaultblock": ["defaultBlock", "defaultBlockMinutes"],
    "threshold": ["shortTaskThreshold", "shortTaskThresholdMinutes", "shortTaskMinutes"],
    "break length": ["breakLength", "breakLengthMinutes", "breakMinutes"],
    "restore": ["restoreWindow", "restoreWindowHours"],
    "kb write time": ["kbWriteTimeout", "kbWriteTimeoutSeconds", "kbWriteTimeLimit", "kbWriteTimeLimitSeconds",
                      "kbWriteCommandTimeout"],
}
NAMED_IDS = {n: n.lower() * 10 for n in "ABCDEFGSTXYZ"}


def cli_path():
    p = os.environ.get("APP_CLI")
    if not p:
        raise RuntimeError("APP_CLI is not set")
    path = Path(p)
    if not path.is_absolute():
        base = ROOT.parent if str(path).startswith("work/") else ROOT
        path = (base / path).resolve()
    if not path.exists():
        raise RuntimeError("APP_CLI does not exist: %s" % path)
    return str(path)


def boards_json(boards):
    """Candidate shapes of boards.json; the specs do not fix one (see COVERAGE.md)."""
    items = [{"id": b, "key": b, "title": b, "name": b, "file": b + ".md", "path": b + ".md"} for b in boards]
    shapes = [
        {"boards": items},
        items,
        {i["id"]: {"title": i["title"], "file": i["file"]} for i in items},
        {"boards": {i["id"]: {"title": i["title"], "file": i["file"]} for i in items}},
        {i["id"]: i["file"] for i in items},
    ]
    return json.dumps(shapes[BOARDS_FORMAT["index"]], indent=2) + "\n"


def calendar_json(events):
    day = lambda e, k: e[k]
    shapes = [
        events,
        {"events": events},
        [dict(e, start=e["start"][:16], end=e["end"][:16]) for e in events],
        [dict(e, date=e["start"][:10], start=e["start"][11:16], end=e["end"][11:16]) for e in events],
    ]
    return json.dumps(shapes[CALENDAR_FORMAT["index"]])


def trusted_base():
    """A temporary base whose parents others cannot write (trust check, 6.5)."""
    base = Path(tempfile.gettempdir()).resolve()
    if any(p.stat().st_mode & stat.S_IWOTH for p in [base, *base.parents]):
        base = ROOT / ".scratch"
        base.mkdir(exist_ok=True)
    return base


class Result:
    def __init__(self, args, code, out, err, seconds):
        self.args, self.code, self.out, self.err, self.seconds = args, code, out, err, seconds

    def json(self):
        try:
            return json.loads(self.out)
        except ValueError:
            raise AssertionError("stdout is not one JSON object: %r %s" % (self.out[:400], self.describe()))

    def err_lines(self):
        return [l for l in self.err.splitlines() if l.strip()]

    def json_err(self):
        out = []
        for l in self.err_lines():
            try:
                out.append(json.loads(l))
            except ValueError:
                raise AssertionError("stderr line is not JSON: %r" % l)
        return out

    def describe(self):
        return "[focus %s -> exit %s; stdout %r; stderr %r]" % (
            " ".join(self.args), self.code, self.out[:600], self.err[:600])


class World:
    def __init__(self, start_stint=True):
        self.root = Path(tempfile.mkdtemp(prefix="qf-", dir=trusted_base()))
        self.kb = self.root / "kb"
        self.state = self.root / "state"
        self.home = self.root / "home"
        self.bin = self.root / "bin"
        self.sd = self.root / "standin"
        for d in (self.kb, self.home, self.bin, self.sd):
            d.mkdir(mode=0o700)
        self.tz = "Europe/Brussels"
        self.now = self.at("2026-12-21", "10:00")
        self.boards = []
        self.extra_env = {}
        self.configured = False
        self.no_backend = False
        self.calendar = "events"
        self.events = []
        self.stint = {"mode": "v2", "script": {}, "noVersionField": False}
        self.kbcfg = {"script": {}}
        self.stint_path = str(self.bin / "stint")
        self.kbw_path = str(self.bin / "kb-write")
        self.status_file = self.root / "stint" / "status.json"
        self.status_file.parent.mkdir()
        self.status_file.write_text(json.dumps({"state": "idle", "updated": self.iso()}))
        self.names = {}
        self.current = None
        self.last = None
        self.results = []
        self.before = {}
        self.noted = {}
        self.cleanups = []
        self.procs = []
        self.expect_request = None
        self.app_clock = None  # (start, wall epoch) while Quadrant.app runs (support/apprun.py)
        self.H = None
        self.pending_fields = {}
        self._wrapper(self.kbw_path, "kb_standin", self.sd / "kb.json")
        self._wrapper(self.stint_path, "stint_standin", self.sd / "stint.json")

    def _wrapper(self, path, module, config):
        with open(path, "w") as f:
            f.write("#!%s -I\nimport sys\nsys.path.insert(0, %r)\nimport %s\n%s.main(%r)\n"
                    % (sys.executable, str(SUPPORT), module, module, str(config)))
        os.chmod(path, 0o700)

    def close(self):
        for p in self.procs:
            if p.poll() is None:
                p.kill()
        for fn in reversed(self.cleanups):
            try:
                fn()
            except OSError:
                pass
        shutil.rmtree(self.root, ignore_errors=True)

    # clock
    def at(self, date, hm):
        d = dt.datetime.fromisoformat("%sT%s" % (date, hm))
        return d.replace(tzinfo=ZoneInfo(self.tz))

    def clock(self, hm, date=None):
        self.now = self.at(date or self.now.astimezone(ZoneInfo(self.tz)).date().isoformat(), hm)

    def today(self):
        return self.now.astimezone(ZoneInfo(self.tz)).date()

    def iso(self, d=None):
        return (d or self.now).isoformat(timespec="seconds")

    # KB fixture
    def bpath(self, board, done=False):
        return self.kb / (board + ("-done.md" if done else ".md"))

    def add_board(self, board, lines=None, done=None):
        if board not in self.boards:
            self.boards.append(board)
        if lines is not None or not self.bpath(board).exists():
            self.bpath(board).write_text("".join(l + "\n" for l in (lines or [])))
        if done is not None:
            self.bpath(board, True).write_text("".join(l + "\n" for l in done))
        self.write_boards_json()

    def set_boards(self, names):
        for b in list(self.boards):
            if b not in names:
                self.bpath(b).unlink(missing_ok=True)
        self.boards = []
        for n in names:
            self.add_board(n)

    def write_boards_json(self):
        (self.kb / "boards.json").write_text(boards_json(self.boards))

    def default_boards(self):
        if not self.boards:
            self.add_board("Errands")
            self.add_board("Garden")

    def task_id(self, name):
        if name not in self.names:
            self.names[name] = NAMED_IDS.get(name) or kf.new_id()
        return self.names[name]

    def line(self, title, tid, state=" ", key=None, due=None, dur=None, added=None, done=None):
        s = "- [%s] %s" % (state, title)
        if key:
            s += " " + key
        if due:
            s += " (due %s)" % due
        if dur:
            s += " (dur %dm)" % dur
        if added:
            s += " (added %s)" % added
        if done:
            s += " (done %s)" % done
        if tid:
            s += " <!-- id:%s -->" % tid
        return s

    def add_task(self, name, board="Errands", children=(), title=None, tid=None, done_file=False, raw=None, **kw):
        self.default_boards()
        if board not in self.boards:
            self.add_board(board)
        tid = tid or self.task_id(name)
        self.names[name] = tid
        self.current = name
        path = self.bpath(board, done_file)
        old = path.read_text() if path.exists() else ""
        lines = [raw or self.line(title or name, tid, **kw)] + ["  " + c for c in children]
        path.write_text(old + "".join(l + "\n" for l in lines))
        return tid

    def where(self, name_or_id):
        """[(board, in_done_file, task)] for every stored copy."""
        tid = self.names.get(name_or_id, name_or_id)
        out = []
        for p in sorted(self.kb.glob("*.md")):
            done = p.name.endswith("-done.md")
            board = p.name[:-8] if done else p.stem
            for t in kf.tasks(str(p), board):
                if t["id"] == tid or t["title"] == name_or_id:
                    out.append((board, done, t))
        return out

    def task(self, name=None):
        hits = self.where(name or self.current)
        assert hits, "task %s is in no board file" % (name or self.current)
        return hits[0][2]

    def block(self, name=None):
        tid = self.names.get(name or self.current, name or self.current)
        for p in sorted(self.kb.glob("*.md")):
            lines = kf.read_lines(str(p))
            hit = kf.find(lines, tid) or kf.find(lines, title=name or self.current)
            if hit:
                return [kf.body(l) for l in lines[hit[0]:hit[1]]]
        raise AssertionError("no block for %s" % (name or self.current))

    def task_line(self, name=None):
        return self.block(name)[0]

    # snapshots
    def snapshot(self):
        out = {}
        for base in (self.kb, self.state):
            if base.exists():
                for p in base.rglob("*"):
                    if p.is_file():
                        try:
                            out[str(p)] = p.read_bytes()
                        except OSError:
                            pass
        return out

    def changed(self, keep):
        now = self.snapshot()
        return sorted(k for k in set(now) | set(self.before) if keep(Path(k)) and now.get(k) != self.before.get(k))

    def board_changes(self):
        return self.changed(lambda p: p.parent == self.kb and p.suffix == ".md")

    # process
    def env(self):
        env = {"PATH": "/usr/bin:/bin:/usr/sbin:/sbin", "HOME": str(self.home),
               "CFFIXED_USER_HOME": str(self.home), "TMPDIR": tempfile.gettempdir(),
               "LANG": "en_US.UTF-8", "TZ": self.tz, "QUADRANT_STATE_DIR": str(self.state),
               "QUADRANT_NOW": self.iso(), "QUADRANT_CLOCK": "fixed",
               "QUADRANT_STINT_STATUS": str(self.status_file), "STANDIN_DIR": str(self.sd)}
        if self.calendar == "events":
            f = self.sd / "calendar.json"
            f.write_text(calendar_json(self.events))
            env["QUADRANT_CALENDAR_FIXTURE"] = str(f)
        else:
            env["QUADRANT_CALENDAR_FIXTURE"] = self.calendar
        env.update(self.extra_env)
        return env

    def sync_standins(self):
        now = self.iso()
        stint = dict(self.stint, dir=str(self.sd), now=now, status=str(self.status_file))
        if self.app_clock:
            stint["clockStart"], stint["clockEpoch"] = self.app_clock
        # Replaced in one step: a running app may start a stand-in at any moment.
        for name, cfg in (("stint.json", stint), ("kb.json", dict(self.kbcfg, dir=str(self.sd), now=now, kb=str(self.kb)))):
            tmp = self.sd / (name + ".tmp")
            tmp.write_text(json.dumps(cfg))
            os.replace(tmp, self.sd / name)

    def raw(self, args, stdin=None, env=None, timeout=30):
        self.sync_standins()
        e = self.env()
        e.update(env or {})
        start = time.monotonic()
        try:
            p = subprocess.run([cli_path(), *args], env=e, cwd=self.home, capture_output=True,
                               input=(stdin.encode() if stdin is not None else b""), timeout=timeout)
        except subprocess.TimeoutExpired:
            raise AssertionError("focus %s did not end within %s s" % (" ".join(args), timeout))
        return Result(args, p.returncode, p.stdout.decode("utf-8", "replace"),
                      p.stderr.decode("utf-8", "replace"), time.monotonic() - start)

    def spawn(self, args):
        self.sync_standins()
        p = subprocess.Popen([cli_path(), *args], env=self.env(), cwd=self.home,
                             stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        self.procs.append(p)
        return p

    def finish(self, p, timeout=30):
        out, err = p.communicate(timeout=timeout)
        return Result(p.args[1:], p.returncode, out.decode(), err.decode(), 0)

    def run_tty(self, args, stdin_tty=False, env=None, timeout=15):
        """Run with stdout (and optionally stdin) on a pseudo terminal."""
        self.ready()
        self.sync_standins()
        e = self.env()
        e.update(env or {})
        e.setdefault("TERM", "xterm-256color")
        master, slave = pty.openpty()
        p = subprocess.Popen([cli_path(), *args], env=e, cwd=self.home, stdout=slave,
                             stderr=subprocess.PIPE, stdin=slave if stdin_tty else subprocess.DEVNULL)
        os.close(slave)
        out, deadline = b"", time.monotonic() + timeout
        while time.monotonic() < deadline:
            r, _, _ = select.select([master], [], [], 0.1)
            if r:
                try:
                    chunk = os.read(master, 65536)
                except OSError:
                    break
                if not chunk:
                    break
                out += chunk
            elif p.poll() is not None:
                break
        if p.poll() is None:
            p.kill()
            os.close(master)
            raise AssertionError("focus %s waited on the terminal" % " ".join(args))
        err = p.stderr.read().decode()
        p.wait()
        os.close(master)
        self.last = Result(args, p.returncode, out.decode().replace("\r\n", "\n"), err, 0)
        return self.last

    # setup of the backend
    def ready(self):
        """Set the KB backend through the CLI and point it at the stand-ins."""
        if self.configured or self.no_backend:
            return
        self.default_boards()
        self.configured = True
        r = self.raw(["backend", "set", "kb", str(self.kb), "--write-command", self.kbw_path])
        assert r.code == 0, "setup: focus backend set kb failed " + r.describe()
        self.settings_put(stintCommand=self.stint_path)

    def settings(self):
        p = self.state / "settings.json"
        assert p.exists(), "no settings.json in the state folder"
        return json.loads(p.read_text())

    def settings_put(self, **kw):
        s = self.settings() if (self.state / "settings.json").exists() else {"schema": 1}
        s.update(kw)
        self.state.mkdir(mode=0o700, exist_ok=True)
        (self.state / "settings.json").write_text(json.dumps(s, indent=2))

    def setting_named(self, value, *words):
        """Set a setting whose key name no input fixes (ARCHITECTURE 6.12 names
        only stintCommand, kbWriteCommand and matrixColumns). Writes every
        candidate name below and every key already in settings.json that matches
        the words. Never skips: a build that reads none of them fails."""
        self.ready()
        s = self.settings()

        def put(node):
            for k, v in node.items():
                if isinstance(v, dict):
                    put(v)
                elif "pomodoro" not in k.lower() and any(all(w in k.lower() for w in g.split()) for g in words):
                    node[k] = value
        put(s)
        for k in SETTING_NAMES[words[0]]:
            s[k] = value
        (self.state / "settings.json").write_text(json.dumps(s, indent=2))

    def cli(self, *args, **kw):
        self.ready()
        return self.raw(list(args), **kw)

    def ok(self, *args, **kw):
        r = self.cli(*args, **kw)
        assert r.code == 0, "setup step failed " + r.describe()
        return r

    def expand(self, text):
        def ref(m):
            return self.task_id(m.group(1))
        text = re.sub(r"<id of (?:the )?(?:task )?(\w+)>", ref, text)
        if "<id>" in text:
            text = text.replace("<id>", self.task_id(self.current or "X"))
        text = text.replace("<test KB folder>", str(self.kb))
        text = text.replace("<test folder>", str(self.root / "folder"))
        for k in ("<path of the KB write stand-in>", "<that file>", "<that path>"):
            text = text.replace(k, self.kbw_path)
        if self.H:
            text = re.sub(r"--expect H\b", "--expect " + self.H, text)
        return text

    def run(self, command, stdin=None, env=None):
        """Run a `focus ...` command string as written in a scenario."""
        self.ready()
        for name in re.findall(r"<id of (?:the )?(?:task )?([A-Z])>", command):
            if not self.where(name):
                self.add_task(name, title="Task " + name)
        args = shlex.split(self.expand(command))
        assert args[0] == "focus", command
        self.before = self.snapshot()
        self.log_before = len(self.requests())
        self.refused_before = self.refused()
        self.last = self.raw(args[1:], stdin=stdin, env=env)
        self.results.append(self.last)
        self.check_request()
        return self.last

    def check_request(self):
        """The KB stand-in writes the file, so also check what the CLI asked for
        (`self.expect_request`, set from the scenario's tag)."""
        if not self.expect_request:
            return
        op, fields = self.expect_request
        sent = [r for r in self.kb_requests() if r.get("op") == op]
        assert len(sent) == 1, "expected one %s request, got %s %s" % (op, self.kb_requests(), self.last.describe())
        got = sent[0].get("fields") or {}
        for key, want in fields.items():
            value = got.get(key)
            if key == "notes":
                ok = bool(value) and value[-1] == want
            elif key == "subtasks":
                ok = [s.get("text") for s in value or []] == want
            elif key == "due" and want is None:
                ok = not value
            else:
                ok = value == want
            assert ok, "request field %s is %r, expected %r" % (key, value, want)

    # observations
    def refused(self):
        return len([e for e in self.log_events() if e.get("event") == "permissionRefused"])

    def jsonl(self, name):
        p = self.sd / name
        return [json.loads(l) for l in p.read_text().splitlines()] if p.exists() else []

    def requests(self, verb=None):
        reqs = [r["argv"] for r in self.jsonl("stint-requests.jsonl")
                if r["argv"] and r["argv"][0] in ("start", "stop", "retime", "pause", "resume")]
        return [a for a in reqs if a[0] == verb] if verb else reqs

    def kb_requests(self):
        return self.jsonl("kb-requests.jsonl")

    def day(self, date=None):
        args = ["day", "--json"] + (["--date", date] if date else [])
        r = self.cli(*args)
        assert r.code == 0, "focus day --json failed " + r.describe()
        return r.json()

    def entries(self, name, date=None):
        tid = self.task_id(name)
        return [e for e in self.day(date)["entries"] if e.get("taskId") == tid]

    def entry(self, name=None, date=None):
        es = self.entries(name or self.current, date)
        assert len(es) == 1, "expected one entry of %s, got %s" % (name or self.current, es)
        return es[0]

    def arm(self, name=None, date=None):
        return self.entry(name, date)["arm"]

    def day_file(self):
        p = self.state / "day.json"
        return json.loads(p.read_text()) if p.exists() else None

    def log_events(self):
        out = []
        for n in ("events.1.jsonl", "events.jsonl"):
            p = self.state / "log" / n
            if p.exists():
                for l in p.read_text().splitlines():
                    try:
                        out.append(json.loads(l))
                    except ValueError:
                        pass
        return out

    def status_write(self, **st):
        base = {"updated": self.iso()}
        if self.stint["mode"] == "v2" and not self.stint["noVersionField"]:
            base.update(contract=2, contractVersion=2)
        base.update(st)
        tmp = self.status_file.with_suffix(".tmp")
        tmp.write_text(json.dumps(base))
        os.replace(tmp, self.status_file)

    def idle(self):
        self.status_write(state="idle")

    def other_timer(self, state="running"):
        """A timer another app started."""
        end = self.now + dt.timedelta(minutes=20)
        self.status_write(state=state, phase="focus", ends=self.iso(end), started=self.iso(),
                          remaining=1200, task="Other work", **{"from": "otherapp"})

    # day plan set up through the CLI
    def plan(self, name, start, end=None, date=None, length=None):
        if not self.where(name):
            self.add_task(name)
        args = ["plan", self.task_id(name), "--at", start]
        if end:
            h = lambda s: int(s[:2]) * 60 + int(s[3:])
            length = h(end) - h(start)
        if length:
            args += ["--length", str(length)]
        if date:
            args += ["--date", date]
        self.ok(*args)
        self.current = name

    def arm_task(self, name, start="10:00", end="10:30", at="08:00", date=None):
        """Plan and arm before the slot, then restore the clock."""
        keep = self.now
        self.clock(at)
        self.plan(name, start, end)
        self.ok("start", self.task_id(name))
        self.now = keep

    def run_timer(self, name, start="10:00", end="11:00", at=None):
        """Plan the task and let `focus start` start its timer."""
        keep = self.now
        if at:
            self.clock(at)
        elif not (start <= self.now.strftime("%H:%M") < end):
            self.clock(start)
        self.plan(name, start, end)
        self.ok("start", self.task_id(name))
        assert self.requests("start"), "setup: no start request reached the Stint stand-in"
        self.now = keep

    def quick_item(self, title, start, end):
        """Quick items have no CLI command: clone a planned entry in day.json
        (field names of ARCHITECTURE 3.2). Assumed layout: entries are objects with
        taskId somewhere in day.json; the build's own entryId is kept."""
        self.default_boards()
        if not self.where("quickseed"):
            self.add_task("quickseed", title="Seed " + title)
        self.plan("quickseed", "23:00", "23:15")
        data = self.day_file()
        tid = self.task_id("quickseed")
        h = lambda s: int(s[:2]) * 60 + int(s[3:])

        def walk(node):
            if isinstance(node, list):
                for i, x in enumerate(node):
                    if isinstance(x, dict) and x.get("taskId") == tid:
                        q = dict(x, kind="quick", title=title, startMinute=h(start),
                                 lengthMinutes=h(end) - h(start), arm="unarmed")
                        for k in ("taskId", "boardId", "timerRef"):
                            q.pop(k, None)
                        node[i] = q
                        return True
                    if walk(x):
                        return True
            elif isinstance(node, dict):
                return any(walk(v) for v in node.values())
            return False

        assert walk(data), "setup: no entry with taskId in day.json"
        (self.state / "day.json").write_text(json.dumps(data))
