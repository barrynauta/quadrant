#!/bin/sh
# Idle cost of the app on the full fixture (Q7, FOC-R74): CPU time, footprint and wake-ups over 10 minutes,
# once at rest and once with a timer running, both with the popover closed and the watcher on.
# Run tools/perf.py first (it writes checks/perf). Usage: tools/idle.sh [seconds] > reports/idle.txt
here="$(cd "$(dirname "$0")/.." && pwd)"; seconds="${1:-600}"
start() { # start <fixture>: prints the pid
  R="$here/checks/$1"
  QUADRANT_STATE_DIR="$R/state" QUADRANT_NOW=2026-12-21T10:00:00+01:00 QUADRANT_CLOCK=running TZ=Europe/Brussels STANDIN_DIR="$R/standin" \
  QUADRANT_STINT_STATUS="$R/standin/status.json" QUADRANT_CALENDAR_FIXTURE=refused QUADRANT_PASTEBOARD=quadrant.idle QUADRANT_HOTKEY_FIXTURE=taken \
  "$here/build/Quadrant.app/Contents/MacOS/Quadrant" >/dev/null 2>&1 & echo $!
}
rm -rf "$here/checks/perf-timer"; cp -R "$here/checks/perf" "$here/checks/perf-timer"
sed -i '' 's#checks/perf/#checks/perf-timer/#; s#checks/perf"#checks/perf-timer"#' "$here/checks/perf-timer/state/settings.json"
rest=$(start perf); timer=$(start perf-timer); sleep 3
"$here/checks/ax" "$timer" show -- wait home.pomodoro 3 -- press home.pomodoro -- sleep 1 -- open >/dev/null
sleep 20
cpu() { ps -o cputime= -p "$1" | awk -F'[:.]' '{ print ($1 * 60 + $2) + $3 / 100 }'; }
wake() { top -l 1 -pid "$1" -stats idlew | tail -1 | tr -dc '0-9'; }
c1=$(cpu "$rest"); c2=$(cpu "$timer"); w1=$(wake "$rest"); w2=$(wake "$timer")
sleep "$seconds"
show() { echo "$1: CPU $(echo "$2 $3 $seconds" | awk '{ printf "%.2f s in %d s, %.3f %%", $2 - $1, $3, ($2 - $1) * 100 / $3 }'), wake-ups $(echo "$4 $5 $seconds" | awk '{ printf "%.2f per s", ($2 - $1) / $3 }'), $(footprint "$6" | grep -m1 -o 'Footprint: [0-9]* [KM]B')"; }
show "at rest" "$c1" "$(cpu "$rest")" "$w1" "$(wake "$rest")" "$rest"
show "timer running" "$c2" "$(cpu "$timer")" "$w2" "$(wake "$timer")" "$timer"
"$here/checks/ax" "$timer" dump menubar
kill "$rest" "$timer"
