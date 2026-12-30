---
title: "Focus app v2 (SAIL experiment) - addendum: app form and widgets"
description: "Addendum to the Focus app v2 requirements draft: menu bar app with detachable window, macOS and iOS widgets; captured 19 Dec 2026."
type: note
project: "personal"
date: 2026-12-19
tags: [sail, focus-app, requirements, user-stories, experiment, phone-capture, needs-triage]
source: manual
captured: 2026-12-19T08:45:28
captured_via: phone dictation
---

# Focus app v2 (SAIL experiment) - addendum: app form and widgets

# Focus app v2: addendum: app form and widgets

Addendum to "Focus app v2 (SAIL experiment) - requirements, user stories and acceptance criteria draft" (19 Dec 2026). Do not copy the look of the current Focus app; only the user-perspective lessons.

## User stories

**US-21** As Barry, I want the app to live in the macOS menu bar, so it is always one click away.
- AC1: A menu bar icon opens the app as a popover.
- AC2: When the menu bar is the only mode, the app has no Dock icon.

**US-22** As Barry, I want to detach the app from the menu bar into its own floating window.
- AC1: A detach action turns the popover into a normal resizable window.
- AC2: While detached, the app appears in the Dock and in Cmd-Tab and can be switched to like any other window.
- AC3: Closing the window returns the app to menu-bar-only mode; the choice and window position are remembered.

**US-23** As Barry, I want a macOS desktop / Notification Centre widget.
- AC1: Small: current focus task and the tomato timer state. Medium: next day-view items. Large: urgent and important items.
- AC2: Tapping a widget item opens the app at that item.

**US-24** As Barry, I want an iOS widget (Home and Lock Screen).
- AC1: Shows urgent and important items and the next day-view items.
- AC2: Data stays in sync with the Mac (sync mechanism to decide).

## Notes to harden on Sunday
- Suggested stack: native SwiftUI app; menu bar via MenuBarExtra, detach by switching the activation policy (accessory to regular). macOS and iOS widgets via WidgetKit share most code.
- A real iOS widget needs an iOS host app and a way to get the KB todo data to the phone (e.g. iCloud). Alternative for a quick first step: a widget for the Claude app on iPhone, which reads data through Claude, but that is not part of the Focus app itself.
- Proposed phasing: Mac app (menu bar + detach) first, macOS widget second, iOS widget last.
