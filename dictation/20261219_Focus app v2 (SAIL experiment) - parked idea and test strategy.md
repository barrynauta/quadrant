---
title: "Focus app v2 (SAIL experiment) - parked idea and test strategy"
description: "End-of-day review parked as an idea (19 Dec 2026); proposed test strategy for Focus app v2 from the testing perspective."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, testing, ideas, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:50:47
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - parked idea and test strategy

# Focus app v2: parked idea and test strategy

## Parked idea (Barry, 19 Dec 2026)
- **End-of-day review:** out of scope for now, kept as an idea for a later version. Not in the requirements.

## Test strategy (testing perspective, proposal)
The acceptance criteria are a good base but too thin on time-based behaviour, which is the riskiest part.

- **Fake clock for all time logic:** overdue highlighting (around midnight), sorting by date, tomato starting when a slot begins, focus = slot minus 5 min + 5 min break, the 24-hour restore window in the Done view, sleep/wake and app restart during a running timer.
- **Edge cases to specify:** very short tasks (under 10 min: what does the break do?), overlapping day-view items, moving or resizing an item with an armed tomato, timezone or DST change, undated items.
- **Storage contract tests:** one shared suite that every backend (markdown folder, KB) must pass: create, update, move between quadrants, complete, restore, outside edits picked up, conflict handling.
- **Sync tests:** iCloud between Mac and iOS widget, including offline edits on both sides.
- **Claude Code handoff:** item handed over with all fields; completion only after confirmation; app shows it as done after the next refresh.
- **UI tests:** drag and drop between quadrants and onto the day view, resizing, quick-capture hotkey under 3 seconds.
- **Configuration tests:** renaming quadrants, 4 to 6 quadrants, switching backend, calendar, photo source and theme without restart.
- **Usability check:** a short scripted walkthrough per screen, since "attractive" is a requirement and needs a review criterion, not just a unit test.
