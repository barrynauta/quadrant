---
title: "Focus app v2 (SAIL experiment) - decisions: Claude Code handoff and short-task break"
description: "Decisions 19 Dec 2026: Claude Code handoff via Warp tab with pasted text (Enter = confirmation); no Pomodoro break for tasks under 20 minutes; security review notes."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, decision, security, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:53:24
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - decisions: Claude Code handoff and short-task break

# Focus app v2: decisions: Claude Code handoff and short-task break

Decided by Barry on 19 Dec 2026, after the security review.

## Claude Code handoff (updates US-10)
- Single-user app: Barry owns the board, so what he sends to Claude Code is his own input. No heavy sandboxing of Claude Code.
- Cheap guard kept because other channels can also write tasks (Shortcuts, Siri, the markdown folder, Claude Code itself): **preview before sending**.
- Mechanism: the button opens a new Warp terminal tab, starts Claude Code and pastes the task text, but does **not** press Enter. Barry reads it; his Enter is the confirmation.
- This also avoids the sandbox problem: Warp does the launching, not the app.
- New AC for US-10: text is pasted, never auto-submitted.

## Pomodoro on short tasks (updates US-17 AC3)
- Tasks shorter than **20 minutes**: no break, the whole slot is focus time.
- Tasks of 20 minutes or more: focus = slot minus 5 minutes, then a 5-minute break.
- The 20-minute threshold should be configurable (configuration over code).

## Other security notes (proposals)
- API keys (e.g. weather) in the Keychain.
- Do not log task contents.
