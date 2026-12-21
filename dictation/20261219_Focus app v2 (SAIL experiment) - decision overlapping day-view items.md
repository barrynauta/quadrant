---
title: "Focus app v2 (SAIL experiment) - decision: overlapping day-view items"
description: "Decision 19 Dec 2026: overlapping day-view items are allowed and only get a visual warning."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, decision, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:54:13
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - decision: overlapping day-view items

# Focus app v2: decision: overlapping day-view items

Decided by Barry on 19 Dec 2026. Answers the edge case raised in the test strategy note.

## Decision (new AC for US-15)
- Overlapping items on the day view are **allowed**: it is part of reality.
- The app shows a **visual warning** on the overlapping items (e.g. side-by-side layout with an accent), nothing more: no blocking, no prompt, no automatic rescheduling.

## Still open
- If two overlapping tasks both have an armed tomato, which timer runs? (Suggestion to discuss: the one that started first keeps running; the second waits or is skipped.)
