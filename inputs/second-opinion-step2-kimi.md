# Second opinion on the step 2 architecture draft (Kimi K2.7 Code, 21 Dec 2026)

A blind review by a non-Claude model: it saw only ARCHITECTURE.md, ADR-001 and REQUIREMENTS.md, no answers or verdicts. Model `kimi-k2.7-code` with reasoning, through Ollama Cloud, about 0.08 USD. The text below is the model's answer, unedited except that its dashes are replaced by commas.

## Top 10 findings, ranked by impact

1. **ADR-001 / AD-02: Unsandboxing the whole app is the wrong first move.**  
   Making the app non-sandboxed just so it can spawn `focus`/`stint` and post a Cmd-V Accessibility event exposes all of Barry’s files and UI to a compromise and breaks baseline NAT-10 before any spike.  
   **Fix:** Keep the app sandboxed and isolate the privileged operations in a tiny `SMAppService` helper over XPC; approve the ADR only if the spike proves a helper is impossible.

2. **I7 / AD-30 / FLOW.07: The Claude Code handoff is built on undocumented, fragile mechanics.**  
   It depends on Warp’s private launch-config folder, a ready marker, and a focused Accessibility paste that will often miss the right surface or fail silently.  
   **Fix:** Make the primary handoff “copy cleaned text + open Warp/Claude” and treat the automatic Cmd-V paste as an optional fallback, not a requirement.

3. **I6 / AD-25 / section 9: The day-plan timer assumes a Stint v2 contract that does not exist.**  
   The v1 fallbacks cannot provide the planned break end, `retime`, or task `ref` that the UX requires.  
   **Fix:** Freeze the timer design to the confirmed Stint v1 contract and either renegotiate requirements or get a written v2 commitment before coding.

4. **O1 / AD-16 / AD-35 / 6.5: App Group sharing with local signing is likely to fail.**  
   Free/ad-hoc signing often cannot create a group container, so making the widget and CLI state depend on O1 is a single point of failure.  
   **Fix:** Design for O1 failing: put shared state in `~/Library/Application Support/Quadrant` and keep the widget conditional, not a gate for CLI/app correctness.

5. **AD-07 / 4.2 / section 9: Routing every app KB write through the `focus` CLI is a costly indirection.**  
   The 2 s capture target must absorb `app → focus → KB write command → kb-gate`, and executable discovery/error propagation get harder.  
   **Fix:** Prove the full app→CLI→gate path meets FOC-R67 in the spike, otherwise let the app call the KB write command directly and reserve `focus` for external agents.

6. **AD-35 / 4.10: The widget has no timeline refresh mechanism.**  
   Reading `widget.json` is not enough; WidgetKit will not notice file changes on its own.  
   **Fix:** Trigger `WidgetCenter.shared.reloadTimelines(ofKind:)` after every write to `widget.json`.

7. **AD-08 / 6.1: `NSFileCoordinator.coordinate(writingItemAt:options: .forMerging)` is the wrong option for atomic replace.**  
   `.forMerging` is meant for coordinated read/update, not for `replaceItemAt`, and can deadlock or mis-coordinate with iCloud Drive.  
   **Fix:** Use `.forReplacing` plus an explicit content-hash compare-and-swap loop, and test it against a real iCloud Drive folder in the spike.

8. **AD-31 / 6.12: `RegisterEventHotKey` is a deprecated Carbon API.**  
   It is a poor fit for Swift 6 strict concurrency and future macOS versions, and it cannot intercept when secure input is active.  
   **Fix:** Use a modern `CGEvent` tap or a small Swift global-shortcut helper that degrades gracefully when permission is denied.

9. **AD-14 / 5.3: Conflict-copy detection by `<stem> <n>.md` is too broad.**  
   It will mislabel legitimate files as conflict copies; iCloud Drive uses specific “conflicted copy” filenames.  
   **Fix:** Detect conflicts with `NSFileVersion.unresolvedConflictVersionsOfItem(at:)` plus exact “conflicted copy” filename patterns.

10. **AD-16 / 5.4: Advisory `flock` plus separate JSON files is over-engineered shared state.**  
    A single SQLite database with WAL mode gives atomicity, merges, and CLI/app sharing with far less code.  
    **Fix:** Replace the JSON/lock store with a SQLite WAL database and generate `widget.json` only when a widget is enabled.

## Overall verdict

The document is a thoughtful and traceable design, but it cannot be coded as-is because its three highest-risk items, the unsandboxed-app decision, the Stint v2 contract assumption, and the Warp/Accessibility handoff, are all gated on unrun spikes. The storage core, line format, and CLI are solid enough to begin once the App Group/sandbox question is resolved; start with the KB backend and CLI, not the app or widget. Verdict: a builder should run the phase-0 spikes immediately, but should not commit to the app, timer, or widget integration until those spikes prove the chosen mechanisms actually work on macOS 27 with local signing.