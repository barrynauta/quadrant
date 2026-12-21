---
title: "Focus app v2 (SAIL experiment) - addendum: pluggable storage and Mac developer review"
description: "Pluggable storage requirement (markdown default, KB as one backend) and Mac developer additions to review on 20 Dec 2026."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, requirements, macos, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:48:13
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - addendum: pluggable storage and Mac developer review

# Focus app v2: addendum: pluggable storage and Mac developer review

Addendum to the Focus app v2 requirements draft (19 Dec 2026).

## Requirement stated by Barry
**US-25** As a user without Barry's knowledge base, I want the app to work with plain files, so anyone can use it.
- AC1: Storage is pluggable behind one interface.
- AC2: Default backend: a folder of markdown files (one file per board, or one per item; to decide).
- AC3: Barry's KB todo boards are one backend among others; switching backends is a setting.
- AC4: Boards, quadrants and tags are not hard-coded to the KB's boards.

## Mac developer additions (proposals, not yet agreed)
- **Sandbox vs Claude Code handoff:** a sandboxed app cannot start Claude Code directly. Options: hand off via a URL scheme / App Intent, a small helper, or write a handoff file that Claude Code picks up. Decide early: it shapes signing and distribution.
- **Distribution:** personal use, so Developer ID signing and notarization outside the App Store is enough.
- **Calendar:** read the calendar through macOS Calendar (EventKit) once the calendar account is added on the Mac, instead of a sign-in in the app. Simpler and no API keys.
- **Data and sync:** SwiftData with CloudKit for the app's own state (day-view quick items, settings, armed timers), in line with the iCloud decision. For the markdown backend: watch the folder for outside changes (file presenter / FSEvents) and handle conflicts.
- **Photos and weather:** PhotoKit for the own-photo option (permission prompt; allow choosing an album). WeatherKit for weather (needs the entitlement).
- **Timers:** Pomodoro must survive sleep/wake and app restarts (store end times, not countdowns); local notifications for start, break and end; optional sound.
- **System integration:** launch at login; global hotkey for quick capture; App Intents so Shortcuts, Siri, Spotlight and Claude can add or complete tasks.
- **Quality:** (keyboard navigation dropped, D8) VoiceOver labels, dark mode and Dynamic Type from the start; unit tests on the storage interface so every backend passes the same test suite.
