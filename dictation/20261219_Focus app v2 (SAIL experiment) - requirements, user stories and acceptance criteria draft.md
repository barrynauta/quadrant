---
title: "Focus app v2 (SAIL experiment) - requirements, user stories and acceptance criteria draft"
description: "First draft spec pack for rebuilding the Focus app from specs only with SAIL; captured by voice 19 Dec 2026, to harden on Sun 20 Dec evening."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, requirements, user-stories, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:44:29
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - requirements, user stories and acceptance criteria draft

# Focus app v2: SAIL experiment: requirements draft

Status: draft v0.1, captured by voice on 19 Dec 2026. To harden on Sun 20 Dec (evening) with SAIL.
Revised 20 Dec 2026 (Barry): contradictions with D5, D8, D10 and D13 removed; boards and refresh decided.
Scope: experiment (published on GitHub as Quadrant since 21 Dec 2026, D41). Goal: test whether SAIL (a specification-based AI lab) can build a local app from specs only, and compare the result with the existing Focus app.

## Guiding principles (replace SAIL's default DDD / MACH inputs)
- Usability first: attractive UX/UI is a primary requirement, not polish.
- Configuration over code: names, quadrants, themes, sources and timers are settings, not code changes.
- Local-first: single desktop app, local data store; tasks are read and written through a pluggable storage backend (default a markdown folder; the KB todo boards are one backend, D13).

## Domain notes
- Boards come from the storage backend; there is no fixed list. Barry's KB boards are example data only.
- Item: title, board, quadrant, date, optional duration, notes, links, subtasks, status.
- Day-view-only items: quick items not on any todo list (e.g. work meetings, entered by hand).

## User stories and acceptance criteria

### Home view (view 1)
**US-01** As Barry, I want one view showing the urgent and important items from all boards, so I see what matters first.
- AC1: Shows items tagged urgent or important from every board, with the board name visible.
- AC2: Sorted by date, earliest first; overdue items are visually highlighted.
- AC3: Empty state still looks good (see US-02).

**US-02** As Barry, I want a weather widget and a photo of the day on the home view, so it doesn't feel empty.
- AC1: Weather shows current conditions and today's forecast for the configured location (default Brussels).
- AC2: Photo source is configurable: a public photo of the day, or my own photo library (my default).
- AC3: Photo changes once a day.

**US-03** As Barry, I want a classic Pomodoro one click from the home view.
- AC1: A button on the home view (and a menu item) starts a 25/5 Pomodoro, independent of any task.
- AC2: Durations configurable.

### Matrix view (view 2)
**US-04** As Barry, I want a priority matrix per board, so I can prioritise.
- AC1: Four quadrants by default: urgent, important, follow-up, low, plus an "unsorted" strip for items without a quadrant (D5). The Eisenhower names are an optional preset.
- AC2: Quadrant names can be renamed in settings.
- AC3: Up to six quadrants can be configured; layout adapts.

**US-05** As Barry, I want items in each quadrant ordered by date and overdue ones to stand out.
- AC1: Each quadrant sorts by date ascending; undated items go last.
- AC2: Overdue items are clearly highlighted (e.g. red accent).

**US-06** As Barry, I want to edit an item's date inline in the quadrant or in the item view.
- AC1: Clicking the date opens a date picker in place.
- AC2: Change is saved to the storage backend and the quadrant re-sorts immediately.

**US-07** As Barry, I want to drag items between quadrants.
- AC1: Drag and drop moves the item; its quadrant is updated in the storage backend.

**US-08** As Barry, I want to tick off a task easily and recover it if I made a mistake.
- AC1: One click marks an item done; it disappears from the matrix and is completed in the storage backend.
- AC2: A Done view (via menu) lists completed items.
- AC3: An item can be restored from the Done view for at least 24 hours; afterwards it is cleaned up from the Done view.

### Item view
**US-09** As Barry, I want a detail view per item with rich information.
- AC1: Shows and edits title, date, board, quadrant, optional duration, notes, links and subtasks.
- AC2: Subtasks can be ticked individually.

**US-10** As Barry, I want a "Send to Claude Code" button on an item, so Claude Code can work on it.
- AC1: The button hands the item (title, notes, links, subtasks, stable task id) to Claude Code.
- AC2: The instructions tell Claude Code to ask me for confirmation when done, and only then complete the task in the storage backend.
- AC3: The app shows the completion as soon as it reaches the storage backend (US-11).

**US-11** As Barry, I want the app to pick up outside changes to the storage backend, so it always shows what Claude Code, the CLI and my other tools wrote.
- AC1: The app watches the storage backend (for the markdown folder: file system events) and shows outside changes without any action from me.
- AC2: A periodic poll runs as a fallback; interval configurable (default 1 minute).
- AC3: Manual refresh is always available.

### Day view (view 3)
**US-12** As Barry, I want a day view showing my calendar events.
- AC1: Pulls events from the configured calendar (default: personal calendar).
- AC2: Calendar choice is configurable. Work calendar is out of scope (no access from the Mac).

**US-13** As Barry, I want to put todo items onto my day.
- AC1: Drag an item from the matrix onto a time slot, or use "Send to my day" in the matrix/item view.
- AC2: An item with a duration gets that length; without one it gets a default block (30 min, configurable).

**US-14** As Barry, I want to add quick items that are not on my todo list (e.g. work meetings).
- AC1: Quick add with title, start time and duration; stored only in the day view, not in the storage backend.

**US-15** As Barry, I want to reorder and resize items on the day view.
- AC1: Drag to move an item to another time.
- AC2: Drag the edge to extend or shrink its duration.

**US-16** As Barry, I want an optional duration on todo items.
- AC1: Duration is optional (e.g. 15 min, 1 h); used when scheduling on the day view.

### Focus timer
**US-17** As Barry, I want to arm a Pomodoro on a task in the day view, so focus starts automatically.
- AC1: Each task (not calendar meetings) shows a small tomato icon; one click arms it.
- AC2: When the task's slot begins, the timer starts automatically.
- AC3: For tasks of 20 minutes or more, focus lasts the slot length minus 5 minutes, followed by a 5-minute break before the slot ends (1 h → 55 + 5; 20 min → 15 + 5). Shorter tasks get no break: the whole slot is focus time (15 min → 15 + 0). The 20-minute threshold is configurable (D10).

**US-18** As Barry, I want the timer to be cute, since it is on screen for a long time.
- AC1: The timer is a tomato character that gradually looks more tired as the focus period runs down, and rests during the break.

### Settings and look
**US-19** As Barry, I want a settings screen.
- AC1: Configures quadrant names and count, weather location, photo source, calendar, storage backend, fallback refresh interval, default block length, Pomodoro durations, short-task threshold and theme.

**US-20** As Barry, I want an attractive, themeable UI.
- AC1: At least a light and a dark theme; theme selectable in settings.
- AC2: Visual quality is a review criterion for every screen.

## Open points to harden on Sunday
- Exact data model and the storage interface (D13).
- Default weather and photo-of-the-day sources.
- What happens to an armed Pomodoro if the task is moved or resized.
- Platform/stack choice for the local app.
- Which SAIL inputs replace BPs, CDM and API conventions (requirements, UX guidelines, config schema).
