"""Timing of the app on the full fixture (Q1, AD-20): 10 boards of 500 tasks and 20,000 done tasks.
Run tools/perf.py first: it writes the fixture checks/perf. Usage: perf_app.py [N]
The app takes the keyboard focus while this runs. Prints p50 and p95 in ms, and memory."""
import json, os, subprocess, sys, time
N = int(sys.argv[1]) if len(sys.argv) > 1 else 20
work = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
root = os.path.join(work, 'checks', 'perf')
ax, app = os.path.join(work, 'checks', 'ax'), os.path.join(work, 'build/Quadrant.app/Contents/MacOS/Quadrant')
focus = os.path.join(work, 'build', 'focus')
timings = os.path.join(root, 'timings.jsonl')
if os.path.exists(timings): os.remove(timings)
env = dict(os.environ, QUADRANT_STATE_DIR=os.path.join(root, 'state'), QUADRANT_NOW='2026-12-21T10:00:00+01:00', QUADRANT_CLOCK='running',
           TZ='Europe/Brussels', STANDIN_DIR=os.path.join(root, 'standin'), QUADRANT_STINT_STATUS=os.path.join(root, 'standin', 'status.json'),
           QUADRANT_CALENDAR_FIXTURE='refused', QUADRANT_TIMINGS=timings, QUADRANT_PASTEBOARD='quadrant.perf')
first = [l for l in open(os.path.join(root, 'kb', 'Board3.md')) if l.startswith('- [ ]')][0].split('id:')[1].split(' ')[0]
def start(): return subprocess.Popen([app], env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
def drive(p, *a):
    r = subprocess.run([ax, str(p.pid), *a], capture_output=True, text=True)
    if r.returncode: print('  failed:', a, r.stdout.strip())
def count(name): return sum(json.loads(l).get('name') == name for l in open(timings)) if os.path.exists(timings) else 0
def wait_for(name, n):
    end = time.time() + 8
    while time.time() < end and count(name) < n: time.sleep(0.02)
for _ in range(N):
    n = count('launchToLoaded'); p = start(); wait_for('launchToLoaded', n + 1); p.terminate(); p.wait()
p = start(); wait_for('launchToLoaded', N + 1); time.sleep(1)
for i in range(N):
    drive(p, 'open', '--', 'wait', 'row.open', '2'); drive(p, 'open', '--', 'gone', 'row.open', '2')
for i in range(N):
    n = count('outsideChange')
    subprocess.run([focus, 'edit', first, '--title', f'Changed {i}'], env=env, capture_output=True); wait_for('outsideChange', n + 1)
for i in range(N):
    drive(p, 'hotkey', '49', 'control', 'option', 'command', '--', 'wait', 'capture.title', '2', '--', 'set', 'capture.title', f'Captured {i}', '--', 'key', '36', '--', 'gone', 'capture.title', '4')
drive(p, 'show', '--', 'press', 'Matrix', '--', 'sleep', '1')
mem = subprocess.run(['footprint', str(p.pid)], capture_output=True, text=True).stdout
print('memory with the popover open:', next((l.strip() for l in mem.splitlines() if 'Footprint' in l), '?'))
p.terminate(); p.wait()
values = {}
for l in open(timings):
    o = json.loads(l); values.setdefault(o['name'], []).append(o['ms'])
print(f'{"measure":18} {"n":>4} {"p50 ms":>8} {"p95 ms":>8}')
for name, v in values.items():
    v.sort(); print(f'{name:18} {len(v):4} {v[len(v) // 2]:8.1f} {v[min(len(v) - 1, int(len(v) * 0.95))]:8.1f}')
