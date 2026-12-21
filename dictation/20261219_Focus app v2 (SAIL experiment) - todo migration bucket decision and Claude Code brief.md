---
title: "Focus app v2 (SAIL experiment) - todo migration: bucket decision and Claude Code brief"
description: "Bucket decision (keep the four KB buckets) and a ready-to-use Claude Code brief for migrating the KB todo boards to the Focus app v2 data model (19 Dec 2026)."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, data-model, migration, todo, claude-code, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T09:02:02
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - todo migration: bucket decision and Claude Code brief

# Focus app v2: todo migration: bucket decision and Claude Code brief

## Decision (Barry, 19 Dec 2026)
- Keep the four KB buckets as they are: **urgent, important, follow-up, low** (plus "unsorted" for untagged). This is how Barry uses them. They are the Focus app's default quadrants; Eisenhower is only an optional preset.

## Why not run it from the phone chat
The phone chat session has no access to the board files or to the tool code in ~/src. The migration runs in Claude Code on the Mac.

## Brief to paste into Claude Code

> Migrate my KB todo boards to the Focus app v2 task model. Read first: knowledge-base/inbox/20261219_Focus app v2 (SAIL experiment) - data model validated against KB todo boards.md and the decision notes of 19 Dec 2026.
>
> Target line format (one task, children indented):
> `- [ ] <title> #<bucket> (due YYYY-MM-DD) (est 30m) (added YYYY-MM-DD via <source>) <!-- id:<short-id> -->`
> then indented lines for description, notes, links (`- link: …`) and subtasks (`- [ ] …`).
> Status: `[ ]` open, `[~]` in progress, `[x]` done + `(done YYYY-MM-DD)`. Buckets: urgent, important, followup, low.
>
> Steps:
> 1. Back up every board file and done file with a dated suffix.
> 2. Count open tasks per board.
> 3. Write a migration script: split title and description where the line has an obvious title (bold text or the part before the first colon after the date); turn the date prefix into `(due …)` using the year of the "added" date when missing; keep `(due …)` if already there; turn inline estimates ("about 1 h", "10 to 15 min") into `(est …)`; give each task a stable id. Dates it cannot parse ("January 2027", ranges, "daily"): leave undated and list them for me.
> 4. Dry run: show the diff per board and the list of unparsed dates. Wait for my OK.
> 5. Update in the same change: the KB tools that add, complete, reschedule and list todos, todo-quadrant (quadrant.py, archive_done.py), the morning brief, the nightly pass and the session-end hook, each with tests for the new format.
> 6. Migrate, recount open tasks per board, and report any difference.
