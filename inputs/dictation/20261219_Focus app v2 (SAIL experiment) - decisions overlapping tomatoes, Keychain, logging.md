---
title: "Focus app v2 (SAIL experiment) - decisions: overlapping tomatoes, Keychain, logging"
description: "Decisions 19 Dec 2026: overlapping armed tomatoes (first keeps running, second waits); API keys in Keychain; no logging of task contents."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, decision, security, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:56:07
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - decisions: overlapping tomatoes, Keychain, logging

# Focus app v2: decisions: overlapping tomatoes, Keychain, logging

Agreed by Barry on 19 Dec 2026. Closes the open point in "decision: overlapping day-view items" and turns the security proposals into requirements.

## Overlapping armed tomatoes (new AC for US-17)
- If two overlapping tasks both have an armed tomato, the one that started first keeps running; the second waits and starts when the first ends (if its slot is still running).

## Security (agreed)
- API keys and tokens (e.g. weather) are stored in the macOS Keychain, never in settings files or the markdown folder.
- The app does not log task contents (titles, descriptions, notes); logs hold only technical events and ids.
