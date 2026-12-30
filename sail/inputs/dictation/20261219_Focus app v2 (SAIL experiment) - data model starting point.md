---
title: "Focus app v2 (SAIL experiment) - data model starting point"
description: "Focus app v2 data model starting point (19 Dec 2026): task fields as in Barry's current todos; quadrant-to-task direction still open."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, data-model, decision, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:55:18
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - data model starting point

# Focus app v2: data model starting point

From the SAIL build-chain review (19 Dec 2026): the biggest gap in the spec pack is the data model. Other gaps: Mac design patterns replacing SAIL's default ones, and a visual reference (mockups).

## Decision (Barry, 19 Dec 2026)
Default task = the tasks as Barry already has them:
- title
- due date
- optional duration
- description
- quadrant location

## Open points
- **Direction of the quadrant link:** does a task carry its quadrant, or does a quadrant hold a list of its tasks? Barry thinks the quadrant may point to the task.
  - Task carries quadrant: simplest for markdown (one field per item), easy moves, sorting by date is computed.
  - Quadrant holds tasks: natural if a quadrant file lists its items, and allows manual ordering later; but moving a task touches two places.
- **Board:** a field on the task, or the file/folder the task lives in?
- **Notes, links, subtasks** (US-09): inside the description (markdown) or separate fields?
- Done state and completion timestamp (needed for the 24-hour restore window).
- Stable task id (needed for Claude Code handoff and sync).
