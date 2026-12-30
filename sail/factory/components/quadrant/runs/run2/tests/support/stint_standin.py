"""Stint stand-in (ARCHITECTURE 5.6, I6), contract v1 and v2, written from the
specification. Logs every call; rewrites the status file on accepted requests."""
import datetime as dt
import json
import os
import sys
import time


def parse_args(argv):
    opts, rest, i = {}, [], 0
    while i < len(argv):
        a = argv[i]
        if a == "--":
            rest += argv[i + 1:]
            break
        if a.startswith("--"):
            if "=" in a:
                k, v = a.split("=", 1)
            elif i + 1 < len(argv) and not argv[i + 1].startswith("--"):
                k, v = a, argv[i + 1]
                i += 1
            else:
                k, v = a, True
            opts[k] = v
        else:
            rest.append(a)
        i += 1
    return opts, rest


def read_status(cfg):
    try:
        return json.load(open(cfg["status"]))
    except (OSError, ValueError):
        return None


def write_status(cfg, st):
    st = dict(st, updated=cfg["now"])
    if cfg["mode"] == "v2" and not cfg.get("noVersionField"):
        st.update(contract=2, contractVersion=2)
    tmp = cfg["status"] + ".tmp"
    with open(tmp, "w") as f:
        json.dump(st, f)
    os.replace(tmp, cfg["status"])


def take(cfg, verb):
    seq = cfg.get("script", {}).get(verb)
    if not seq:
        return {}
    path = os.path.join(cfg["dir"], "stint-count-" + verb)
    n = int(open(path).read()) if os.path.exists(path) else 0
    with open(path, "w") as f:
        f.write(str(n + 1))
    return seq[min(n, len(seq) - 1)]


def secs(a, b):
    return int((dt.datetime.fromisoformat(a) - dt.datetime.fromisoformat(b)).total_seconds())


def shifted(iso, seconds):
    return (dt.datetime.fromisoformat(iso) + dt.timedelta(seconds=seconds)).isoformat(timespec="seconds")


def main(config):
    cfg = json.load(open(config))
    if cfg.get("clockStart"):  # a running app: the clock runs on (support/apprun.py)
        cfg["now"] = shifted(cfg["clockStart"], time.time() - cfg["clockEpoch"])
    argv = sys.argv[1:]
    with open(os.path.join(cfg["dir"], "stint-requests.jsonl"), "a") as f:
        f.write(json.dumps({"argv": argv, "t": cfg["now"]}) + "\n")
    v2 = cfg["mode"] == "v2"
    if "--version" in argv[:1]:
        print("stint %s\ncontract %d" % (("2.0.0", 2) if v2 else ("1.0.0", 1)))
        return
    verb = argv[0] if argv else ""
    if verb == "status":
        st = read_status(cfg)
        print(json.dumps(st or {"state": "idle"}))
        return
    opts, rest = parse_args(argv[1:])
    out = take(cfg, verb)
    kind = out.get("kind", "accept")
    if out.get("delay"):
        time.sleep(out["delay"])
    if kind == "silent":
        time.sleep(4)
        return
    if kind in ("refuse", "fail"):
        sys.stderr.write(out.get("message", "a timer is already running") + "\n")
        sys.exit(out.get("exit", 2 if kind == "refuse" else 1))
    st = read_status(cfg) or {"state": "idle"}
    active = st.get("state") in ("running", "paused", "waiting") and not (
        st.get("state") == "running" and st.get("ends") and secs(cfg["now"], st["ends"]) > 5)
    # paused or waiting and not updated for 10 minutes, with no Stint process: no timer (V15, AD-24)
    if st.get("state") in ("paused", "waiting") and st.get("updated") and secs(cfg["now"], st["updated"]) > 600:
        active = False
    if verb == "stop":
        write_status(cfg, {"state": "idle"})
    elif verb == "start":
        if active:
            sys.stderr.write("a timer is already running\n")
            sys.exit(2)
        if not v2 and ("--break-until" in opts or "--ref" in opts):
            sys.stderr.write("unknown option\n")
            sys.exit(1)
        until, brk = opts.get("--until"), opts.get("--break-until")
        ends = until or brk
        st = {"state": "running", "phase": "focus" if until else "break", "ends": ends,
              "until": until, "started": shifted(cfg["now"], out.get("startedOffset", 0)), "from": opts.get("--from"),
              "task": opts.get("--title") or (rest[0] if rest else None),
              "remaining": secs(ends, cfg["now"]) if ends else None,
              "lastError": None}
        if v2 and "--ref" in opts:
            st["ref"] = opts["--ref"]
        write_status(cfg, st)
    elif verb == "retime":
        if not v2:
            sys.stderr.write("unknown command\n")
            sys.exit(1)
        if not active:
            sys.stderr.write("no timer is running\n")
            sys.exit(2)
        ends = opts.get("--until")
        st.update(ends=ends, until=ends, remaining=secs(ends, cfg["now"]))
        write_status(cfg, st)
    else:
        sys.stderr.write("unknown command\n")
        sys.exit(1)
    if out.get("lost"):
        time.sleep(4)
