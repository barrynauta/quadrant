# Example: focus log

Every example runs on the fixture of [README.md](README.md): clock 2026-12-21 10:00, time zone Europe/Brussels, KB backend, boards Errands, Garden and Books (hidden).

## The newest two events

```console
$ focus log --limit 2
2026-12-21 09:58:02  write  cli:claude-code  c2d3e4f5g6  Errands
2026-12-21 09:40:11  write  app  7f3k9x2m4q  Errands
```

Exit code: 0

With `--json`:

```console
$ focus log --limit 2 --json
{
  "schema": 1,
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
    }
  ]
}
```

Exit code: 0
