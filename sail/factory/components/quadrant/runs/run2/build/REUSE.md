# Reuse record (REUSE-07, NAT-14)

| Capability | Reused | Notes |
|---|---|---|
| Command line parsing and help | swift-argument-parser 1.8.2 (Apple, Apache-2.0, tagged 4 Jun 2026, pinned in Package.resolved) | Options are taken as strings and checked by focus, so values get the wording of texts.json; usage errors are mapped to one line in one place (FocusCLI.usageFailure). |
| Hashing | CryptoKit SHA256 (Apple) | Task hashes (I3). |
| JSON reading | Foundation JSONSerialization | Every JSON input is validated by JSONSerialization. `OrderedJSON` keeps the key order of `boards.json` (backend order) on top of it. |
| JSON writing | Own `JSONValue` writer | Built: the output must keep the field order of I2 with `schema` first (U57); JSONSerialization and JSONEncoder do not keep the order of dynamic objects. Strings are escaped per RFC 8259. DEVIATIONS D8. |
| Dates and times | Foundation Calendar, TimeZone, ISO 8601 parsing in TimeMath | DST gaps and repeats handled by Calendar. |
| File coordination | NSFileCoordinator (folder backend), `flock` advisory locks, atomic rename | Pattern: write a temporary file, then replace (NAT-06). |
| Process spawning | posix_spawn (Darwin) | Own process group so a timed out child is killed with its children; no shell. |
| Calendar | EventKit (read the authorization status, read events) | Never requests access. |
| Logging | os.Logger with privacy markers next to the JSONL event log | Ids public, nothing else. |
| Testing | swift-testing (Apple, toolchain) | Parameterised contract suite per backend. |
| Coverage | llvm-cov via `swift test --enable-code-coverage` | tools/coverage.sh. |
| Scanning | Trivy 0.76.2 | SECURITY-SCAN.md. |

## Added for the app (run 2)

| Capability | Reused | Notes |
|---|---|---|
| Views | SwiftUI (Apple) | All pages. Drag and drop with its own transfer types. |
| Menu bar item, popover, windows, menus, panels | AppKit (Apple) | `NSStatusItem` and `NSPopover` instead of `MenuBarExtra`: DEVIATIONS D19. |
| Model observation | Observation (Apple) | One `@Observable` model. |
| File events | FSEvents (Apple) | 0.3 s latency; the poll is the fallback. |
| Global hotkey | Carbon `RegisterEventHotKey` (Apple) | The only public call that registers a hotkey exclusively and needs no accessibility permission. |
| Photos, calendars, login item, notifications | PhotoKit, EventKit, ServiceManagement, UserNotifications (Apple) | Asked for only at the step that needs them. |
| Network | URLSession (Apple), ephemeral session | Open-Meteo and Wikimedia only; no key, no account. |
| Handoff | Warp launch configuration, Claude Code | The products named in E4. |
| Signing | codesign with the local certificate | stack.sh. |
| Mutation testing | Muter 17, built from source | Under `.build/tools`, not part of the package. |

No new package: swift-argument-parser is still the only one.

Patterns: ports and adapters, anti-corruption layer (Stint, KB command), optimistic concurrency
with content hashes, write-ahead intent with compare-and-set (timer requests), command pattern (CLI).
No project reuse catalogue was among the inputs (REUSE-05 could not be checked).
