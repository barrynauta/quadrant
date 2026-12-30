---
title: "Focus app v2 (SAIL experiment) - requirement change: calendar inclusion configurable"
description: "Amendment to the Focus app v2 requirements draft (19 Dec): calendar events in the day view become optional and configurable."
type: note
project: "personal"
date: 2026-12-20
tags: [sail, focus-app, requirements, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-20T11:36:30
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - requirement change: calendar inclusion configurable

# Requirement change: calendar inclusion configurable

Amends: "Focus app v2 (SAIL experiment) - requirements, user stories and acceptance criteria draft" (19 Dec 2026), US-12 and US-19. Stated by Barry on 20 Dec 2026, to merge during Sunday evening's hardening session.

## Change
Including calendar events in the day view must be configurable, not always on.

## Proposed wording

**US-12** As Barry, I want to choose whether the day view shows my calendar events, and which calendars.
- AC1 (new): Calendar inclusion can be switched on or off in settings. When off, the day view shows only scheduled todo items and quick items.
- AC2 (revised): When on, events come from the configured calendar(s) (default: personal calendar). One or more calendars can be selected. The work calendar is out of scope (no access from the Mac).
- AC3 (new): Changing the setting takes effect on the next refresh without a restart. Todo items already placed on the day are not affected.

**US-19** settings list: add "calendar inclusion (on/off) and calendar selection".

## Open point
- Default on first run: on (personal calendar) or off until a calendar is connected?
