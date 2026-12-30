#!/bin/sh
# The one entry point of the suite. Usage: ./run.sh api | load | ui
# Exit 0 when the run itself worked, whether scenarios pass or fail.
set -eu
here=$(cd "$(dirname "$0")" && pwd -P)
mode=${1:-api}
case "$mode" in
  api|load|ui) ;;
  *) echo "usage: ./run.sh api|load|ui" >&2; exit 2 ;;
esac
# APP_CLI may be relative to the folder above work/ ("work/build/focus") or to the caller.
if [ -n "${APP_CLI:-}" ]; then
  case "$APP_CLI" in
    /*) ;;
    *) if [ -e "$PWD/$APP_CLI" ]; then APP_CLI="$PWD/$APP_CLI"; fi ;;
  esac
else
  APP_CLI="$here/build/focus"
fi
export APP_CLI
cd "$here"
mkdir -p reports
if [ "$mode" = ui ]; then
  printf '[]\n' > reports/ui.json
  echo "ui: the macOS app is not in scope of run 1"
  exit 0
fi
if [ ! -x .venv/bin/behave ]; then
  python3 -m venv .venv
  .venv/bin/python -m pip install --quiet -r requirements.txt
fi
rm -f "reports/$mode.json"
[ "$mode" = load ] && rm -f reports/load-timings.json
if [ ! -x "$APP_CLI" ]; then
  echo "run.sh: APP_CLI is not an executable file: $APP_CLI" >&2
  exit 1
fi
status=0
if [ "$mode" = load ]; then
  .venv/bin/behave --tags=@load -f json.pretty -o reports/load.json -f progress || status=$?
else
  .venv/bin/behave -f json.pretty -o reports/api.json -f progress || status=$?
fi
# behave exits 1 when scenarios fail. The run worked when the report holds results.
.venv/bin/python - "$mode" "$status" <<'PY'
import json, sys
from pathlib import Path
mode, status = sys.argv[1], int(sys.argv[2])
report = Path("reports") / (mode + ".json")
try:
    data = json.loads(report.read_text())
except (OSError, ValueError):
    sys.exit("run.sh: behave wrote no readable report (exit %d)" % status)
ran = [e for f in data for e in f.get("elements", []) if e.get("status") not in (None, "skipped", "untested")]
if status not in (0, 1) or not ran:
    sys.exit("run.sh: behave did not run any scenario (exit %d)" % status)
if mode == "load":
    timings = Path("reports") / "load-timings.json"
    if timings.exists():
        times = json.loads(timings.read_text())
        for f in data:
            for e in f.get("elements", []):
                for tag, key in (("AC_US-27_AC10", "reads (US-27 AC10)"), ("AC_US-52_AC13", "writes (US-52 AC13)")):
                    if tag in e.get("tags", []) and key in times:
                        e["timings"] = times[key]
        report.write_text(json.dumps(data, indent=2) + "\n")
print("run.sh: %d scenarios ran, report in %s" % (len(ran), report))
PY
