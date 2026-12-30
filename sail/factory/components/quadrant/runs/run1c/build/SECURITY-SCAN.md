# Security scan

Tool: Trivy 0.76.2 (`/opt/homebrew/bin/trivy`), `trivy fs --scanners vuln,secret,misconfig .` on
`work/`. Reports: `reports/trivy-before.txt` (after the code was written, before the documents)
and `reports/trivy-after.txt` (final tree).

| Scan | Targets found | Vulnerabilities (HIGH / CRITICAL / other) | Secrets | Misconfigurations |
|---|---|---|---|---|
| Before | Package.resolved (swift) | 0 / 0 / 0 | 0 | not applicable (no IaC files) |
| After | Package.resolved (swift) | 0 / 0 / 0 | 0 | not applicable (no IaC files) |

No HIGH or CRITICAL finding, so none needs a reason. The only dependency is swift-argument-parser
1.8.2, pinned by revision in Package.resolved.

## Entitlements

None. The CLI and the stand-ins are plain command line programs: not sandboxed, no hardened
runtime entitlements, no Keychain items, no network use. EventKit is used only to read the
calendar authorization status and, when already granted, events of one day; focus never requests
access, so it needs no calendar usage description. The app, which would carry entitlements
(NAT-10), is not in run 1.

## Measures in the code

- External commands (KB write command, Stint) are run only after the trust checks of
  ARCHITECTURE 6.5: absolute path, regular file after resolving links, owned by the user, not
  writable by group or others, no parent folder writable by others unless sticky.
- Commands are spawned directly with posix_spawn, never through a shell; arguments are passed as
  a list; a title goes after `--`.
- A command that does not answer in time is killed with its whole process group.
- Output of the KB write command is never shown; only an identifier-like error class is kept.
- Stint messages are cleaned (one line, no control or format characters, at most 200 characters).
- The event log and the stand-in logs hold ids and error classes, never task text; unified
  logging marks only ids as public.
- State files are created 0600 in a 0700 folder; writes are atomic.
- All input is checked against the limits of Q2 before any write (title, description, notes,
  links as http or https only, subtasks, duration, ids, source names).
