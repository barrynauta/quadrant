#!/bin/sh
# smoke.sh: the main flow through the CLI and the app on a fresh test KB and data folder under work/checks/smoke.
# CLI: add, list, move to a quadrant, put on today, complete, restore; then two rejected commands.
# App: the menu bar item shows, the popover lists a task added through the CLI within 2 s, quit.
# Needs ./stack.sh up first, and for the app part a terminal with accessibility permission.
# Exits 0 when every step behaves as expected.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
F="$here/build/focus"
root="$here/checks/smoke"
rm -rf "$root"
mkdir -p "$root/kb" "$root/state" "$root/standin"
chmod 700 "$root/state"
printf '{"boards": [{"id": "Inbox", "title": "Inbox"}]}\n' > "$root/kb/boards.json"
printf '## Tasks\n' > "$root/kb/Inbox.md"
export QUADRANT_STATE_DIR="$root/state" STANDIN_DIR="$root/standin" QUADRANT_STINT_STATUS="$root/standin/status.json"
export QUADRANT_CALENDAR_FIXTURE=refused FOCUS_SOURCE=smoke
fails=0
step() { # step <name> <expected exit> <command...>
  name="$1"; want="$2"; shift 2
  out="$("$F" "$@" 2>"$root/stderr")"; got=$?
  if [ "$got" = "$want" ]; then echo "ok    $name (exit $got): $out"; else echo "FAIL  $name: exit $got, wanted $want; $out $(cat "$root/stderr")"; fails=$((fails+1)); fi
}
step "set backend"   0 backend set kb "$root/kb" --write-command "$here/build/kb-write-standin"
step "add"           0 add "Smoke test task" --id s1m2k3t4e5 --due today --duration 30
step "list"          0 list --board Inbox
step "move"          0 move s1m2k3t4e5 --quadrant important
step "matrix"        0 matrix Inbox
step "plan today"    0 plan s1m2k3t4e5 --at 23:00
step "day"           0 day
step "done"          0 done s1m2k3t4e5
step "completed"     0 completed
step "restore"       0 restore s1m2k3t4e5
step "show"          0 show s1m2k3
step "rejected: bad state" 1 state s1m2k3t4e5 later
step "rejected: unknown id" 2 show zzzz9999zz
grep -q "s1m2k3t4e5" "$root/kb/Inbox.md" || { echo "FAIL  the task is not back on Inbox.md"; fails=$((fails+1)); }

# the app part
tool="$here/checks/ax"
[ "$tool" -nt "$here/tools/ax.swift" ] || swiftc -O "$here/tools/ax.swift" -o "$tool" || fails=$((fails+1))
export QUADRANT_PASTEBOARD=quadrant.smoke QUADRANT_HOTKEY_FIXTURE=taken
"$here/build/Quadrant.app/Contents/MacOS/Quadrant" > "$root/app.log" 2>&1 &
app=$!
check() { # check <name> <ax arguments...>
  name="$1"; shift
  if out="$("$tool" "$app" "$@" 2>&1)"; then echo "ok    app: $name $(echo "$out" | tail -1)"; else echo "FAIL  app: $name: $out"; fails=$((fails+1)); fi
}
check "the menu bar item shows" wait menubar 5
check "the popover opens" show -- wait "Smoke test task" 3
"$F" add "Added while the app runs" --quadrant urgent >/dev/null || fails=$((fails+1))
check "a task added through the CLI shows within 2 s" show -- wait "Added while the app runs" 2
check "quit" show -- menu nav.more "Quit Quadrant"
n=0
while kill -0 "$app" 2>/dev/null && [ "$n" -lt 20 ]; do sleep 0.2; n=$((n+1)); done
if kill -0 "$app" 2>/dev/null; then echo "FAIL  app: still runs after quit"; fails=$((fails+1)); kill "$app"; else echo "ok    app: it stopped"; fi
if [ "$fails" = 0 ]; then echo "smoke: all steps passed"; exit 0; else echo "smoke: $fails step(s) failed"; exit 1; fi
