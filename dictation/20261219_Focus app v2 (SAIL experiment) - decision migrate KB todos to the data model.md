---
title: "Focus app v2 (SAIL experiment) - decision: migrate KB todos to the data model"
description: "Decision 19 Dec 2026: rework the existing KB todo boards and tooling to match the Focus app v2 data model, not the other way round."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, data-model, decision, migration, todo, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:59:30
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - decision: migrate KB todos to the data model

# Focus app v2: decision: migrate the KB todos to the data model

Decided by Barry on 19 Dec 2026. Reverses the proposal in "data model validated against KB todo boards" to keep the KB format and adapt the app to it.

## Decision
- The Focus app v2 data model is leading. The existing KB todo boards and the tools around them are reworked to match it.

## What the migration touches
- All board files and the done files.
- Tools that read or write todos: the KB tools that add, complete, reschedule and list todos, todo-quadrant (quadrant.py, archive_done.py), the morning brief, the nightly pass and any session-end hooks writing todo lines.

## Approach (proposal)
1. Fix the model first (fields, file format, id, date format, bucket set).
2. Back up all board files.
3. Write a migration script; run it as a dry run and review the diff per board.
4. Update the tools to the new format, with their tests, in the same change.
5. Migrate, then check that every open task is still there (count per board before and after).

## Open
- Bucket set: keep the four KB buckets (urgent, important, follow-up, low) as the model's default, or move the KB to Eisenhower?
- Loose dates ("January 2027", ranges, "daily"): how to convert.
