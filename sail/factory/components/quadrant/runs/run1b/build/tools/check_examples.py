"""Runs every example of specs/ux/cli/examples without a 'Given' line on a fresh fixture and
compares stdout, stderr and the exit code. Usage: check_examples.py <examples-dir> <bin-dir> <scratch>"""
import os, re, shlex, subprocess, sys
ex, bindir, scratch = sys.argv[1:4]
fails = passes = skipped = 0
for name in sorted(os.listdir(ex)):
    if not name.endswith('.md') or name == 'README.md':
        continue
    text = open(os.path.join(ex, name)).read()
    for section in re.split(r'\n## ', text)[1:]:
        title = section.splitlines()[0]
        if 'Given:' in section:
            skipped += 1
            continue
        blocks = re.findall(r'```console\n\$ (focus[^\n]*)\n(.*?)```(.*?)Exit code: (\d+)', section, re.S)
        for cmd, out, between, code in blocks:
            m = re.search(r'```text\n(.*?)```', between, re.S)
            err = m.group(1) if m else ''
            root = os.path.join(scratch, 'ex')
            subprocess.run([os.path.join(os.path.dirname(__file__), 'fixture.sh'), root, bindir], check=True)
            home = os.path.join(scratch, 'home')
            os.makedirs(home, exist_ok=True)
            env = dict(os.environ, QUADRANT_STATE_DIR=root + '/state', QUADRANT_NOW='2026-12-21T10:00:00+01:00', QUADRANT_CLOCK='fixed',
                       TZ='Europe/Brussels', QUADRANT_STINT_STATUS=root + '/standin/status.json', STANDIN_DIR=root + '/standin',
                       QUADRANT_CALENDAR_FIXTURE=root + '/calendar.json')
            args = shlex.split(cmd)[1:]
            args = [a.replace('~', root) for a in args]
            p = subprocess.run([os.path.join(bindir, 'focus')] + args, capture_output=True, text=True, env=env, cwd=root)
            norm = lambda s: s.replace(root, '<home>')
            ok = norm(p.stdout) == out and norm(p.stderr) == err and str(p.returncode) == code
            if ok:
                passes += 1
            else:
                fails += 1
                print(f'--- {name} / {title}: $ {cmd}')
                if norm(p.stdout) != out: print('  stdout want:\n' + out + '  got:\n' + norm(p.stdout))
                if norm(p.stderr) != err: print('  stderr want: ' + err + '  got: ' + norm(p.stderr))
                if str(p.returncode) != code: print(f'  exit want {code} got {p.returncode}')
print(f'passed {passes}, failed {fails}, sections skipped (Given) {skipped}')
