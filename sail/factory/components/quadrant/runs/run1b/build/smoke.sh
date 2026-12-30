#!/bin/sh
# smoke.sh: the main flow through the CLI on a fresh test KB and data folder under work/checks/smoke.
# add, list, move to a quadrant, put on today, complete, restore; then one rejected command.
# Needs ./stack.sh up first. Exits 0 when every step behaves as expected.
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
if [ "$fails" = 0 ]; then echo "smoke: all steps passed"; exit 0; else echo "smoke: $fails step(s) failed"; exit 1; fi
