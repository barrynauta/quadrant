# ADR-003: Move the macOS widget out of v2, share state in Application Support

## 1. Context and scope

### 1.1 Metadata

| Field | Value |
|---|---|
| Id | ADR-003 |
| Title | Move the macOS widget out of v2; the app and the CLI share their state in `~/Library/Application Support/Quadrant/` |
| Author(s) | Claude, from the phase 0 spike, for the architect |
| Date | 2026-12-22 |
| Status | Accepted (Barry, 22 Dec 2026: "yes"; D48) |
| Baseline entries affected | D44 (the widget was conditional on the App Group check, O1); D1 phasing (phase 3, macOS widget); ARCHITECTURE 2.1 phase 4; ADR-001 (the widget extension was to stay sandboxed) |
| Scope | Quadrant (Focus app v2): the app, the `focus` CLI and the widget extension |
| Evidence | `02-architecture/SPIKE.md` check S9 |

### 1.2 Problem statement and context

D44 kept the macOS widget conditional on one check: does an App Group work for the app, the widget and the CLI with local signing (O1)? A WidgetKit extension must run in the App Sandbox, so it can only read state that the app puts in a shared App Group container.

The phase 0 spike (S9, 22 Dec 2026) tested this with a probe app and a probe CLI, both signed with the local certificate "Barry Local Code Signing" and given the entitlement `com.apple.security.application-groups` = `group.be.nauta.quadrant`. Started from a terminal, both read and wrote the group container. Started as an app through LaunchServices, the write was refused ("Operation not permitted", POSIX 1). macOS only grants a group container to apps whose group id is backed by a team id or a provisioning profile. Local signing has neither (D36, STD-10).

So the widget, as designed, cannot read the app's state.

### 1.3 Scope and non-scope

Covers where the shared state lives and whether the widget is built in v2. Does not change the KB backend, the folder backend, the CLI contract or the app's own features. The iOS widget (D30) was already outside the factory.

## 2. Options

| Option | What it means | Covers | Cost and risk |
|---|---|---|---|
| A. Widget out of v2 | No widget extension in v2. The app and the CLI share `~/Library/Application Support/Quadrant/`, the state folder run 1 already uses. The menu bar app shows what the widget would have shown. | everything except the widget | none added; nothing to test that fails today |
| B. Paid Apple Developer team | A team id backs the App Group; the widget works as designed | everything | 99 USD a year, an Apple account in the build chain, signing and profiles to maintain; goes against D36 (local signing) |
| C. Sandboxed widget with a read-only file exception | The widget reads the snapshot from Application Support through a temporary-exception entitlement (`home-relative-path.read-only`) instead of an App Group | everything, if it works | not tested: WidgetKit with a temporary exception and local signing is an unknown; Apple may refuse such widgets at any macOS update |

## 3. Decision drivers

| Driver | A | B | C |
|---|---|---|---|
| Works today, tested | yes (run 1 state folder) | yes in principle, not tested here | unknown |
| Fits D36 local signing | yes | no | yes |
| Parts and contracts | fewer (no extension, no snapshot file) | as designed | as designed plus an exception |
| Value lost | the widget only; the menu bar popover covers the day view | none | none |

## 4. Decision

Option A. The widget leaves v2. The app and the `focus` CLI share their state in `~/Library/Application Support/Quadrant/`. The widget stories ([Widget] tagged) and their criteria move to a later version and do not count against v2. Option C can be tried later in its own spike if Barry still wants a widget; option B only if the build ever needs an Apple team for another reason.

## 5. Consequences

- D44: the condition is resolved as "no widget in v2". D1 phasing: phase 3 (macOS widget) is dropped from v2.
- ARCHITECTURE 2.1: phase 4 (widget) leaves the build order; AD-35 (widget timeline reload from the CLI) and the `widget.json` snapshot (FD2) are not built.
- ADR-001: its note on the sandboxed widget extension no longer applies in v2.
- Spike checks P2 (widget) fall away; P3 keeps only the CLI path part (V3).
- Run 2 builds the app without an extension target.

## 6. Approval

Proposed and accepted 22 Dec 2026 by Barry (architect): "yes" to option A. Recorded as D48.
