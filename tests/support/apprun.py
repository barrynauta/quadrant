"""Runs Quadrant.app as a process, for the scenarios that need its scheduler and
file watchers. Nothing on screen is read: the suite observes the Stint
stand-in's requests, the data files and the CLI.

The app starts with a running clock (decision E1, QUADRANT_CLOCK=running). The
stand-ins and the CLI calls of the scenario follow the same clock."""
import datetime as dt
import os
import plistlib
import subprocess
import time
from pathlib import Path

import world as W


def bundle_path():
    p = os.environ.get("APP_BUNDLE") or "build/Quadrant.app"
    path = Path(p)
    if not path.is_absolute():
        base = W.ROOT.parent if str(path).startswith("work/") else W.ROOT
        path = (base / path).resolve()
    return path


def executable():
    bundle = bundle_path()
    info = bundle / "Contents" / "Info.plist"
    assert info.is_file(), "APP_BUNDLE is not an app bundle: %s" % bundle
    with open(info, "rb") as f:
        name = plistlib.load(f)["CFBundleExecutable"]
    return str(bundle / "Contents" / "MacOS" / name)


class AppRun:
    def __init__(self, world, start):
        """Start the app with its clock at `start` (an aware datetime)."""
        self.w = world
        self.start = start
        world.now = start
        self.epoch = time.time()
        world.app_clock = (world.iso(start), self.epoch)
        world.sync_standins()
        env = world.env()
        env["QUADRANT_CLOCK"] = "running"
        # No network in any scenario: fixed fixtures, unless the scenario names its own.
        for name, value in (("QUADRANT_PHOTO_FIXTURE", "empty"), ("QUADRANT_WEATHER_FIXTURE", "timeout")):
            if name not in world.extra_env:
                env[name] = value
        self.err_path = world.root / "app.err"
        with open(self.err_path, "ab") as err:
            self.proc = subprocess.Popen([executable()], env=env, cwd=world.home,
                                         stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=err)
        world.procs.append(self.proc)

    def now(self):
        return self.start + dt.timedelta(seconds=time.time() - self.epoch)

    def sync(self):
        """Move the scenario's clock to the app's clock."""
        self.w.now = self.now().replace(microsecond=0)

    def alive(self):
        if self.proc.poll() is not None:
            raise AssertionError("Quadrant.app ended with exit %s: %s" % (
                self.proc.returncode, self.err_path.read_text(errors="replace")[-600:]))

    def wait_ready(self, limit=3.0):
        """Wait for the app's `started` event (I13), then a moment for its launch
        pass and watchers. An app that logs no such event gets the whole limit."""
        end = time.monotonic() + limit
        while time.monotonic() < end:
            self.alive()
            if any(e.get("event") == "started" and e.get("source") == "app" for e in self.w.log_events()):
                break
            time.sleep(0.1)
        self.follow_app_clock()
        time.sleep(1.0)
        self.alive()

    def follow_app_clock(self):
        """The app's clock starts some time after the process. The `t` of its
        `started` event, seen now, tells how far it lags the suite's clock. An app
        that logs no `started` event is assumed not to lag."""
        for e in self.w.log_events():
            if e.get("event") == "started" and e.get("source") == "app":
                try:
                    t = dt.datetime.fromisoformat(e["t"].replace("Z", "+00:00"))
                except (KeyError, ValueError):
                    return
                lag = (time.time() - self.epoch) - (t - self.start).total_seconds()
                if 0 < lag < 10:
                    self.epoch += lag
                    self.w.app_clock = (self.w.app_clock[0], self.epoch)
                    self.w.sync_standins()
                return

    def wait_until(self, moment):
        """Wait until the app's clock reads `moment`; never more than 5 s (E3)."""
        left = (moment - self.now()).total_seconds()
        assert left <= 5.5, "test error: a wait of %.1f s" % left
        if left > 0:
            time.sleep(left)
        self.alive()

    def eventually(self, check, limit=5.0):
        """Poll `check` (which raises AssertionError) for at most `limit` seconds."""
        end = time.monotonic() + limit
        while True:
            self.alive()
            self.sync()
            try:
                return check()
            except (AssertionError, ValueError, KeyError):
                if time.monotonic() >= end:
                    raise
                time.sleep(0.25)

    def stop(self):
        if self.proc.poll() is None:
            self.proc.terminate()
            try:
                self.proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                self.proc.kill()
                self.proc.wait()
