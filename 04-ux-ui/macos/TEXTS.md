# Quadrant: macOS texts (step 4)

Status: draft. Approver: designer (Barry). Every visible text of the macOS surfaces, by key, in English (U9). The values live in [texts.json](texts.json); this table adds where each text shows. A key ending in `.aria` is an accessibility label: it contains the visible text of the same control (NAT-13, WCAG 2.5.3), and `check_files.py` checks that. Placeholders in braces are filled by the app: `{title}`, `{board}`, `{date}`, `{time}`, `{start}`, `{end}`, `{count}`, `{minutes}` and so on; `{when}` is the time alone for today, else the date and time, both in the locale format.

Rules for the texts: short sentences; say what happened and what to do; never blame; name the task, the board or the field the text is about; no em or en dashes; times as "09:15 to 09:45"; dates and times in the system locale format; one and many as separate keys (`.one`, `.other`).

Count: 424 keys.

| Key | Text | Where |
|---|---|---|
| `app.name` | Quadrant | MB1, SF3 window title |
| `common.retry` | Try again | shared |
| `common.discard` | Discard change | shared |
| `common.cancel` | Cancel | shared |
| `common.dismiss.aria` | Dismiss notice: {notice} | SF1 E4 notices |
| `common.saving` | Saving | shared |
| `common.saving.aria` | {title}, saving | shared |
| `common.unsaved` | Unsaved | shared |
| `common.unsaved.aria` | Unsaved: press Return to save, Escape to undo | shared |
| `common.unsaved.description.aria` | Unsaved: press Command-Return to save, Escape to undo | V3 E3 beside E4 |
| `common.loading` | Loading your boards | shared |
| `common.continue` | Continue | shared |
| `common.notNow` | Not now | shared |
| `common.showInFinder` | Show in Finder | shared |
| `common.openSettings` | Open Settings | shared |
| `common.chooseBoards` | Choose boards | shared |
| `menubar.icon.aria` | Quadrant | MB1 |
| `menubar.notices.one.aria` | Quadrant, 1 notice waits | MB1 |
| `menubar.notices.other.aria` | Quadrant, {count} notices wait | MB1 |
| `menubar.timer` | {minutes} min | MB1 |
| `menubar.timer.aria` | Quadrant, {phase}, {minutes} min left | MB1 |
| `menubar.timer.paused` | Paused | MB1 |
| `menubar.timer.paused.aria` | Quadrant, timer Paused by another app | MB1 |
| `menubar.timerNotices.aria` | Quadrant, {phase}, {minutes} min left, {count} notices wait | MB1 |
| `nav.home` | Home | SF1, SF2 header |
| `nav.matrix` | Matrix | SF1, SF2 header |
| `nav.day` | My day | SF1, SF2 header |
| `nav.refresh.aria` | Refresh | SF1, SF2 header |
| `nav.more.aria` | More actions | SF1, SF2 header |
| `menu.refresh` | Refresh | SF1 E3 more menu, MB1 right-click |
| `menu.pomodoro` | Start Pomodoro | SF1 E3 more menu, MB1 right-click |
| `rowMenu.focusNow` | Start focus now | P1 R9, V4 E14 |
| `item.focusNow` | Start focus now | V3 E21 |
| `menu.done` | Done tasks | SF1 E3 more menu, MB1 right-click |
| `menu.detach` | Open in window | SF1 E3 more menu, MB1 right-click |
| `menu.settings` | Settings… | SF1 E3 more menu, MB1 right-click |
| `menu.quit` | Quit Quadrant | SF1 E3 more menu, MB1 right-click |
| `home.pomodoro` | Pomodoro | V1 Home |
| `home.pomodoro.aria` | Start a Pomodoro: {focus} min focus, {break} min break | V1 Home |
| `home.nothingUrgent` | Nothing on your home list right now. | V1 Home |
| `waiting.title` | Waiting on me ({count}) | V1 E8 Waiting on me |
| `waiting.since` | {source}, since {time} | V1 E8 Waiting on me |
| `waiting.more` | {count} more | V1 E8 Waiting on me |
| `waiting.less` | Show fewer | V1 E8 Waiting on me |
| `waiting.makeTask` | Task | V1 E8 Waiting on me |
| `waiting.makeTask.help` | Make it a task on one of your boards | V1 E8 Waiting on me |
| `waiting.done` | Done | V1 E8 Waiting on me |
| `waiting.done.help` | Take it off this list. It comes back when it still waits after a day. | V1 E8 Waiting on me |
| `waiting.done.aria` | Done, take off the list: {title} | V1 E8 Waiting on me |
| `waiting.doneLine` | Done: {title} | V1 E8 Waiting on me |
| `waiting.undo` | Undo | V1 E8 Waiting on me |
| `waiting.notKept` | Done could not be saved, so the item is back on the list. | V1 E8 Waiting on me |
| `waiting.makeTask.aria` | Make it a task: {title} | V1 E8 Waiting on me |
| `waiting.stale` | {source}: not checked since {time} | V1 E8 Waiting on me |
| `waiting.never` | {source}: not checked yet | V1 E8 Waiting on me |
| `waiting.unreadable` | The waiting-on-me list cannot be read. | V1 E8 Waiting on me |
| `settings.waitingFile` | Waiting-on-me list | SF3 Home, E34 |
| `settings.waitingFile.remove` | Remove | SF3 Home, E34 |
| `settings.refuse.waiting` | {file} is not a waiting-on-me list. The old choice stays. | SF3 E34, E28 |
| `home.noBoardsShown` | No boards are shown. | V1 E7, V2 E8 |
| `home.weather.aria` | Weather in {place}: {temperature}, {conditions}. Today {low} to {high} | V1 Home |
| `home.weather.now` | {temperature}, {conditions} | V1 Home |
| `home.weather.today` | Today {low} to {high} | V1 Home |
| `home.weather.asOf` | As of {time} | V1 Home |
| `home.weather.asOf.aria` | Weather in {place}: {temperature}, {conditions}. Today {low} to {high}, as of {time} | V1 Home, old weather |
| `home.photo.aria` | Photo of the day | V1 Home |
| `home.photo.wikimedia` | Wikimedia picture of the day | V1 Home |
| `home.photo.nasa` | NASA Astronomy Picture of the Day | V1 E1 credit |
| `row.done.aria` | Mark {title} as done, {state} | P1 task row (V1, V2, V5) |
| `row.board` | {board} | P1 task row (V1, V2, V5) |
| `row.due` | {date} | P1 task row (V1, V2, V5) |
| `row.noDate` | No date | P1 task row (V1, V2, V5) |
| `row.overdue` | Overdue | P1 task row (V1, V2, V5) |
| `row.overdue.aria` | Overdue, due {date} | P1 task row (V1, V2, V5) |
| `row.inProgress` | In progress | P1 task row (V1, V2, V5) |
| `row.onDay` | My day {time} | P1 task row (V1, V2, V5) |
| `row.onDay.aria` | On my day today at {time} | P1 task row (V1, V2, V5) |
| `row.date.aria` | Due date {date}, change | P1 task row (V1, V2, V5) |
| `row.date.none.aria` | No date, change due date | P1 task row (V1, V2, V5) |
| `rowMenu.open` | Open | P1 R9 context menu |
| `rowMenu.markDone` | Mark as done | P1 R9 context menu |
| `rowMenu.moveTo` | Move to | P1 R9 context menu |
| `rowMenu.unsorted` | Unsorted | P1 R9 context menu |
| `rowMenu.sendToDay` | Send to my day | P1 R9 context menu |
| `rowMenu.takeOffDay` | Take off my day | P1 R9 context menu |
| `rowMenu.sendToClaude` | Send to Claude Code | P1 R9 context menu |
| `rowMenu.changeDate` | Change date… | P1 R9 context menu |
| `date.clear` | No date | P3 date picker, V3 E5, SF4 E3 |
| `date.today` | Today | P3 date picker, V3 E5, SF4 E3 |
| `horizon.hidden.one` | 1 later task hidden. Show | P11 hidden-count line (V1 E5, V2 E6) |
| `horizon.hidden.one.aria` | 1 later task hidden. Show it | P11 hidden-count line (V1 E5, V2 E6) |
| `horizon.hidden.other` | {count} later tasks hidden. Show | P11 hidden-count line (V1 E5, V2 E6) |
| `horizon.hidden.other.aria` | {count} later tasks hidden. Show them | P11 hidden-count line (V1 E5, V2 E6) |
| `horizon.switched` | Showing all dates for now. Hide later tasks | P11 hidden-count line |
| `horizon.switched.aria` | Showing all dates for now. Hide later tasks again | P11 hidden-count line |
| `horizon.chip.saved` | Up to {horizon} | V2 E2 |
| `horizon.chip.all` | All dates | V2 E2 |
| `horizon.chip.switched` | All dates, for now | V2 E2 |
| `horizon.all` | all dates | V2 E2, SF3 E4 |
| `horizon.week` | next week | V2 E2, SF3 E4 |
| `horizon.month` | next month | V2 E2, SF3 E4 |
| `horizon.quarter` | next 3 months | V2 E2, SF3 E4 |
| `matrix.board` | Board: {board} | V2 Matrix |
| `matrix.board.aria` | Board: {board}, choose another board | V2 Matrix |
| `matrix.unsorted` | Unsorted | V2 E4, V3 E8 |
| `matrix.quadrant.count` | {label}, {count} | V2 Matrix |
| `matrix.quadrant.empty` | Drop tasks here | V2 Matrix |
| `matrix.allBoards` | All boards ({count}) | V2 E1 |
| `matrix.emptyBoard` | This board has no open tasks. | V2 Matrix |
| `board.unreadableLine` | Some lines of {board} cannot be read. They stay in the file as they are. | V2 E5 board state line |
| `board.unreadable` | {board} cannot be read, so Quadrant does not change it. | V2 E5 board state line |
| `board.downloading` | {board} is downloading from iCloud Drive. | V2 E5 board state line |
| `board.offline` | {board} is not available offline. | V2 E5 board state line |
| `board.capacity` | {board} holds {count} tasks, more than the 500 Quadrant is made for. It may be slower. | V2 E5 board state line |
| `item.back` | Back | V3 Item view |
| `item.back.aria` | Back to {view} | V3 Item view |
| `item.title` | Title | V3 Item view |
| `item.description` | Description | V3 Item view |
| `item.due` | Due date | V3 Item view |
| `item.state` | State | V3 Item view |
| `state.open` | Open | V3 E6 |
| `state.inProgress` | In progress | V3 E6 |
| `state.done` | Done | V3 E6 |
| `item.board` | Board | V3 Item view |
| `item.quadrant` | Quadrant | V3 Item view |
| `item.duration` | Duration | V3 Item view |
| `duration.none` | None | V3 E9, SF4 E4 |
| `duration.minutes` | {minutes} min | V3 E9, SF4 E4 |
| `duration.other` | Other… | V3 E9, SF4 E4 |
| `duration.otherField` | Minutes | V3 E9 Other… popover, SF4 E4 |
| `item.subtasks` | Subtasks | V3 Item view |
| `item.addSubtask` | Add subtask | V3 Item view |
| `item.removeSubtask` | Remove subtask: {text} | V3 E10 remove button |
| `item.links` | Links | V3 Item view |
| `item.addLink` | Add link | V3 Item view |
| `item.removeLink` | Remove link: {text} | V3 E11 remove button |
| `item.notes` | Notes | V3 Item view |
| `item.addNote` | Add note | V3 Item view |
| `item.removeNote` | Remove note: {text} | V3 E12 remove button |
| `item.added` | Added {date} | V3 Item view |
| `item.saveHint` | Return saves, Escape undoes. | V3 Item view |
| `item.saveHint.description` | Command-Return saves, Escape undoes. | V3 Item view |
| `item.sendToDay` | Send to my day | V3 Item view |
| `item.myDay` | On my day | V3 E20 |
| `item.sendToClaude` | Send to Claude Code | V3 Item view |
| `item.sendToClaude.busy` | Starting Claude Code… | V3 Item view |
| `item.conflict` | {title} was also changed by {writer}. Which version stays? | V3 Item view |
| `item.conflict.mine` | Keep my version | V3 Item view |
| `item.conflict.theirs` | Use the other version | V3 Item view |
| `item.doneOutside` | {title} was completed by {writer}. | V3 Item view, task done or gone outside |
| `item.goneOutside` | {title} was moved or removed by {writer}. | V3 Item view, task done or gone outside |
| `refuse.title.length` | Title: at most 200 characters. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.title.empty` | Title: a title is needed. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.title.lineBreak` | Title: one line only, without line breaks. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.description.length` | Description: at most 4,000 characters. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.notes.length` | Notes: at most 50 notes of 1,000 characters. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.links.scheme` | Links: only http and https links can be added. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.links.length` | Links: at most 20 links of 2,048 characters. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.subtasks.length` | Subtasks: at most 50 subtasks of 200 characters. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.duration.range` | Duration: 1 to 1,440 minutes. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.control` | {field}: control characters cannot be saved. | V3 E14, SF4 E8, SF7 E5 |
| `refuse.quick.limit` | Quick items: at most 50 on one day. | SF7 E5 |
| `handoff.error.noStart` | Claude Code did not start within {seconds} seconds, so nothing was pasted. | V3 E18 |
| `handoff.error.warp` | Warp could not be opened, so nothing was pasted. | V3 E18 |
| `handoff.error.folder` | The folder for Claude Code, {folder}, does not exist, so nothing was pasted. Choose another one in Settings. | V3 E18 |
| `handoff.error.trust` | Claude Code first asks whether to trust {folder}, so nothing was pasted. Answer it in Warp, then press Command V. | V3 E18 |
| `settings.handoffFolder` | Folder for Claude Code | SF3 Boards, E33 |
| `handoff.error.length` | The task text is longer than {max} characters, so it was not pasted. | V3 E18 |
| `handoff.error.permission` | macOS does not allow Quadrant to paste. Turn on Quadrant in System Settings, Privacy and Security, Accessibility. | V3 E18 |
| `handoff.error.notFront` | Warp was not in front, so nothing was pasted. | V3 E18 |
| `handoff.clipboard` | The task text is on the clipboard of this Mac for 2 minutes. | V3 E18 |
| `day.today` | Today | V4 My day |
| `day.previous.aria` | Previous day, {date} | V4 My day |
| `day.next.aria` | Next day, {date} | V4 My day |
| `day.addQuick` | Add quick item | V4 My day |
| `day.calendarOff` | Calendar access is off. Turn it on in System Settings, Privacy and Security, Calendars. | V4 My day |
| `day.calendarGone` | The calendar {calendar} is no longer available. Choose calendars in Settings. | V4 My day |
| `day.stintMissing` | Stint is not installed. Focus timers need Stint. | V4 My day |
| `day.allDay` | All day | V4 My day |
| `day.event.aria` | {title}, {calendar}, {start} to {end}, calendar event | V4 My day |
| `day.event.calendar` | {calendar} | V4 My day |
| `day.entry.time` | {start} to {end} | V4 My day |
| `day.entry.board` | {board} | V4 My day |
| `day.entry.done` | Done | V4 My day |
| `day.overlap` | Overlaps | V4 My day |
| `day.overlap.aria` | Overlaps another item | V4 My day |
| `day.quick.aria` | {title}, quick item, {start} to {end} | V4 My day |
| `dayMenu.open` | Open task | V4 E14 |
| `dayMenu.moveTo` | Move to… | V4 E14 |
| `dayMenu.resize` | Change length… | V4 E14 |
| `dayMenu.takeOff` | Take off my day | V4 E14 |
| `dayMenu.removeQuick` | Remove | V4 E14 |
| `dayMenu.renameQuick` | Edit… | V4 E14 |
| `dayMenu.arm` | Arm focus | V4 E14 |
| `dayMenu.disarm` | Disarm | V4 E14 |
| `dayMenu.armAgain` | Arm again | V4 E14 |
| `editor.quick.title` | New quick item | SF7 Day item editor |
| `editor.rename.title` | Quick item | SF7 Day item editor |
| `editor.field.notes` | Notes | SF7 Day item editor |
| `editor.move.title` | Move to | SF7 Day item editor |
| `editor.resize.title` | Change length | SF7 Day item editor |
| `editor.field.title` | Title | SF7 Day item editor |
| `editor.field.start` | Start | SF7 Day item editor |
| `editor.field.length` | Length | SF7 Day item editor |
| `editor.add` | Add | SF7 Day item editor |
| `editor.save` | Save | SF7 Day item editor |
| `editor.move` | Move | SF7 Day item editor |
| `editor.set` | Set | SF7 Day item editor |
| `arm.unarmed` | Not armed | V4 E10 tomato control |
| `arm.unarmed.aria` | Arm focus for {title}: Not armed | V4 E10 tomato control |
| `arm.armed` | Armed | V4 E10 tomato control |
| `arm.armed.aria` | Focus for {title}: Armed. Click to disarm | V4 E10 tomato control |
| `arm.requested` | Starting | V4 E10 tomato control |
| `arm.requested.aria` | Focus for {title}: Starting | V4 E10 tomato control |
| `arm.waiting` | Waiting | V4 E10 tomato control |
| `arm.waiting.aria` | Focus for {title}: Waiting for the running timer. Click to disarm | V4 E10 tomato control |
| `arm.running` | Running | V4 E10 tomato control |
| `arm.running.aria` | Focus for {title}: Running | V4 E10 tomato control |
| `arm.missed` | Missed | V4 E10 tomato control |
| `arm.missed.aria` | Focus for {title}: Missed. Click to arm again | V4 E10 tomato control |
| `arm.ended` | Ended | V4 E10 tomato control |
| `arm.ended.aria` | Focus for {title}: Ended. Click to arm again | V4 E10 tomato control |
| `timer.focus` | Focus | V4 E2 timer strip |
| `timer.break` | Break | V4 E2 timer strip |
| `timer.left` | {minutes} min left | V4 E2 timer strip |
| `timer.paused` | Paused by another app | V4 E2 timer strip |
| `timer.noTask` | Timer without a task | V4 E2 timer strip |
| `timer.task` | {title} | V4 E2 timer strip |
| `timer.stop` | Stop | V4 E2 timer strip |
| `timer.stop.aria` | Stop the timer | V4 E2 timer strip |
| `timer.aria` | {phase}, {minutes} min left, {task} | V4 E2 timer strip |
| `done.title.one` | Done in the last hour | V5 Done tasks |
| `done.title.other` | Done in the last {hours} hours | V5 Done tasks |
| `done.empty` | Nothing was completed in the last {hours} hours. | V5 Done tasks |
| `done.completedAt` | Completed {when} | V5 Done tasks |
| `done.restore` | Restore | V5 Done tasks |
| `done.restore.aria` | Restore {title} | V5 Done tasks |
| `notice.failedWrite` | {title} was not saved: {reason}. | SF1 E4 notices (P2) |
| `notice.failedSettings` | The setting was not saved: {reason}. | SF1 E4 notices (P2) |
| `notice.failedDay` | Your day was not saved: {reason}. | SF1 E4 notices (P2) |
| `reason.timeout` | the save took longer than {seconds} seconds | SF1 E4 notices, SF4 E10 |
| `reason.write` | the file could not be written | SF1 E4 notices, SF4 E10 |
| `reason.lock` | another program held the file | SF1 E4 notices, SF4 E10 |
| `reason.command` | the KB write command failed | SF1 E4 notices, SF4 E10 |
| `reason.quarantined` | the KB gate held it back. Edit the text, then save again | SF1 E4 notices, SF4 E10 |
| `notice.outsideChange` | {title} was changed by {writer}. That change was kept. | SF1 E4 notices (P2) |
| `notice.writer.unknown` | another program | SF1 E4 notices (P2) |
| `notice.gateChanged` | The KB gate changed the text on save. Stored as: {text} | SF1 E4 notices (P2) |
| `notice.conflictCopy` | iCloud Drive made a conflict copy of {board}: {file}. It is not merged. | SF1 E4 notices (P2) |
| `notice.missedSlot` | Focus for {title} did not start. Its slot {start} to {end} was missed. | SF1 E4 notices (P2) |
| `notice.stintMissing` | Stint is not installed, so focus timers cannot start. | SF1 E4 notices (P2) |
| `notice.stintFailed` | Stint could not {request}: {reason}. | SF1 E4 notices (P2) |
| `notice.stintStatusStale` | Stint's status is stale (older than 10 minutes, and Stint is not running), so no timer is counted. | SF1 E4 notices (P2) |
| `notice.stintSays` | Stint: {message} | SF1 E4 notices (P2) |
| `notice.movedToDay` | {title} moved to {day}. | SF1 E4 notices |
| `notice.timerStopped` | The timer for {title} stopped because its slot moved. | SF1 E4 notices (P2) |
| `request.start` | start the timer | SF1 E4 notices, N3 |
| `request.startTask` | start the timer for {title} | SF1 E4 notices, N3 |
| `request.stop` | stop the timer | SF1 E4 notices, N3 |
| `request.retime` | change the end of the timer for {title} | SF1 E4 notices, N3 |
| `request.status` | read the timer status | SF1 E4 notices, N3 |
| `reason.noAnswer` | no answer within 3 seconds | SF1 E4 notices, SF4 E10 |
| `reason.missing` | Stint is not installed | SF1 E4 notices, SF4 E10 |
| `reason.refused` | it refused | SF1 E4 notices, SF4 E10 |
| `reason.unreadable` | its status file cannot be read | SF1 E4 notices, SF4 E10 |
| `notice.boardGone` | {board} no longer exists, so {title} cannot be restored. It stays in the done file. | SF1 E4 notices (P2) |
| `notice.entriesLeft.untick.one` | 1 day entry left your day because {board} was hidden. | SF1 E4 notices (P2) |
| `notice.entriesLeft.untick.other` | {count} day entries left your day because {board} was hidden. | SF1 E4 notices (P2) |
| `notice.entriesLeft.backend.one` | 1 day entry left your day because the backend changed. | SF1 E4 notices (P2) |
| `notice.entriesLeft.backend.other` | {count} day entries left your day because the backend changed. | SF1 E4 notices (P2) |
| `notice.hotkey` | The capture hotkey {hotkey} is used by another app. Choose another in Settings. | SF1 E4 notices (P2) |
| `notice.commandMissing` | The {command} command cannot be found at {path}. | SF1 E4 notices (P2) |
| `notice.commandNotTrusted` | The {command} command at {path} is not a regular file owned by you, or others may change it, so Quadrant does not run it. | SF1 E4 notices (P2) |
| `notice.boardsListUnreadable` | The list of boards in the KB (boards.json) cannot be read. The boards stay as they were and nothing is written until it is fixed. | SF1 E4 notices (P2) |
| `notice.newerVersion` | {file} was written by a newer version of Quadrant. It is open read only. | SF1 E4 notices (P2) |
| `notice.stateReset` | {file} could not be read and was set aside. Quadrant uses the defaults. | SF1 E4 notices (P2) |
| `notice.duplicateId` | The id {id} was on {board} and on {otherBoard}. The task on {otherBoard} now has the id {newId}. | SF1 E4 notices (P2), passing |
| `notice.more.one` | 1 more notice | SF1 E4 notices (P2) |
| `notice.more.other` | {count} more notices | SF1 E4 notices (P2) |
| `notice.more.aria.one` | 1 more notice, show it | SF1 E4 notices (P2) |
| `notice.more.aria.other` | {count} more notices, show them | SF1 E4 notices (P2) |
| `first.welcome.title` | Welcome to Quadrant | V6 First run |
| `first.welcome.body` | Quadrant reads your boards from one folder. Choose the folder of your knowledge base, the one with boards.json, or use a folder in iCloud Drive. | V6 First run |
| `first.chooseFolder` | Choose folder… | V6 First run |
| `first.useICloud` | Use iCloud Drive folder | V6 First run |
| `first.kbFound.one` | {folder} holds boards.json with 1 board. Use it as your knowledge base? | V6 First run |
| `first.kbFound.other` | {folder} holds boards.json with {count} boards. Use it as your knowledge base? | V6 First run |
| `first.confirmKB` | Use knowledge base | V6 First run |
| `first.notKB` | {folder} has no boards.json, so it is not a knowledge base folder. | V6 First run |
| `first.chooseAgain` | Choose another folder | V6 First run |
| `first.noKB` | No knowledge base was chosen. Quadrant can keep your boards in a folder in iCloud Drive. | V6 First run |
| `first.kbCommand` | Choose the KB write command. Quadrant writes your boards only through it. | V6 First run |
| `first.chooseFile` | Choose file… | V6 First run |
| `first.untrusted` | {file} is not a regular file owned by you, or others may change it, so Quadrant does not trust it. Choose another file. | V6 First run |
| `first.calendar.intro` | Quadrant can show your calendar events in My day. macOS asks for access next. | V6 First run |
| `first.calendar.choose` | Show events of these calendars | V6 First run |
| `first.photo.intro` | Quadrant can show a photo of the day from one album. macOS asks for access to Photos next. | V6 First run |
| `first.photo.choose` | Album for the photo of the day | V6 First run |
| `first.start` | Start | V6 First run |
| `first.back` | Back | V6 First run |
| `storage.noBoards.title` | No boards yet | V7 Storage states |
| `storage.noBoards.body` | Add a board as a .md file in {folder}. Quadrant shows it at once. | V7 Storage states |
| `storage.folderGone` | The folder {folder} cannot be found. | V7 Storage states |
| `storage.iCloudOff` | iCloud Drive is off, so the folder {folder} cannot be read. | V7 Storage states |
| `storage.chooseAgain` | Choose folder again | V7 Storage states |
| `settings.title` | Quadrant Settings | SF3 Settings |
| `settings.tab.general` | General | SF3 Settings |
| `settings.tab.boards` | Boards | SF3 Settings |
| `settings.tab.quadrants` | Quadrants | SF3 Settings |
| `settings.tab.home` | Home | SF3 Settings |
| `settings.tab.day` | Day and focus | SF3 Settings |
| `settings.tab.capture` | Capture | SF3 Settings |
| `settings.theme` | Appearance | SF3 Settings |
| `settings.theme.system` | System | SF3 Settings |
| `settings.theme.light` | Light | SF3 Settings |
| `settings.theme.dark` | Dark | SF3 Settings |
| `settings.loginItem` | Open Quadrant at login | SF3 Settings |
| `settings.horizon` | Show tasks due up to | SF3 Settings |
| `settings.restoreWindow` | Done tasks can be restored for | SF3 Settings |
| `settings.restoreWindow.unit.one` | 1 hour | SF3 Settings |
| `settings.restoreWindow.unit.other` | {hours} hours | SF3 Settings |
| `settings.poll` | Check for outside changes every | SF3 Settings |
| `settings.poll.unit` | {seconds} seconds | SF3 Settings |
| `settings.backend` | Storage | SF3 Settings |
| `settings.backend.kb` | Knowledge base | SF3 Settings |
| `settings.backend.folder` | Folder in iCloud Drive | SF3 Settings |
| `settings.folder` | Folder | SF3 Settings |
| `settings.folder.choose` | Choose… | SF3 Settings |
| `settings.kbCommand` | KB write command | SF3 Settings |
| `settings.stintCommand` | Stint command | SF3 Settings |
| `settings.boards.shown` | Show these boards | SF3 Settings |
| `settings.boards.new` | New board | SF3 Boards, E31, E32 |
| `settings.boards.add` | Add board | SF3 Boards, E31, E32 |
| `settings.boards.delete` | Delete {board} | SF3 Boards, E31, E32 |
| `settings.boards.open.one` | 1 open to-do left | SF3 Boards, E31, E32 |
| `settings.boards.open.other` | {count} open to-dos left | SF3 Boards, E31, E32 |
| `settings.boards.last` | The only board | SF3 Boards, E31, E32 |
| `settings.boards.failed` | Nothing was changed: {reason} | SF3 Boards, E31, E32 |
| `boards.delete.title` | Delete the board {board}? | SF3 Boards, E32 alert |
| `boards.delete.body` | It has no open to-dos. Its files move to the folder _archive, so nothing is erased. | SF3 Boards, E32 alert |
| `boards.delete.confirm` | Delete Board | SF3 Boards, E32 alert |
| `notice.boardDeleted` | {board} is deleted. Its files are in the folder _archive. | SF1 E4 notices |
| `settings.quadrants.label` | Label | SF3 Settings |
| `settings.quadrants.key` | Stored as | SF3 Settings |
| `settings.quadrants.onHome` | On Home | SF3 Settings |
| `settings.quadrants.add` | Add quadrant | SF3 Settings |
| `settings.quadrants.remove` | Remove quadrant | SF3 Settings |
| `settings.quadrants.columns` | Matrix columns in the window | SF3 Settings |
| `settings.weatherPlace` | Weather place | SF3 Settings |
| `settings.photoSource` | Photo of the day | SF3 Settings |
| `settings.photoSource.photos` | An album in Photos | SF3 Settings |
| `settings.photoSource.wikimedia` | Wikimedia picture of the day | SF3 Settings |
| `settings.photoSource.nasa` | NASA Astronomy Picture of the Day | SF3 Home, E15 |
| `settings.photoSource.off` | No photo | SF3 Home, E15 |
| `settings.album` | Album | SF3 Settings |
| `settings.calendar` | Show calendar events in My day | SF3 Settings |
| `settings.calendars` | Calendars | SF3 Settings |
| `settings.defaultBlock` | Default length on my day | SF3 Settings |
| `settings.pomodoroFocus` | Pomodoro focus | SF3 Settings |
| `settings.pomodoroBreak` | Pomodoro break | SF3 Settings |
| `settings.threshold` | No break for tasks shorter than | SF3 Settings |
| `settings.breakLength` | Break length | SF3 Settings |
| `settings.snap` | Drag snaps to | SF3 Settings |
| `settings.minLength` | Shortest item on my day | SF3 Settings |
| `settings.minutes` | {minutes} min | SF3 Settings |
| `settings.range` | ({min} to {max}) | SF3 Settings (the range of a stepper) |
| `settings.hotkey` | Capture hotkey | SF3 Settings |
| `settings.hotkey.notActive` | Not active: {hotkey} is used by another app. | SF3 Settings |
| `settings.captureBoard` | Capture to board | SF3 Settings |
| `settings.captureQuadrant` | Capture to quadrant | SF3 Settings |
| `settings.refuse.hotkey` | {hotkey} is used by another app. The old hotkey stays. | SF3 E28 |
| `settings.refuse.place` | No place called {place} was found. The old place stays. | SF3 E28 |
| `settings.refuse.album` | The album {album} no longer exists. The old photo setting stays. | SF3 E28 |
| `settings.refuse.calendar` | The calendar {calendar} no longer exists. The old choice stays. | SF3 E28 |
| `settings.refuse.range` | {setting} must be from {min} to {max}. The old value stays. | SF3 E28 |
| `settings.refuse.quadrantMax` | At most 6 quadrants. Remove one first. | SF3 E28 |
| `settings.refuse.quadrantLabel` | A label has 1 to 30 characters. | SF3 E28 |
| `settings.refuse.break` | The break must be shorter than the short-task threshold of {threshold} min. | SF3 E28 |
| `settings.refuse.home` | At least one quadrant stays on Home. | SF3 E28 |
| `settings.refuse.untrusted` | {file} is not a regular file owned by you, or others may change it, so Quadrant does not trust it. The old command stays. | SF3 E28 |
| `settings.refuse.switch` | A change waits to be saved. Save or discard it first, then switch. | SF3 E28 |
| `capture.placeholder` | New task | SF4 Capture box |
| `capture.title.aria` | New task title | SF4 Capture box |
| `capture.board` | Board | SF4 Capture box |
| `capture.date` | Date | SF4 Capture box |
| `capture.duration` | Duration | SF4 Capture box |
| `capture.target` | Saves to {board}, {quadrant} | SF4 Capture box |
| `capture.defaultGone` | The default board is not shown, so this task goes to {board}, Unsorted. | SF4 Capture box |
| `capture.noBoards` | No boards are shown, so the task cannot be saved. | SF4 Capture box |
| `capture.noStorage` | Quadrant is not set up yet, so the task cannot be saved. Open Quadrant to finish the first run. | SF4 Capture box |
| `capture.hint` | Return saves, Escape closes. | SF4 Capture box |
| `quit.title` | Quit Quadrant? | SF5 Quit warning |
| `quit.body` | A change that was not saved will be lost: {title}. | SF5 Quit warning |
| `quit.body.other` | {count} changes that were not saved will be lost: {titles}. | SF5 Quit warning |
| `quit.body.day` | A change to your day that was not saved will be lost. | SF5 Quit warning |
| `quit.body.settings` | A setting that was not saved will be lost: {setting}. | SF5 Quit warning |
| `quit.confirm` | Quit | SF5 Quit warning |
| `copy.title` | Is {file} a board or a copy? | SF6 Board or copy |
| `copy.body` | The name looks like an iCloud Drive conflict copy of {board}. Quadrant remembers your answer. | SF6 Board or copy |
| `copy.isCopy` | It is a copy | SF6 Board or copy |
| `copy.isBoard` | It is a board | SF6 Board or copy |
| `widget.small.noTask` | No focus task | W1 |
| `widget.medium.title` | Next on my day | W2 |
| `widget.medium.empty` | Nothing else on your day. | W2 |
| `widget.large.title` | Home tasks | W3 |
| `widget.large.empty` | Nothing on your home list. | W3 |
| `widget.large.more` | {count} more | W3 |
| `widget.noData` | Open Quadrant to see your tasks. | W1, W2, W3 |
| `widget.updated` | Updated {time} | W1, W2, W3 |
| `widget.timer.aria` | {task}, {phase}, {minutes} min left | W1 |
| `notif.missed.title` | Focus slot missed | N1 |
| `notif.bell.start.title` | {title} starts | N4 |
| `notif.bell.start.body` | {start} to {end} | N4 |
| `notif.bell.end.title` | {title} ends | N5 |
| `notif.bell.end.body` | It ran from {start} to {end} | N5 |
| `bell.on.aria` | Bell on for {title}: notify at start and end | V4 E16, V3 E20 |
| `bell.off.aria` | Bell off for {title} | V4 E16, V3 E20 |
| `bell.help` | Notify me when this starts and ends | V4 E16, V3 E20 |
| `notice.notificationsOff` | Notifications are off for Quadrant, so a bell cannot ring. Turn them on in System Settings > Notifications > Quadrant. | SF1 E4 notices |
| `notif.missed.body` | {title}, {start} to {end} | N1 |
| `notif.stintMissing.title` | Stint is not installed | N2 |
| `notif.stintMissing.body` | Focus for {title} could not start. | N2 |
| `notif.stintFailed.title` | Timer request failed | N3 |
| `notif.stintFailed.body` | Stint could not {request}. | N3 |
