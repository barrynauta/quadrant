# Quadrant: documentation (run 1b)

AI draft. The document owner checks it before use.

`focus` is a command line tool for tasks on boards, sorted into quadrants such as Urgent and Important. Boards are Markdown files listed in `boards.json`. In the KB backend, board writes go through a separate KB write command. You can add, change, move, complete and restore tasks. You can put a task on a day and ask the Stint timer app to run focus and break for it. Every command takes `--json`, never asks a question and returns a documented exit code. This build has no macOS app, no widget and no HTTP API, so nothing starts a timer later by itself. The folder backend is built, but this run's tests do not cover it. The build passed its run with known limits, some of which can lose data: read "Known limits" in the operator guide first.

| Guide | For | File |
|---|---|---|
| User guide | The person or agent using `focus` | [user-guide.md](user-guide.md) |
| Operator guide | Build, settings, logs, failures, backup, upgrade, known limits | [operator-guide.md](operator-guide.md) |
| API guide | Each command, its output, JSON and errors | [api-guide.md](api-guide.md) |
| Documentation check | Coverage, claims checked, differences found | [DOC-CHECK.md](DOC-CHECK.md) |
