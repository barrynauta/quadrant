# Example: focus status

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

`<home>` stands for the home folder; focus prints the full path. `remaining` is in seconds. The app version comes from the newest `started` event; `version` is the one event field that only a `started` event carries (I13).

## A focus phase runs

Given: Stint runs the focus phase of Pay the invoice until 10:25; the app runs and watches the files.

```console
$ focus status
Timer: focus, 25m left, ends 10:25 (Pay the invoice, m4n5p6q7r8)
Backend: kb <home>/kb
App: running, watching for changes
Last events:
  09:58  write  cli:claude-code  c2d3e4f5g6
  09:40  write  app  7f3k9x2m4q
  09:12  write  app  q9w8e7r6t5
  08:30  idsAssigned  cli:cli  Garden
  08:00  started  app  1.0.0
Failed event log appends: 0
Versions: app 1.0.0, focus 1.0.0
```

Exit code: 0

With `--json`:

```console
$ focus status --json
{
  "schema": 1,
  "timer": {
    "state": "running",
    "phase": "focus",
    "ends": "2026-12-21T10:25:00+01:00",
    "remaining": 1500,
    "ref": "m4n5p6q7r8",
    "from": "quadrant",
    "taskId": "m4n5p6q7r8",
    "title": "Pay the invoice",
    "lastError": null
  },
  "backend": "kb",
  "folder": "<home>/kb",
  "watching": "watching",
  "events": [
    {
      "t": "2026-12-21T09:58:02+01:00",
      "event": "write",
      "source": "cli:claude-code",
      "taskId": "c2d3e4f5g6",
      "boardId": "Errands",
      "hash": "bd66ef7a303f6f9faf773cdaf722a3699405d32f15d75edc188da356e3594226",
      "error": null
    },
    {
      "t": "2026-12-21T09:40:11+01:00",
      "event": "write",
      "source": "app",
      "taskId": "7f3k9x2m4q",
      "boardId": "Errands",
      "hash": "527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c",
      "error": null
    },
    {
      "t": "2026-12-21T09:12:40+01:00",
      "event": "write",
      "source": "app",
      "taskId": "q9w8e7r6t5",
      "boardId": "Errands",
      "hash": "1fed4eb5eea018158c70b82f9152d48ca2d236b9b59b1e5deabcb9126bd6abe1",
      "error": null
    },
    {
      "t": "2026-12-21T08:30:00+01:00",
      "event": "idsAssigned",
      "source": "cli:cli",
      "taskId": null,
      "boardId": "Garden",
      "hash": null,
      "error": null
    },
    {
      "t": "2026-12-21T08:00:05+01:00",
      "event": "started",
      "source": "app",
      "taskId": null,
      "boardId": null,
      "hash": null,
      "error": null,
      "version": "1.0.0"
    }
  ],
  "failedLogAppends": 0,
  "versions": {
    "app": "1.0.0",
    "cli": "1.0.0"
  }
}
```

Exit code: 0

## Stint is not installed

Given: no program exists at the Stint command path; the app does not run.

```console
$ focus status
Timer: Stint is not installed at the path of Stint command (stintCommand) in Quadrant Settings
Backend: kb <home>/kb
App: not running
Last events:
  09:58  write  cli:claude-code  c2d3e4f5g6
  09:40  write  app  7f3k9x2m4q
  09:12  write  app  q9w8e7r6t5
  08:30  idsAssigned  cli:cli  Garden
  08:00  started  app  1.0.0
Failed event log appends: 0
Versions: app 1.0.0, focus 1.0.0
```

Exit code: 0

With `--json`:

```console
$ focus status --json
{
  "schema": 1,
  "timer": {
    "state": "notInstalled",
    "phase": null,
    "ends": null,
    "remaining": null,
    "ref": null,
    "from": null,
    "taskId": null,
    "title": null,
    "lastError": null
  },
  "backend": "kb",
  "folder": "<home>/kb",
  "watching": "appNotRunning",
  "events": [
    {
      "t": "2026-12-21T09:58:02+01:00",
      "event": "write",
      "source": "cli:claude-code",
      "taskId": "c2d3e4f5g6",
      "boardId": "Errands",
      "hash": "bd66ef7a303f6f9faf773cdaf722a3699405d32f15d75edc188da356e3594226",
      "error": null
    },
    {
      "t": "2026-12-21T09:40:11+01:00",
      "event": "write",
      "source": "app",
      "taskId": "7f3k9x2m4q",
      "boardId": "Errands",
      "hash": "527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c",
      "error": null
    },
    {
      "t": "2026-12-21T09:12:40+01:00",
      "event": "write",
      "source": "app",
      "taskId": "q9w8e7r6t5",
      "boardId": "Errands",
      "hash": "1fed4eb5eea018158c70b82f9152d48ca2d236b9b59b1e5deabcb9126bd6abe1",
      "error": null
    },
    {
      "t": "2026-12-21T08:30:00+01:00",
      "event": "idsAssigned",
      "source": "cli:cli",
      "taskId": null,
      "boardId": "Garden",
      "hash": null,
      "error": null
    },
    {
      "t": "2026-12-21T08:00:05+01:00",
      "event": "started",
      "source": "app",
      "taskId": null,
      "boardId": null,
      "hash": null,
      "error": null,
      "version": "1.0.0"
    }
  ],
  "failedLogAppends": 0,
  "versions": {
    "app": "1.0.0",
    "cli": "1.0.0"
  }
}
```

Exit code: 0
