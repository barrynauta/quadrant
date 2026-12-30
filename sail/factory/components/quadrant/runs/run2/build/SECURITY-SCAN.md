# Security scan

Tool: Trivy 0.76.2 (`/opt/homebrew/bin/trivy`), `trivy fs --scanners vuln,secret,misconfig .` on
`work/`, without `.build/` and `checks/`. Reports: `reports/trivy-before.txt` (the accepted run 1c tree)
and `reports/trivy-after.txt` (the final tree of run 2). The software bill of materials is
`reports/sbom.cdx.json` (CycloneDX, made by Trivy).

| Scan | Targets found | Vulnerabilities (HIGH / CRITICAL / other) | Secrets | Misconfigurations |
|---|---|---|---|---|
| Before | Package.resolved (swift) | 0 / 0 / 0 | 0 | not applicable (no IaC files) |
| After | Package.resolved (swift) | 0 / 0 / 0 | 0 | not applicable (no IaC files) |

No HIGH or CRITICAL finding, so none needs a reason. The only dependency is swift-argument-parser
1.8.2, pinned by revision in Package.resolved.

## Entitlements

The app and `focus` run outside the App Sandbox (ADR-001, D45), with the hardened runtime, signed with a
local certificate. No library validation, JIT or debugging exception is set.

| Program | Entitlement | Reason |
|---|---|---|
| Quadrant.app | `com.apple.security.personal-information.calendars` | My day shows the events of the chosen calendars (US-12). Read only; asked in the first run or in the settings. |
| Quadrant.app | `com.apple.security.personal-information.photos-library` | The photo of the day from one album (US-02). Read only; asked in the first run or in the settings. |
| `focus` | `com.apple.security.personal-information.calendars` | `focus day` lists the events when access was already given; it never asks. |

The handoff pastes with a key event, so macOS asks for the accessibility permission at its first use. The
app uses it only for that one Command-V, and only while Warp is in front.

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

## Measures in the app

- Input from outside (links, board files, answers of web services) is checked like typed input. A
  `quadrant://` link only opens a task or Home; it never writes.
- The handoff text marks the task as data between two lines with a random token, control and format
  characters are removed, and Quadrant never sends Return: the user sees the text first (NAT-18).
- The Warp launch configuration holds no task text. It and the ready marker are removed afterwards.
- The clipboard text of a failed handoff is for this Mac only and is cleared after 120 s when it is unchanged.
- Web requests go to four hosts (two of Open-Meteo, two of Wikimedia) over HTTPS, in an ephemeral session, with coordinates of one decimal and no
  personal data. Bodies are limited to 256 KB (weather) and 10 MB (photo). Images come from one named host.
- Logs hold ids and error classes only. VoiceOver records of the test mode hold only the length of a text.
- The hotkey is registered with the system; the app never watches the keyboard.
