---
title: "Focus app v2 (SAIL experiment) - addendum: CLI front end"
description: "Addendum to the Focus app v2 requirements: a terminal (CLI/TUI) front end on the same core and data as the Mac app; captured 20 Dec 2026."
type: note
project: "personal"
date: 2026-12-20
tags: [sail, focus-app, requirements, user-stories, experiment, needs-triage]
source: manual
captured: 2026-12-20T10:14:00
captured_via: Claude chat
---

# Focus app v2 (SAIL experiment) - addendum: CLI front end

Addendum to "Focus app v2 (SAIL experiment) - requirements, user stories and acceptance criteria draft" (19 Dec 2026). Requested by Barry on 20 Dec 2026, after looking at isene/gluon and isene/scribe (Fe2O3 terminal suite), which show a task board inside a terminal next to Claude Code sessions.

## User story

**US-27** As Barry, I want a terminal (CLI/TUI) front end for the Focus board, so I can capture, pick and time tasks from the terminal where I work with Claude Code and Quack, without switching to the app.
- AC1: Runs on the same core and the same data as the Mac app (no second store); a change in the CLI shows in the app and the reverse.
- AC2: Shows the priority matrix per board (by default urgent, important, follow-up, low, plus unsorted, D5), with board selection.
- AC3: Add, move between quadrants, edit, complete and reschedule an item from the terminal.
- AC4: Select an item, add a time estimate and put it in today's day view (same flow as the app).
- AC5: Start, pause and stop a tomato for an item; the timer state is shared with the app (one running tomato, wherever started).
- AC6: Non-interactive commands with plain or JSON output (e.g. `focus add`, `focus list --json`), so Claude Code, scripts and the nightly pass can use it.
- AC7: Day view rendered as a vertical list of time blocks; no attempt to copy the app's visual timeline.

## Notes to harden on Sunday
- Scope: the CLI is a second front end, not a separate product. It is keyboard-driven by nature; this does not reopen the decision "keyboard navigation out" (D-decision of 19 Dec), which applies to the GUI only.
- Overlaps with PREP.md gap E3: "a small CLI on the same core" is already proposed as the black-box test seam for the Mac app. One CLI can serve both purposes.
- Architecture question for step 2: the CLI needs the core as a reusable package (e.g. a Swift Package with a CLI target via swift-argument-parser), so app and CLI share the data model and the storage interface.
- Phasing to decide: CLI before the GUI (cheapest end-to-end check of the data model and flows) or after the Mac app.
- Out of scope for the CLI: widgets, notifications/haptics, weather and photo of the day.
