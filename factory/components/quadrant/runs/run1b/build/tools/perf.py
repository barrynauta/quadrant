"""Timing on the full fixture (Q1, AD-20): 10 boards of 500 tasks, a done file of 20,000 tasks.
Runs each command N times with build/focus and prints p50 and p95 in ms. Usage: perf.py [N]"""
import os, subprocess, sys, time, json, shutil
N = int(sys.argv[1]) if len(sys.argv) > 1 else 20
work = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
root = os.path.join(work, 'checks', 'perf')
shutil.rmtree(root, ignore_errors=True)
kb = os.path.join(root, 'kb'); os.makedirs(kb); os.makedirs(os.path.join(root, 'state')); os.makedirs(os.path.join(root, 'standin'))
alphabet = '0123456789abcdefghjkmnpqrstvwxyz'
def tid(n, b):
    s = ''
    v = n * 37 + b * 100003 + 7
    for _ in range(9):
        s += alphabet[v % 32]; v //= 32
    return 'b' + s if False else alphabet[b] + s
boards = []
for b in range(10):
    name = f'Board{b}'
    boards.append({'id': name, 'title': name})
    lines = ['## Tasks']
    for n in range(500):
        q = ['#urgent', '#important', '#followup', '#low', ''][n % 5]
        due = f' (due 2027-0{1 + n % 9}-1{n % 10})' if n % 3 else ''
        lines.append(f'- [ ] Task {n} on board {b} {q}{due} (added 2026-12-01) <!-- id:{tid(n, b)} -->')
        if n % 10 == 0:
            lines.append('  A description line for the task.')
            lines.append('  - [ ] a subtask')
    open(os.path.join(kb, name + '.md'), 'w').write('\n'.join(lines) + '\n')
done = ['## Done']
for n in range(20000):
    done.append(f'- [x] Old task {n} #low (done 2026-0{1 + n % 9}-1{n % 10}T09:12+01:00) <!-- id:{tid(n + 600, 31)} -->')
open(os.path.join(kb, 'Board0-done.md'), 'w').write('\n'.join(done) + '\n')
json.dump({'boards': boards}, open(os.path.join(kb, 'boards.json'), 'w'))
build = os.path.join(work, 'build')
json.dump({'schema': 1, 'backend': 'kb', 'folder': kb, 'kbWriteCommand': os.path.join(build, 'kb-write-standin'),
           'stintCommand': os.path.join(build, 'stint-standin')}, open(os.path.join(root, 'state', 'settings.json'), 'w'))
os.chmod(os.path.join(root, 'state'), 0o700)
env = dict(os.environ, QUADRANT_STATE_DIR=os.path.join(root, 'state'), QUADRANT_NOW='2026-12-21T10:00:00+01:00', QUADRANT_CLOCK='fixed',
           TZ='Europe/Brussels', STANDIN_DIR=os.path.join(root, 'standin'), QUADRANT_STINT_STATUS=os.path.join(root, 'standin', 'status.json'),
           QUADRANT_CALENDAR_FIXTURE='refused')
focus = os.path.join(build, 'focus')
first = tid(0, 0)
cmds = [['boards'], ['matrix'], ['home'], ['list'], ['list', '--json'], ['show', first], ['completed'], ['day'], ['status'], ['log'],
        ['edit', first, '--add-note', 'timing'], ['move', first, '--quadrant', 'low'], ['plan', first, '--at', '15:00']]
print(f'{"command":34} {"p50 ms":>8} {"p95 ms":>8}')
for c in cmds:
    times = []
    for _ in range(N):
        t = time.perf_counter()
        p = subprocess.run([focus] + c, env=env, capture_output=True)
        times.append((time.perf_counter() - t) * 1000)
        if p.returncode != 0:
            print('  failed:', c, p.returncode, p.stderr[:200]); break
    times.sort()
    print(f'{" ".join(c)[:34]:34} {times[len(times) // 2]:8.1f} {times[min(len(times) - 1, int(len(times) * 0.95))]:8.1f}')
