---
title: "Focus app v2 (SAIL experiment) - decisions: open questions"
description: "Decisions 20 Dec 2026 on the open questions: one file per board, stable id, merge by id, Done view, EventKit, CLI first, tomato follows task, loose dates, Open-Meteo, photos, no paid Apple account."
type: note
project: "personal"
date: 2026-12-20
tags: [sail, focus-app, decision, data-model, experiment]
source: manual
captured: 2026-12-20T15:40:00
captured_via: Claude chat
---

# Focus app v2 (SAIL experiment) - decisions: open questions

Decided by Barry on 20 Dec 2026, before step 1. Closes the open points in PREP.md, the data model notes and the requirements draft.

## Data model and storage
- **Markdown backend:** one file per board; the board is the file the tasks live in (not a field). Children indented under the task (D3).
- **Stable id:** every task gets a hidden stable id (e.g. a trailing `<!-- id:… -->`), written on first edit. Needed for the Claude Code handoff, the CLI and merging.
- **Not added to the model:** an "in progress" status and the created date and source. The model keeps open and done only.
- **Conflicts:** before writing, the app re-reads the board file and merges per task id. If the same task changed on both sides, the outside change wins and the app shows a notice.
- **Done view:** reads the done file as well; restoring within 24 hours moves the task back from the done file to its board.

## Integrations and behaviour
- **Calendar (US-12):** read through macOS Calendar (EventKit), with the calendar account added on the Mac; no sign-in in the app, no API keys.
- **Claude Code completion (US-10):** Claude Code completes a task through the CLI (e.g. `focus done <id>`), the same path for every backend.
- **CLI (US-27):** built before the Mac app, as the first end-to-end check of the data model and storage, and as the black-box test seam (PREP gap E3).
- **Armed tomato on a moved or resized task:** the tomato follows the task. It is re-armed for the new slot; if it is already running, its end time moves with the slot.

## Dates, sources, account
- **Loose dates in the migration** ("January 2027", ranges, "daily"): left undated and listed for Barry to fix by hand (as in the migration brief).
- **Weather (US-02):** Open-Meteo (free, no key, no account).
- **Photo (US-02):** default is Barry's own Apple Photos library (PhotoKit); Wikimedia picture of the day can be added as a configurable source.
- **No paid Apple Developer Program membership.** Design without it:
  - Sync goes through an **iCloud Drive folder**: the markdown folder lives in iCloud Drive (no CloudKit entitlement). App state (settings, day-view quick items, armed timers) stays local.
  - The **iOS widget is not a native WidgetKit app**: it is built as a Claude artifact turned into a Home Screen widget in the Claude iPhone app (Claude's artifact-to-widget capability). No iOS host app and no paid membership needed. Phasing for this version: CLI, Mac app (menu bar and detachable window), macOS widget, iOS widget through Claude.
  - No WeatherKit, no CloudKit, no notarisation: local signing for personal use.

## Experiment success criteria (SAIL versus the current Focus Board)
- **Coverage:** every acceptance criterion has a test; at least **95%** pass at the first factory gate.
- **Interventions:** count each time Barry steps in outside the planned approval gates.
- **Spec stability:** count writer questions and ADRs after step 1 is approved.
- **Engine fit:** which of E1 to E7 had to be built (how much SAIL still depends on its default inputs).
- **Real use:** one week of daily use against the Focus Board: defects and things missed.
- **Cost:** agent calls and hours from dictation to a running app.

## Performance targets
- Quick capture: hotkey to saved in under 3 seconds (US-26).
- Menu bar click to a usable popover: under 1 second.
- A board with 2,000 tasks opens and sorts in under 200 ms.
- An outside file change shows in the app within 2 seconds.
- A tomato's end time is right to within 1 second after sleep, wake or an app restart.

## Impact on the spec pack
- D1 changes: "iCloud" now means an iCloud Drive folder, not CloudKit. The iOS widget stays in scope, built through Claude.
- US-24 changes: AC1 stays; AC2 becomes "data comes through Claude (the widget artifact reads the tasks through Claude on Barry's phone)"; tapping an item opens the widget artifact, not the Mac app. The iOS widget is built outside the SAIL factory, so it is not part of the factory build or its tests.
- STANDARDS.md (proposed rows): STD-04 (iCloud only for the markdown folder), STD-10 (local signing instead of Developer ID and notarisation), STD-11 (drop SwiftData with CloudKit and WeatherKit; add swift-argument-parser for the CLI).
- US-02 AC1/AC2: weather from Open-Meteo; photo default Apple Photos, Wikimedia optional.
- US-27: phase 1.
- The migration brief keeps `[~]` and `(added … via …)`; with this decision those are not model fields. To settle in the migration: drop them, or keep them as free text the app ignores.

## To verify
- Checked 20 Dec 2026: a Claude iPhone widget cannot read a folder (iCloud Drive or otherwise) and cannot reach programs on the Mac. So the iOS widget reads the KB backend through Claude on Barry's phone. The migration (D4) must make the phone side return the new fields (id, due, est). The widget may need a manual refresh instead of loading by itself; that item for the phone side is outside the factory.
- A macOS widget (WidgetKit extension) shares data with the app through an App Group. Check that this works when signed with a free (personal team) account before relying on phase 3 of the Mac track.
