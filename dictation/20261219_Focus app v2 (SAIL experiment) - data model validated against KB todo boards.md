---
title: "Focus app v2 (SAIL experiment) - data model validated against KB todo boards"
description: "Validation of the Focus app v2 task model against the current KB todo boards (19 Dec 2026): matches, gaps and proposed mapping."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, data-model, validation, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:57:22
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - data model validated against KB todo boards

# Focus app v2: data model validated against the KB todo boards

Checked on 19 Dec 2026 against ai/TODO.md, conversations/TODO-done.md and the todo-quadrant README.

## Decision (Barry, 19 Dec 2026)
- Notes, links and subtasks live **inside the task itself** (not separate files).

## How the KB stores tasks today
- Board = one markdown file.
- Task = one checklist line: `- [ ] <date prefix>: <text> (added <date> via <source>) #tag (due YYYY-MM-DD)`.
- State: `[ ]` open, `[~]` in flight, `[x]` done with `(done <date>)`; done items are moved to TODO-done.md by archive_done.py.
- Tag = bucket: #urgent, #important, #followup, #low; untagged lands in "unsorted".

## Field by field
| Model field | KB today | Match |
|---|---|---|
| Title | First part of the line | Partly: title and description are one line |
| Description | Same line, inline | Gap: no separate description |
| Due date | Text prefix ("Mon 4 Jan", "January 2027", ranges, "daily") and sometimes `(due YYYY-MM-DD)` | Gap: two formats, often no year, not machine-safe |
| Duration | Absent (sometimes inline: "about 1 h", "10 to 15 min") | Gap |
| Quadrant | Tag on the task | Match: task carries its quadrant (supports that choice) |
| Notes / links / subtasks | Inline only | Gap: could be indented sub-bullets under the line |
| Status | `[ ]`, `[~]`, `[x]` | Model lacks "in progress" |
| Done timestamp | `(done <date>)` text, then archived | Fits the restore window, date only |
| Created / source | `(added <date> via phone/cli)` | Not in the model |
| Stable id | None: identified by text | Gap: risky for Claude Code tick-off and iCloud sync |

## Important mismatch
- The KB buckets are **not** the Eisenhower matrix: the todo-quadrant README deliberately uses a flat set (urgent, important, follow-up, low) because "waiting on someone" is a state with no Eisenhower cell. US-04 says "default Eisenhower names". Proposal: default quadrants = the four KB buckets, plus an "unsorted" strip; Eisenhower as a selectable preset.

## Proposed additions to the model
- Separate title and description; in markdown: description, notes, links and subtasks as indented lines under the checklist line.
- Machine due date `(due YYYY-MM-DD)` always present; the human prefix is display only. Allow date ranges and recurrence later, or parse as "undated" for now.
- Duration as `(est 15m)` / `(est 1h)`.
- Status: open, in progress, done.
- Hidden stable id per task, e.g. a trailing `<!-- id:… -->` comment, written on first edit.
- Keep created date and source.
- KB backend must stay compatible with todo-quadrant, the KB tools that add and complete todos and archive_done.py.
