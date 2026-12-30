# Traceability: criteria and decisions to code and tests

Run 2: the core and the CLI of run 1c with the macOS app on top. Four separate reviewer agents read
the code against each criterion; what they found was fixed afterwards and is marked "fixed after the
review". The status is the builder's own reading, not a result of the black box suite.

- Criteria in scope: 629. Out of scope of this run: 32 (phase 3, build.yaml).
- With an own test that touches the criterion, in part or in full: 418. Without one: 211 (list at the end). By DOD-03 those count as not met until the black box suite has run them.
- Not or only partly met: US-11/AC7, US-20/AC14, US-32/AC9, US-49/AC6.
- `tools/check_examples.py`: 53 of the 67 CLI examples match byte for byte, the same 53 as in run 1c. The other 14 depend on an earlier example or an unstated fixture change.

"none" under tests means no own automated test; many of those, not all, were seen by hand through the
accessibility driver (BUILD-LOG.md, run 2). Tests are in `Tests/`; the names are functions.

## Decisions

| Decision | Where | Tests |
|---|---|---|
| FD1 order of the checks | `Runner.swift` | usageErrorsComeFirstAndAreOneLine, refusalsAndFailuresGiveTheirExitCodes |
| FD2 widget | out of scope of this run | none |
| FD3 resize past the focus end | `ArmEngine.swift replan`, `DayRules.swift SlotTimes` | aRunningSlotStartsFocusAndBreak, contractOneCannotRunABreakAlone |
| FD4 grace of 5 s | `Timer.swift isEnded` | ArmEngineTests |
| FD5 manual criterion | US-20 AC9: a manual check of the owner | none |
| FD6 shown or hidden | `ModelSettings.swift setShown`, `Runner.swift boardsSetHidden` | aHiddenBoardTakesItsTasksOffTheDay, hidingABoardAndSwitchingTheBackend |
| FD7 weather size | `HTTPFetcher.swift` | aReportIsParsedCachedAndBounded |
| FD8, FD12 contract, place of options | `Runner.swift` | usageErrorsComeFirstAndAreOneLine |
| FD9 restored task on the plan | `BoardEngine.swift`, `DayPlanner.swift place` | CoreChecksTests, DoubleStateTests |
| FD10 Stint missing first | `Adapters.swift StintCLI` | theTimerFlow |
| FD11 help for one command | `Runner.swift` | helpAndVersionNeedNoBackend |
| FD13 open and done at once | `Workspace.swift settleDoubles, repairDouble, repairDoubles`, `BoardEngine.swift complete` | DoubleStateTests, ReviewFixTests, ContractTests |
| FD14 new id on the KB backend | `Workspace.swift` | twoOpenCopies (CoreTests) |
| FD23 hour rows | `DayPage.swift` | hourLabels, hourRows |
| E6 clock file and wake | `Clock.swift`, `ModelLoading.swift` | jumpClock, jumpAndZone, zoneOverdue, wake |
| E7, E13 network, photos, places | `PhotoLibrary.swift` | networkLog, failedOnce, largeAnswer, offline, sidecar, places |
| E8 handoff record | `HandoffRunner.swift` | handoff, handoffErrors |
| E9 calendar fixture | `Adapters.swift`, `CalendarSource.swift` | calendars, calendarSlots, calendarOfIds |
| E10 notification record | `Notifier.swift` | notificationLog |
| FD15 text of US-54 | `Output.swift` | readsMatchTheExamples |
| FD16 file exists but unreadable | `BoardEngine.swift`, `StateStore.swift`; `Adapters.swift` for the Stint status | CoreChecksTests |
| FD17 hide a hidden board | `Runner.swift boardsSetHidden` | CLITests |
| FD18, FD22 outside edit between two writes | `BoardEngine.swift`, `Runner.swift` | ContractTests, CoreChecksTests |
| FD19 requested entry Stint never saw | `ArmEngine.swift` | CoreChecksTests |
| FD20 requested entry blocking others | `AppScheduler.swift` | SchedulerTests |
| FD21 repeated done | `Runner.swift done` | CLITests |
| E1 test seams | `Seams.swift`, `Clock.swift`, docs/TEST-SEAMS.md | every app and CLI test |
| E2 stand-ins | `Sources/*standin`, docs/FILE-FORMAT.md | every app and CLI test |
| E3 short times | `Clock.swift FileClock`, settings | theClockFileMovesTheClockAndTheZone |
| E4 reuse | REUSE.md | none needed |
| E5 fixtures | `tools/perf.py`, `tools/perf_app.py` | reports/timings.txt, reports/timings-app.txt |
| Q1 to Q9 | QUALITY.md | the reports named there |

## Criteria

### US-01

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Views.swift homeList`, `HomePage.swift HomePage`, `CommonViews.swift TaskRow` | homeListCountsWhatTheHorizonHides (counts only) |
| AC2 | built | `Views.swift TaskOrder.byDue` | none in the app; readsMatchTheExamples (CLI) |
| AC3 | built | `CommonViews.swift TaskRow.markers`, `TaskRow.label` | none |
| AC4 | built | `Views.swift homeList` (onHome) | none |
| AC5 | built | `HomePage.swift HomePage`, `HomeBand` | none |
| AC6 | built | `HomePage.swift HomePage`, `CommonViews.swift HiddenCountLine` | homeListCountsWhatTheHorizonHides |
| AC7 | built | `CommonViews.swift TaskRow.markers`, `Views.swift byDue` | none |
| AC8, AC9, AC10 | built | `ModelLoading.swift observeSystem, clockChanged, timePassed`, `AppScheduler.swift nextBoundary` | midnightTurnsTheDayAndAChosenDayStays (today only), theClockFileMovesTheClockAndTheZone |
| AC11 | built | `AppModel.swift shownBoards`, `Views.swift homeList` | none |
| AC12 | built | `AppModel.swift isHidden, shownBoards` | aHiddenBoardTakesItsTasksOffTheDay (day only) |
| AC13 | built | `CommonViews.swift NoBoardsShown` | none |

### US-02

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `HomePage.swift WeatherTile`, `HomeExtras.swift WeatherReport.parse` | theWeatherShowsAndTheLastOneStaysWhenTheNetIsGone, aReportIsParsedCachedAndBounded |
| AC2 | built | `HomeExtras.swift WeatherReport.url` | theRequestHoldsOnlyRoundedCoordinates |
| AC3 | built | `ModelExtras.swift refreshWeather, weatherIsOld` | theWeatherShowsAndTheLastOneStaysWhenTheNetIsGone |
| AC4 | built | `HomePage.swift HomeBand` | none |
| AC5 | built | `HomeExtras.swift PhotoOfDay.index`, `PhotoLibrary.swift photo` | thePhotoTurnsEachDayAndComesFromOneHost (index) |
| AC6 | built | `ModelExtras.swift kept, showAlbumPhoto` | none |
| AC7 | fixed after the review | `ModelExtras.swift refreshPhoto`, `ModelLoading.swift timePassed, clockChanged` | none |
| AC8 | built | `ModelExtras.swift showAlbumPhoto` | none |
| AC9 | built | `ModelExtras.swift showWikimedia` | none |
| AC10, AC11 | fixed after the review (one retry after 60 s) | `ModelExtras.swift showWikimedia, retryPhoto` | none |
| AC12 | built | `ModelExtras.swift showAlbumPhoto` | none |
| AC13, AC14 | built | `ModelExtras.swift planWeather, refreshWeather` | theWeatherShowsAndTheLastOneStaysWhenTheNetIsGone (the failing refresh) |
| AC15 | built | `HomeExtras.swift WeatherReport.parse`, `HTTPFetcher.swift fetch` | aReportIsParsedCachedAndBounded |
| AC16 | fixed after the review | `HomeExtras.swift PhotoOfDay.imageURL`, `HTTPFetcher.swift Guard` | thePhotoTurnsEachDayAndComesFromOneHost |
| AC17 | built | `ModelLoading.swift clockChanged`, `ModelExtras.swift refreshPhoto` | none |

### US-03

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | fixed after the review | `ModelDay.swift pomodoro`, `AppScheduler.swift pomodoro`, `Adapters.swift StintCLI.iso` | aPomodoroRunsWithoutATask, thePomodoroIsSentAndItsAnswersAreSorted |
| AC3 | fixed after the review | `Timer.swift StartRequest.pomodoro` | goodValuesAreReadAndBadOnesCountAsTheDefault (settings) |
| AC4 | built | `ModelDay.swift pomodoro`, `Timer.swift TextCleaning.stintMessage` | thePomodoroIsSentAndItsAnswersAreSorted |
| AC5 | built | `Notices.swift noticeStintFailed` | stintThatIsMissingIsNamed (a notice shows; not which, nor the notification) |
| AC6, AC7 | built | `AppScheduler.swift pomodoro` | thePomodoroIsSentAndItsAnswersAreSorted |
| AC8 | built | `Timer.swift StartRequest.pomodoro`, `Adapters.swift start` | none for the Pomodoro on v1 |

### US-04

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Views.swift MatrixView.build`, `MatrixPage.swift sections` | readsMatchTheExamples (CLI) |
| AC2 | built | `ModelWrites.swift setDue`, `BoardEngine.swift update` | none |
| AC3 | built | `MatrixPage.swift header` | theBoardsLoadAndAChangeIsStoredThroughFocus (shownBoards) |
| AC4 | built | `Views.swift TaskOrder.byDue` | none |
| AC5 | built | `CommonViews.swift TaskRow.markers` | none |
| AC6 | built | `MatrixPage.swift sections, grid` | none |
| AC7 | built | `Views.swift Horizon.hides, MatrixView.build` | horizonsHideLaterTasksOnly |
| AC8 | built; `focus matrix` on the full fixture opens and sorts a board of 500 tasks in 16 ms at p95 (reports/timings.txt); not timed inside the app | `Views.swift MatrixView.build`, `MatrixPage.swift` | none |
| AC9 | built | `MatrixPage.swift sections, grid` | none |
| AC10 | fixed after the review | `Store.swift BoardReader.read`, `MatrixPage.swift BoardStateLine` | none in the app |
| AC11 | fixed after the review | `MatrixPage.swift MatrixPage, sections`, `ItemPage.swift placeRows` | notDownloadedAndUnreadableBoardsRefuse (core) |
| AC12 | fixed after the review | `MatrixPage.swift BoardStateLine` | aLargeBoardAndDoneFileGiveCapacityNotices (core) |
| AC13 | out of scope |  |  |
| AC14 | fixed after the review; needs a real iCloud file to try | `ModelLoading.swift noteDownloads, isOffline`, `ModelDay.swift apply` | none |
| AC15 | built; needs a real iCloud file, so not testable here | `ModelLoading.swift retryDownload` | none |

### US-05

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | built | `Views.swift TaskOrder.byDue, MatrixView.build`, `Runner.swift matrix` | readsMatchTheExamples (part) |
| AC3 | built | `Views.swift MatrixView.home`, `Runner.swift home` | readsMatchTheExamples (part, not the order) |
| AC4 | built | `Output.swift Render.taskLine`, `Views.swift overdueDays` | readsMatchTheExamples |
| AC5, AC6 | built | `Views.swift overdueDays` | none at the midnight boundary |
| AC7 | built | `Clock.swift ClockFactory` | theClockFileMovesTheClockAndTheZone (clock only) |
| AC8 | built | `Output.swift Render.taskLine` | readsMatchTheExamples, colourOnlyOnATerminal |
| AC9 | built | `Output.swift Render.stateLabel` | none |

### US-06

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `CommonViews.swift DateChooser, TaskRow.details`, `ModelWrites.swift setDue` | theBoardsLoadAndAChangeIsStoredThroughFocus |
| AC2 | built as FOC-R15 says; differs from the words of this criterion for undated tasks (spec gap 1) | `Views.swift TaskOrder.byDue` | theBoardsLoadAndAChangeIsStoredThroughFocus (the write only) |
| AC3 | built | `ItemPage.swift dueRow` | none for the view |
| AC4 | built | `ModelWrites.swift failed, keepFailed` | aRefusedWriteIsKeptAndTriedAgain (a quadrant move) |
| AC5 | fixed after the review | `ModelWrites.swift retry, saved` | aRefusedWriteIsKeptAndTriedAgain, newerChangeWins |
| AC6 | built | `ModelWrites.swift conflicted` | anOutsideChangeShowsAndTheOutsideVersionWins |
| AC7 | built | `Views.swift MatrixView.build` | none |
| AC8 | built | `CommonViews.swift TaskRow.markers` | none |
| AC9 | built | `FocusRunner.swift error`, `ModelWrites.swift reasonText` | aHangingCallIsCutOff |
| AC10 | built | `ModelWrites.swift retry`, `BoardEngine.swift update` | aLostAnswerRetriedIsSuccessNotAConflict (CLI) |

### US-07

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built; a drag that starts on the title button was not checked and needs a check by hand | `MatrixPage.swift QuadrantSection`, `CommonViews.swift DragText`, `ModelWrites.swift moveTo` | theBoardsLoadAndAChangeIsStoredThroughFocus (the move, not the drag) |
| AC2 | built | `CommonViews.swift TaskMenu` | same |
| AC3 | built | `ModelWrites.swift keepFailed` | aRefusedWriteIsKeptAndTriedAgain |
| AC4 | built | `ModelWrites.swift conflicted` | anOutsideChangeShowsAndTheOutsideVersionWins |
| AC5, AC6 | built | `ModelWrites.swift moveTo` | none |
| AC7 | built | `MatrixPage.swift QuadrantSection` | quadrantsAreRenamedAddedAndRemoved (settings only) |
| AC8, AC9 | built | `ModelWrites.swift moveTo`, `Runner.swift move` | theMainFlowWritesThroughTheKBCommand (CLI) |

### US-08

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `ModelWrites.swift markDone` | doneAndRestoreMoveTheTask |
| AC2 | built | `AppModel.swift BoardCache.done`, `Views.swift DoneList.build` | theDoneListKeepsTheWindow, doneAndRestoreMoveTheTask |
| AC3 | built | `ModelWrites.swift restore` | doneAndRestoreMoveTheTask |
| AC4 | built | `ModelWrites.swift scheduleDoneWindow`, `MainPage.swift DonePage` | theDoneListKeepsTheWindow |
| AC5 | fixed after the review | `ModelWrites.swift keepFailed`, `ModelLoading.swift settleOutsideChanges` | none for done |
| AC6 | built | `ModelWrites.swift failed` | none |
| AC7 | built | `Views.swift DoneList.build` | none |
| AC8 | fixed after the review | `ModelWrites.swift restore`, `BoardEngine.swift restore` | none |
| AC9 | built | `Views.swift DoneList.build` | none |
| AC10 | built | `ModelWrites.swift saved`, `Runner.swift done` | aTaskDoneOutsideLeavesTheDayPlanInStep, theMainFlowWritesThroughTheKBCommand |
| AC11 | built | `ModelWrites.swift loadDone` | none |
| AC12 | built | `FocusRunner.swift run`, `Seams.swift RefusingWriter` | theCallIsMarkedAndTheAnswerRead |

### US-09

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `ItemPage.swift ItemFields, EntryList` | none |
| AC2 | built | `ItemPage.swift EntryList.tick` | none |
| AC3 | built | `ModelWrites.swift setState` | theBoardsLoadAndAChangeIsStoredThroughFocus |
| AC4 | built | `ModelWrites.swift setState, markDone` | doneAndRestoreMoveTheTask |
| AC5 | built | `ModelWrites.swift moveTo(board:)` | theBoardsLoadAndAChangeIsStoredThroughFocus |
| AC6 | built (see US-04 AC11 for unreadable boards) | `ItemPage.swift placeRows` | none |
| AC7, AC8 | built | `ItemPage.swift ItemFields` | none |
| AC9 | fixed after the review | `ModelItem.swift type`, `Shell.swift handle`, `CommonViews.swift escape` | escapeElsewhere |
| AC10 | built | `FieldRefusal.swift`, `ModelItem.swift commit` | typedTextIsSavedRevertedAndRefused, listsGrowChangeAndShrink, refusalsNameTheRule |
| AC11 | fixed after the review | `ModelItem.swift save` | none in the app; aTaskBlockOver16KBIsRefused (CLI) |
| AC12 | built | `FieldRefusal.swift`, `ModelItem.swift commit` | typedTextIsSavedRevertedAndRefused, listsGrowChangeAndShrink, refusalsNameTheRule |
| AC13 | built in the model; what the title field does with a pasted line break was not checked | `FieldRefusal.swift title` | none |
| AC14 | built | `FieldRefusal.swift`, `ModelItem.swift commit` | typedTextIsSavedRevertedAndRefused, listsGrowChangeAndShrink, refusalsNameTheRule |
| AC15 | built | `ModelItem.swift settleDrafts`, `ItemPage.swift ConflictCard` | anOutsideChangeWhileTypingAsksWhichStays |
| AC16 | fixed after the review: every control waits for the id | `ItemPage.swift ItemFields.buttons`, `ModelWrites.swift update` | none |
| AC17 | fixed after the review | `ModelItem.swift keepMine, save` | anOutsideChangeWhileTypingAsksWhichStays (title), keepMineOfAList |
| AC18 | built | `ModelItem.swift useTheirs` | anOutsideChangeWhileTypingAsksWhichStays |
| AC19 | fixed after the review | `ModelItem.swift commit`, `ModelWrites.swift saved` | typedTextIsSavedRevertedAndRefused (the plain case), typingDuringASave |
| AC20 | built | `ItemPage.swift TypedField` | typedTextIsSavedRevertedAndRefused (draft only) |
| AC21 | built | `Shell.swift handle`, `ModelItem.swift revert` | typedTextIsSavedRevertedAndRefused |
| AC22 | built | `Shell.swift handle` | typedTextIsSavedRevertedAndRefused (commit, not the key) |
| AC23 | built | `ItemPage.swift durationRow` | theBoardsLoadAndAChangeIsStoredThroughFocus |
| AC24 | built | `ModelItem.swift save` | listsGrowChangeAndShrink (subtask) |
| AC25 | built | `ItemPage.swift EntryList.remove` | listsGrowChangeAndShrink (note) |

### US-10

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `HandoffRunner.swift run`, `Handoff.swift launchConfiguration` | theHandoffPastesTheTaskAsData, theLaunchConfigurationQuotesAndHoldsNoTaskText |
| AC2 | built | `Handoff.swift text` | dataNeverEndsTheBlock |
| AC3 | built | `HandoffRunner.swift send`, `ItemPage.swift buttons` | theHandoffPastesTheTaskAsData (busy; not the second press) |
| AC4 | fixed after the review: the item view opens with the error | `HandoffRunner.swift appears, run` | none for noStart |
| AC5 | fixed after the review | `HandoffRunner.swift run` | none |
| AC6, AC7 | fixed after the review | `HandoffRunner.swift WarpWorld.paste` | aFailedHandoffLeavesTheTextOnTheClipboard |
| AC8 | built | `HandoffRunner.swift put, clearPasteboard` | none |
| AC9 | built | `ModelLoading.swift watchBoards` | aTaskDoneOutsideStaysReadableAndNamesTheWriter |
| AC10 | built | `HandoffRunner.swift put, clearPasteboard` | none |
| AC11 | built | `Handoff.swift clean, guarded` | cleaningDropsControlFormatAndSeparators, dataNeverEndsTheBlock |
| AC12 | built | `Handoff.swift shellQuoted, command` | theLaunchConfigurationQuotesAndHoldsNoTaskText |
| AC13 | built | `HandoffRunner.swift run` (defer) | none |
| AC14 | built | `ItemPage.swift buttons`, `CommonViews.swift TaskMenu` | none |
| AC15 | built | `HandoffRunner.swift run` | none |

### US-11

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `ModelLoading.swift watchBoards, reload`, `FolderEvents.swift start` | anOutsideChangeShowsAndTheOutsideVersionWins, fileEventsTellAboutARealWrite |
| AC2 | built | `ModelLoading.swift watchBoards` (poll) | thePollFindsAChangeTheDateHides (core detector) |
| AC3 | built | `ModelLoading.swift refresh` | none |
| AC4 | built; the timing starts at the file event, not at the file landing | `AppModel.swift BoardCache.load`, `Seams.swift Timing` | none (tools/perf_app.py measures it) |
| AC5 | fixed after the review | `ModelLoading.swift settleOutsideChanges`, `ModelWrites.swift keepFailed` | anOutsideChangeShowsAndTheOutsideVersionWins |
| AC6 | fixed after the review | `ModelLoading.swift writer`, `Notices.swift noticeOutsideChange` | none for the unknown writer |
| AC7 | partly: a watch that cannot start is logged; one that fails later is not noticed, the poll still finds the change | `ModelLoading.swift watchBoards`, `FolderEvents.swift start` | aDoneFileCountsAsItsBoardAndTheWatcherMayFail (core, start only) |
| AC8 | built | `ModelItem.swift settleDrafts` | none |
| AC9 | built | `AppModel.swift BoardCache.load` | oneEventPerChangedBoardAndNoneForATouch (core) |
| AC10 | built | `MatrixPage.swift BoardStateLine` | none |
| AC11 | built | `ModelLoading.swift observeSystem, clockChanged` | none |

### US-12

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | fixed after the review | `ModelDay.swift refreshCalendar, eventsOf`, `CalendarSource.swift events`; gap in `Runner.swift calendar` | theCalendarShowsWhenItMay |
| AC3, AC4 | built | `ModelSettings.swift setInclusion, settingsChanged`, `ModelDay.swift refreshCalendar` | theCalendarShowsWhenItMay |
| AC5 | built | `ModelDay.swift refreshCalendar`, `DayPage.swift DayPage` | theCalendarShowsWhenItMay; readsMatchTheExamples (CLI) |
| AC6 | built | `ModelDay.swift refreshCalendar`, `DayPage.swift DayPage` | none |
| AC7 | fixed after the review for the fixture; a real calendar change was not tried | `CalendarSource.swift watch` | none |
| AC8 | built | `DayPage.swift DayItem.list` (no horizon filter) | none |

### US-13

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | built | `ModelDay.swift sendToDay`, `DayPlanner.swift place`, `CommonViews.swift TaskRow` | aTaskGoesToTheDayMovesAndLeaves, aTaskTakesTheNextFreeQuarterAndMovesTheSecondTime |
| AC3 | built (the drag itself was not tried) | `DayPage.swift DayGrid`, `DayPlanner.swift place` | dragSnapsAndKeepsTheMinimum (arithmetic) |
| AC4 | built | `DayRules.swift nextFreeQuarter`, `DayPlanner.swift place` | nextFreeQuarterAndOverlaps (AC4), aTaskTakesTheNextFreeQuarterAndMovesTheSecondTime |
| AC5 | built | `ModelDay.swift go`, `DayPage.swift DayPage` | midnightTurnsTheDayAndAChosenDayStays |
| AC6 | built | `ModelDay.swift changeDay, keepFailedDay` | none |
| AC7 | built | `DayRules.swift nextFreeQuarter`, `DayPlanner.swift place` | nextFreeQuarterAndOverlaps (AC4), aTaskTakesTheNextFreeQuarterAndMovesTheSecondTime |
| AC8 | built | `DayPlanner.swift place` | aTaskTakesTheNextFreeQuarterAndMovesTheSecondTime |
| AC9 | built | `DayPlanner.swift place, move`, `TimeMath validStartMinute` | movingFollowsTheDstGap, anEntryOverMidnightIsCutAndDSTGapsMove |
| AC10 | built | `ModelDay.swift title, boardOf` | none |
| AC11, AC12 | built | `ModelDay.swift takeOffDay`, `ArmEngine.swift takeOff` | takeOffStopsDisarmsAndRemoves, aTaskGoesToTheDayMovesAndLeaves |
| AC13, AC14 | built | `DayRules.swift nextFreeQuarter, shownEnd, overlapFlags` | nextFreeQuarterAndOverlaps, anEntryOverMidnightIsCutAndDSTGapsMove |

### US-14

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `ModelDay.swift submitEditor`, `DayPlanner.swift addQuick` | quickItemsAreEditedInTheEditor |
| AC2 | built | `DayRules.swift pruned`, `ModelDay.swift pass` | nextFreeQuarterAndOverlaps (rule), dayDropsQuickItemsOfEarlierDays (CLI) |
| AC3 | built | `DayPage.swift ArmControl, DayBlock` | none |
| AC4 | built | `DayPlanner.swift addQuick` | quickItemsHaveALimitPerDayAndNeedATitle |
| AC5 | built | `DayRules.swift pruned`, `ModelDay.swift pass` | nextFreeQuarterAndOverlaps (rule), dayDropsQuickItemsOfEarlierDays (CLI) |
| AC6 | built | core state store, `ModelDay.swift refreshDay` | theDayPlanRoundTrips (file only) |
| AC7 | built | `DayPlanner.swift setBackend` | aBackendSwitchKeepsOnlyQuickItems, hidingABoardAndSwitchingTheBackendTakeEntriesOff |
| AC8 | built | `ModelDay.swift submitEditor, refuseEditor`, `FieldRefusal.title` | refusalsNameTheRule (201 characters), quickItemsAreEditedInTheEditor (control character) |
| AC9 | fixed after the review | `ModelDay.swift submitEditor, changeDay, keepFailedDay` | editorRetry |
| AC10, AC11 | built | `ModelDay.swift removeEntry, submitEditor`, `DayPlanner.swift renameQuick, remove` | quickItemsAreEditedInTheEditor, aQuickItemIsRenamedAndRemoved |
| AC12 | built | `ModelDay.swift submitEditor, refuseEditor`, `FieldRefusal.title` | refusalsNameTheRule (201 characters), quickItemsAreEditedInTheEditor (control character) |

### US-15

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2, AC3 | built (the drag itself was not tried) | `DayPlanner.swift snapped, resized, move`, `DayPage.swift DayBlock` | dragSnapsAndKeepsTheMinimum |
| AC4 | built | `DayPlanner.swift place` | none for 20 minutes |
| AC5 | built | `DayPage.swift menu`, `ModelDay.swift submitEditor, moveEntry` | aTaskGoesToTheDayMovesAndLeaves |
| AC6 | built | `DayPage.swift menu`, `ModelDay.swift submitEditor` | quickItemsAreEditedInTheEditor (quick item only) |
| AC7 | fixed after the review | `DayRules.swift overlapFlags`, `DayPage.swift laned, DayBlock` | nextFreeQuarterAndOverlaps (flags) |
| AC8 | built | `DayRules.swift overlaps` | none for touching slots |
| AC9 | built; hearing it is not testable here | `DayPage.swift DayBlock` (label) | none |
| AC10 | built | `DayPlanner.swift snapped` | dragSnapsAndKeepsTheMinimum |
| AC11 | built | `ArmEngine.swift replan` | none for a move to a later armed slot; movingAnArmedSlotToNowRequestsIt is the other direction |
| AC12 | built | `DayPlanner.swift resized`, `DayRules.swift shownEnd` | anEntryOverMidnightIsCutAndDSTGapsMove |
| AC13 | built | `ModelDay.swift moveEntry, changeDay, keepFailedDay` | none |
| AC14 | fixed after the review | `DayRules.swift overlapFlags`, `DayPage.swift laned, DayBlock` | nextFreeQuarterAndOverlaps (flags) |

### US-16

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Runner.swift add`, `InputGrammar.duration` | inputGrammar (1h30m), theMainFlowWritesThroughTheKBCommand (45) |
| AC2, AC3 | built | `Runner.swift edit` | none in Tests/ that sets or clears a duration by edit |
| AC4, AC5, AC6 | built | `Runner.swift plan`, `DayPlanner.swift place` | theMainFlowWritesThroughTheKBCommand (AC4), theTimerFlowWithTheStintStandIn (`--length`) |
| AC7 | built | `Runner.swift add`, `InputGrammar.duration` | inputGrammar (1h30m), theMainFlowWritesThroughTheKBCommand (45) |
| AC8 | built | `Runner.swift parseDuration` | inputGrammar (90x), usageErrorsComeFirstAndAreOneLine |
| AC9 | built | `TaskValidation.task` | fieldLimits (1441), refusalsNameTheRule (0, app text) |

### US-17

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `ModelDay.swift toggleArm`, `AppScheduler.swift toggleArm` | theTomatoArmsAndDisarms, theTomatoArmsDisarmsAndStartsInsideTheSlot |
| AC2 | fixed after the review | `AppScheduler.swift startDue, endFinished`, `ArmEngine.swift startRequest`, `ModelDay.swift pass` | anArmedSlotStartsOnTimeAndStops, aRunningSlotStartsFocusAndBreak, anEndedTimerEndsItsEntryButNotWhileItSettles (first pass only), settling |
| AC3 | built | `DayPage.swift ArmControl` | none |
| AC4 | built | `DayRules.swift SlotTimes.plan` | aShortSlotHasNoBreak |
| AC5 | built | `DayRules.swift SlotTimes.plan` | none at the threshold itself |
| AC6 | fixed after the review | `AppScheduler.swift startDue, endFinished`, `ModelLoading.swift clockChanged` | aSlotThatBeganWhileTheMacSleptStartsLate, settling |
| AC7 | built | `AppScheduler.swift missPassedSlots`, `Notices.swift noticeMissed, notify` | aPassedSlotIsMissedOnce, aMissedSlotLeavesOneNoticeThatSurvivesARestart |
| AC8 | built | `AppScheduler.swift toggleArm` | theTomatoArmsDisarmsAndStartsInsideTheSlot |
| AC9, AC10 | built | `AppScheduler.swift startDue, waitAll` | theEntryArmedFirstGoesFirstAndTheOtherWaits, aRefusalBecauseAnotherTimerRunsWaits, armingInsideTheSlotWaitsForAnotherTimer |
| AC11 | built | `AppScheduler.swift missPassedSlots` | none for a waiting entry |
| AC12 | built | `AppScheduler.swift startDue, waitAll` | armingInsideTheSlotWaitsForAnotherTimer |
| AC13 | built | `ArmEngine.swift startRequest`, `Notices.swift noticeStintFailed, noticeCommandMissing, notify` | stintThatIsMissingIsNamed, otherRefusalsFailuresAndMissingStintMarkTheSlotMissed, aFailedStartIsReportedAndNotRepeated |
| AC14 | built | `AppModel start`, `AppScheduler.swift pass` | aPassedSlotIsMissedOnce, aSlotThatBeganWhileTheMacSleptStartsLate (core, not a launch) |
| AC15 | built | `AppScheduler.swift missPassedSlots, startDue` | none for a paused timer of another app |
| AC16 | built (order of arming has a resolution of 1 second) | `AppScheduler.swift dueEntries` | theEntryArmedFirstGoesFirstAndTheOtherWaits |
| AC17 | built | `DayRules.swift SlotTimes.plan`, `ArmEngine.swift startRequest` | contractOneCannotRunABreakAlone |
| AC18 | built | `ArmEngine.swift settle` | aLostAnswerWithOurTimerShowingCountsAsStarted (status shows the timer before the request, not after it) |
| AC19 | built | `Notices.swift notify` (no call on a start) | none |
| AC20 | built | `DayRules.swift SlotTimes.plan` | none at the threshold itself |
| AC21 | built | `ModelLoading.swift observeSystem, clockChanged`, `AppScheduler.swift nextBoundary` | theClockFileMovesTheClockAndTheZone (clock only) |
| AC22 | built | `AppModel start`, `AppScheduler.swift pass` | aPassedSlotIsMissedOnce, aSlotThatBeganWhileTheMacSleptStartsLate (core, not a launch) |
| AC23 | built | `DayRules.swift SlotTimes.plan`, `ArmEngine.swift startRequest` | contractOneCannotRunABreakAlone |

### US-18

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | built | `DayPage.swift TimerStrip`, `StatusItem.swift state`, `AppScheduler.swift timerView` | theTimerViewCountsUpAndShowsPauses, everyStateHasItsNameAndMark |
| AC3 | built; hearing it is not testable here | `DayPage.swift TimerStrip` | none |
| AC4 | built | `AppScheduler.swift timerView` | theTimerViewCountsUpAndShowsPauses |
| AC5, AC6 | built | `AppScheduler.swift timerView`, `Timer.swift TimerOwnership` | none in the app |
| AC7 | built | `DayPage.swift TimerStrip` | stintThatIsMissingIsNamed |
| AC8 | fixed after the review | `Adapters.swift readStatus`, `ModelDay.swift apply` | anUnreadableStatusStartsAndEndsNothing (core, a stand-in answer) |
| AC9 | built | `Pulse.swift Pulse`, `ModelDay.swift minuteTick` | none |
| AC10, AC11 | built | `Timer.swift isEnded`, `AppScheduler.swift timerView` | theRunningCountsEndedOnlyFiveSecondsPastItsEnd |

### US-19

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `ModelSettings.swift renameQuadrant, addQuadrant` | quadrantsAreRenamedAddedAndRemoved, quadrantKeysFromLabels |
| AC2 | built | `ModelSettings.swift setHotkey`, `Hotkeys.swift register` | aTakenHotkeyKeepsTheOldOne |
| AC3 | built | `ModelSettings.swift setPlace` | aPlaceIsLookedUpByName (lookup only) |
| AC4 | built; real Photos is not testable here | `ModelSettings.swift setAlbum` | none |
| AC5 | built | `ModelSettings.swift saveSetting` (writes settings.json only) | none for every setting |
| AC6 | built | `AppSettings.swift`, `SettingsPage.swift` | theDefaultsHold |
| AC7 | built | `ModelSettings.swift renameQuadrant, addQuadrant` | quadrantsAreRenamedAddedAndRemoved, quadrantKeysFromLabels |
| AC8 | fixed after the review | `ModelSettings.swift setShown`, `DayPlanner.swift setHidden` | aHiddenBoardTakesItsTasksOffTheDay, hidingABoardTakesItsOpenEntriesOffTheDay |
| AC9 | out of scope | `ModelSettings.swift switchBackend` | aBackendSwitchKeepsOnlyQuickItems, aBackendSwitchReadsTheNewFolder |
| AC10 | fixed after the review | `ModelSettings.swift switchBackend` | newerChangeWins (the check behind the refusal) |
| AC11 | built | `ModelSettings.swift setNumber`, `AppSettings.swift NumberSetting.check` | numbersAreStoredOrRefusedInWords, numbersAreCheckedAgainstTheirRangeAndEachOther |
| AC12 | built | `ModelSettings.swift addQuadrant, setOnHome` | quadrantsAreRenamedAddedAndRemoved |
| AC13 | built | `ModelSettings.swift setNumber`, `AppSettings.swift NumberSetting.check` | numbersAreStoredOrRefusedInWords, numbersAreCheckedAgainstTheirRangeAndEachOther |
| AC14 | built | `ModelSettings.swift addQuadrant, setOnHome` | quadrantsAreRenamedAddedAndRemoved |
| AC15 | built | `ModelSettings.swift removeQuadrant` | quadrantsAreRenamedAddedAndRemoved |
| AC16 | built | `ModelSettings.swift setShown` | none for ticking again |
| AC17 | built | `ModelSettings.swift setCommand` | aCommandThatOthersMayChangeIsNotTrusted, trustChecks |
| AC18 | built | `ModelSettings.swift failSetting, retrySetting`, `SettingsPage.swift` | failedTheme |
| AC19 | built | `ModelSettings.swift setCommand` | none for the next write |
| AC20 | built | `ModelSettings.swift setCommand` | aCommandThatOthersMayChangeIsNotTrusted, trustChecks |
| AC21 | built | `ModelWrites.swift discard`, `ModelSettings.swift switchBackend` | discardPutsTheStoredTaskBack (discard only) |
| AC22 | built | `MatrixPage.swift` | none |
| AC23 | built | `AppSettings.swift` | goodValuesAreReadAndBadOnesCountAsTheDefault |

### US-20

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | fixed after the review | `Shell.swift applyTheme`, `Tokens.swift Block.fill`; gap in `DayPage.swift` line 75 | none |
| AC2 | built | `Shell.swift applyTheme` | theThemeAppliesAtOnce |
| AC3 | built | `Tokens.swift move` | none |
| AC4 | built | labels in `CommonViews.swift`, `DayPage.swift`, `SettingsPage.swift` | none that reads every control |
| AC5 | built; the larger text itself is not testable here | `Tokens.swift type` | none |
| AC6 | built | `CommonViews.swift Marker, SavingMarker`, `DayPage.swift ArmControl` | none |
| AC7 | built | `CommonViews.swift TaskMenu`, `DayPage.swift menu` | none |
| AC8 | built; hearing it is not testable here | `Notices.swift announce` | none |
| AC9 | not testable here: manual check owned by Barry | all pages | none |
| AC10 | fixed after the review | `Shell.swift applyTheme`, `Tokens.swift Block.fill`; gap in `DayPage.swift` line 75 | none |
| AC11 | built; hearing it is not testable here | `DayPage.swift ArmControl` | none |
| AC12 | built; hearing it is not testable here | `Notices.swift announce` | none |
| AC13 | fixed after the review | `Tokens.swift Token`; gaps in `SettingsPage.swift` and `MatrixPage.swift` | symbolNames |
| AC14 | not built: no approved reference images are among the inputs (D27) | none | none |

### US-21

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Shell.swift QuadrantMain.run`, `StatusItem.swift`, `packaging/Info.plist` (LSUIElement) | none (everyStateHasItsNameAndMark covers the mark only) |
| AC2 | measured: 29 ms at p95 (reports/timings-app.txt) | `Shell.swift`, `HomePage.swift` | none, tools/perf_app.py |
| AC3 | measured: 124 ms at p95 (reports/timings-app.txt) | `ModelLoading.swift` | none, tools/perf_app.py |
| AC4, AC5 | built | `SettingsPage.swift GeneralTab`, `ModelSettings.swift setLoginItem` | theLoginItemIsRecorded |
| AC6 | built | `MainPage.swift LoadingPage` | none |
| AC7 | measured: 0.122 % CPU, 0 wake-ups per second, 18 MB (reports/idle.txt) | `ModelLoading.swift`, `Adapters.swift` | none |
| AC8 | measured: 0.133 % CPU, 0 wake-ups per second, 71 MB (reports/idle.txt) | `ModelLoading.swift` | none |
| AC9 | built | `Package.swift`, `packaging/Info.plist`, `stack.sh` | none |
| AC10 | built; the time with silent seams was not measured | `ModelLoading.swift`, `HomePage.swift` | none |

### US-22

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | built | `Shell.swift openWindow, windowWillClose` | none |
| AC3 | built; the frame is saved when the window closes and at quit | `Shell.swift windowWillClose, place`, `AppSettings.swift windowFrame` | goodValuesAreReadAndBadOnesCountAsTheDefault (reading the setting only) |
| AC4, AC5 | built; the text and the open item live in the model | `AppModel.swift drafts, pushed`, `ItemPage.swift TypedField` | none for the change of surface; typedTextIsSavedRevertedAndRefused (draft only) |
| AC6 | built; the frame is saved when the window closes and at quit | `Shell.swift windowWillClose, place`, `AppSettings.swift windowFrame` | goodValuesAreReadAndBadOnesCountAsTheDefault (reading the setting only) |

### US-25

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Runner.swift` | helpAndVersionNeedNoBackend |
| AC2, AC3 | built | `Runner.swift backendSet` | refusalsAndFailuresGiveTheirExitCodes |
| AC4, AC5, AC6, AC7 | out of scope |  |  |
| AC8 | built | `Store.swift`, `BoardFormat.swift` | ContractTests.swift |
| AC9 | built | `Store.swift list`, `Output.swift` | aGoneFolderAndNoBackend (error, not the JSON class) |
| AC10 | out of scope |  |  |
| AC11 | built | `Runner.swift backendSet` | none |
| AC12 | built | `Runner.swift backendSet` | refusalsAndFailuresGiveTheirExitCodes (with a backend already set) |

### US-26

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `ModelCapture.swift openCapture`, `Shell.swift` | aCaptureGoesToTheDefaultOrTheFirstShownBoard (board only) |
| AC2 | built | `ModelCapture.swift` | aCaptureIsStoredOnceAlsoAfterAFailure |
| AC3 | built | `ModelCapture.swift`, `CapturePage.swift` | none for another board |
| AC4 | built | `ModelCapture.swift` | none seen for the empty title in the box |
| AC5 | built | `ModelCapture.swift captureTarget` | aCaptureGoesToTheDefaultOrTheFirstShownBoard, defaultBoardUnticked |
| AC6 | built | `ModelCapture.swift captureTarget`, `CapturePage.swift` | none |
| AC7 | built | `ModelCapture.swift` | aCaptureIsStoredOnceAlsoAfterAFailure |
| AC8 | built | `ModelCapture.swift captureTarget`, `CapturePage.swift` | none |
| AC9 | fixed after the review | `ModelCapture.swift typeCapture` | aCaptureIsStoredOnceAlsoAfterAFailure, anAddWithAStoredIdWritesNothing, lostAnswer |
| AC10 | built | `FieldRefusal.swift` | refusalsNameTheRule |
| AC11 | built in the model; whether the text field keeps a pasted line break is not testable here | `FieldRefusal.swift` | refusalsNameTheRule (rule only) |
| AC12 | built | `BoardFormat.swift` | "Escaped title tokens round trip" |
| AC13 | built | `ModelCapture.swift` | none for the capture box |
| AC14 | built | `ModelCapture.swift` | aQuarantinedCaptureNeedsAnotherTitle |
| AC15 | built | `Hotkeys.swift registerHotkey` | none at launch (aTakenHotkeyKeepsTheOldOne covers settings) |
| AC16 | built | `ModelCapture.swift`, `FocusRunner.swift` | eventsCarryNoTextAndVersionOnlyWhenStarted (log only) |
| AC17 | built | `Shell.swift handle` and the capture panel | none |

### US-27

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2, AC3, AC4, AC5, AC6, AC7, AC8, AC9 | built | `Runner.swift`, `Output.swift`, `Views.swift` | readsMatchTheExamples, listFiltersCombineAndCount, hashFixtures |
| AC10 | not testable here (needs a run); reports/timings.txt gives p95 under 183 ms for every command | `Runner.swift` | none |
| AC11 | built | `Runner.swift`, `Output.swift`, `Views.swift` | readsMatchTheExamples, listFiltersCombineAndCount, hashFixtures |

### US-28

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2, AC3, AC4, AC5, AC6 | built | `Runner.swift`, `Views.swift` | readsMatchTheExamples, horizonsHideLaterTasksOnly |
| AC7, AC8 | built | `Runner.swift`, `Output.swift` | none direct |
| AC9, AC10 | built | `Runner.swift`, `Views.swift` | readsMatchTheExamples, horizonsHideLaterTasksOnly |

### US-29

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2, AC3, AC4, AC5, AC6, AC7, AC8 | built | `ArmEngine.swift start`, `Timer.swift SlotTimes.plan` | aRunningSlotStartsFocusAndBreak, aShortSlotHasNoBreak, slotSplit, contractOneCannotRunABreakAlone, theTimerFlowWithTheStintStandIn |
| AC9 | built | `ArmEngine.swift start`, `DayPlanModel.swift TimerLink` | theDayPlanRoundTrips (the stored record) |

### US-30

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2, AC3 | built | `ArmEngine.swift`, `AppScheduler.swift pass` | anArmedSlotThatPassesIsMissed, aRefusalBecauseAnotherTimerRunsWaits, theEntryArmedFirstGoesFirstAndTheOtherWaits, theRunningCountsEndedOnlyFiveSecondsPastItsEnd, theTimerFlowWithTheStintStandIn |
| AC4, AC5 | built | `ArmEngine.swift`, `AppScheduler.swift` | none complete |
| AC6, AC7, AC8, AC9 | built | `ArmEngine.swift`, `AppScheduler.swift pass` | anArmedSlotThatPassesIsMissed, aRefusalBecauseAnotherTimerRunsWaits, theEntryArmedFirstGoesFirstAndTheOtherWaits, theRunningCountsEndedOnlyFiveSecondsPastItsEnd, theTimerFlowWithTheStintStandIn |
| AC10 | fixed after the review | `ModelDay.swift` (line 87) | none |

### US-31

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `ArmEngine.swift replan` | theTimerFlowWithTheStintStandIn (partly) |
| AC2 | fixed after the review | `ArmEngine.swift replan, start` | movingAnArmedSlotToNowRequestsIt |
| AC3, AC4, AC5 | built | `ArmEngine.swift replan` | movingARunningSlotRetimesOnContractTwoAndRestartsOnOne (AC3) |
| AC6, AC7 | built | `ArmEngine.swift replan` | movingARunningSlotLaterStopsItAndArmsIt (AC6) |
| AC8 | built | `ArmEngine.swift replan` | movingARunningSlotRetimesOnContractTwoAndRestartsOnOne (AC3) |
| AC9 | built | `ArmEngine.swift replan` | movingARunningSlotLaterStopsItAndArmsIt (AC6) |
| AC10 | fixed after the review | `ArmEngine.swift replan`, `ModelDay.swift noticeEffects` | failedRequestEventsNameTheTask |
| AC11 | built | `ArmEngine.swift replan` | none |
| AC12 | built | `ArmEngine.swift settle, start` | anEndedTimerEndsItsEntryButNotWhileItSettles (first half) |
| AC13 | built | `ArmEngine.swift start` | none (the hook `beforeRequest` is not used by a test) |

### US-32

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | fixed after the review | `ArmEngine.swift takeOff` | doneStopsATimerWhoseRefIsTheTask (one entry), completingStopsTheTimerOnce |
| AC2 | built | `ArmEngine.swift takeOff` | theMainFlowWritesThroughTheKBCommand |
| AC3 | built | `Timer.swift TimerOwnership.owns` | doneStopsATimerWhoseRefIsTheTask (partly) |
| AC4 | fixed after the review | `ArmEngine.swift stopTimer, takeOff` | takeOffStopsDisarmsAndRemoves (one entry), theTimerStopsOnlyForItsOwnEntry |
| AC5 | built | `DayPlanner.swift` | hidingABoardAndSwitchingTheBackendTakeEntriesOff |
| AC6 | built | `Runner.swift` | movingToAHiddenBoardTakesTheEntryOff |
| AC7 | built | `Timer.swift TimerOwnership.owns` | doneStopsATimerWhoseRefIsTheTask (partly) |
| AC8 | built | `Timer.swift TimerOwnership.owns` | takeOffStopsDisarmsAndRemoves (partly) |
| AC9 | built; partly: the notice of a failed stop does not name the task (no text in texts.json, spec gap 3) | `ArmEngine.swift takeOff`, `AppScheduler.swift timerView`, `ModelWrites.swift` | aFailedStopOnCompletionIsANoticeAndRetriedOnce |
| AC10 | built | `ArmEngine.swift` | aFailedStopOnCompletionIsANoticeAndRetriedOnce, aRetriedStopStopsTheTimerItWasMeantFor, aRetriedStopLeavesATimerThatIsNotQuadrantsOwn |
| AC11, AC12 | built | `ArmEngine.swift start` | none complete (aStartRequestInFlightIsNotMarkedMissed covers the state only) |
| AC13 | fixed after the review | `ModelDay.swift syncDayWithBoards`, `AppScheduler.swift completeOutside` | aTaskDoneOutsideStopsItsTimer, aTaskDoneOutsideLeavesTheDayPlanInStep, goneTask, entriesOfATaskThatIsGoneLeave |

### US-33

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2, AC3 | built | `ModelDay.swift stopTimer`, `DayPlanner.swift`, `ArmEngine.swift` | anArmedSlotStartsOnTimeAndStops, theTomatoArmsAndDisarms, theTomatoArmsDisarmsAndStartsInsideTheSlot, stopWorksForAnyTimerAndSaysWhenStintIsMissing, aStopThatFailsIsReported |
| AC4 | built | `ModelDay.swift`, `ArmEngine.swift` | none |
| AC5 | built | `ModelDay.swift stopTimer`, `DayPlanner.swift`, `ArmEngine.swift` | anArmedSlotStartsOnTimeAndStops, theTomatoArmsAndDisarms, theTomatoArmsDisarmsAndStartsInsideTheSlot, stopWorksForAnyTimerAndSaysWhenStintIsMissing, aStopThatFailsIsReported |
| AC6 | built | `ModelDay.swift`, `ArmEngine.swift` | none |
| AC7, AC8 | built | `ModelDay.swift stopTimer`, `DayPlanner.swift`, `ArmEngine.swift` | anArmedSlotStartsOnTimeAndStops, theTomatoArmsAndDisarms, theTomatoArmsDisarmsAndStartsInsideTheSlot, stopWorksForAnyTimerAndSaysWhenStintIsMissing, aStopThatFailsIsReported |

### US-34

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Workspace.swift`, `Runner.swift`, `ModelSettings.swift setShown` | hidingABoardTakesItsOpenEntriesOffTheDay, aHiddenBoardTakesItsTasksOffTheDay, readsMatchTheExamples (each a part) |
| AC2 | fixed after the review | `AppModel.swift findMissingIds`, `ModelLoading.swift` | none for the unchanged file |
| AC3, AC4, AC5, AC6 | built | `Workspace.swift`, `Runner.swift`, `ModelSettings.swift setShown` | hidingABoardTakesItsOpenEntriesOffTheDay, aHiddenBoardTakesItsTasksOffTheDay, readsMatchTheExamples (each a part) |
| AC7 | out of scope |  |  |
| AC8, AC9 | built | `Workspace.swift`, `Runner.swift`, `ModelSettings.swift setShown` | hidingABoardTakesItsOpenEntriesOffTheDay, aHiddenBoardTakesItsTasksOffTheDay, readsMatchTheExamples (each a part) |
| AC10 | built | `Runner.swift` | refusalsAndFailuresGiveTheirExitCodes |

### US-35

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Workspace.swift`, `FocusCLIKit/Runner.swift` | theMainFlowWritesThroughTheKBCommand |
| AC2 | built | `Store.swift kbBoards` | readsMatchTheExamples (no extra file in the folder) |
| AC3, AC4 | built | `BoardFormat.swift` | "Version 0 lines read (AD-04, US-35 AC3, AC4)" |
| AC5 | built | `Runner.swift`, `Output.swift` | none |
| AC6 | built | `Output.swift` | refusalsAndFailuresGiveTheirExitCodes |
| AC7 | built | `Output.swift` | none |
| AC8 | built (nothing is cached between runs) | `Store.swift BoardReader.read` | none |
| AC9 | built | `Trust.swift` | trustChecks |
| AC10 | built | `Commands.swift` | none |
| AC11 | built | `Store.swift kbBoards`, `Output.swift` | aBrokenBoardListKeepsTheLastBoards (app side) |
| AC12 | built | `Store.swift BoardReader.read` | notDownloadedAndUnreadableBoardsRefuse (partly) |

### US-36

Out of scope of run 2 (phase 3). The folder backend exists since run 1 (D2) and passes the contract suite: `ContractTests`.

### US-37

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | fixed after the review | ModelFirstRun.swift firstChooseFolder, firstChooseCommand, storeFirst | theFirstRunStoresTheKnowledgeBase, theFirstRunStoresTheKnowledgeBase |
| AC2 | out of scope |  |  |
| AC3 | built | ModelFirstRun.swift firstChooseFolder | theFirstRunStoresTheKnowledgeBase (step only, not the settings file) |
| AC4, AC5 | out of scope |  |  |
| AC6 | built | ModelFirstRun.swift firstCalendars; CalendarSource.swift defaultCalendarId | theFirstRunCanUseTheCloudFolderAndPickCalendars |
| AC7 | built | ModelFirstRun.swift firstCalendars; ModelDay.swift refreshCalendar | theCalendarShowsWhenItMay (state only, not through the first run) |
| AC8 | fixed after the review | ModelLoading.swift folderGone, chooseFolderAgain; MainPage.swift StoragePage | aFolderThatIsGoneIsNamedAndComesBack, goneFolder |
| AC9 | out of scope |  |  |
| AC10 | built | ModelLoading.swift folderGone | aFolderThatIsGoneIsNamedAndComesBack (comes back after the limit, not inside it) |
| AC11 | not testable here: needs a file access recorder; no read outside the named folders was seen in the first-run code | ModelFirstRun.swift; Seams.swift | none |
| AC12 | built | ModelFirstRun.swift firstPhotos; ModelExtras.swift showAlbumPhoto; HomePage.swift HomeBand | none (theFirstRunCanUseTheCloudFolderAndPickCalendars covers the refusal step only) |
| AC13 | built | ModelFirstRun.swift firstChooseCommand | theFirstRunStoresTheKnowledgeBase (the first write is not checked) |
| AC14 | built | ModelFirstRun.swift firstChooseCommand; Trust.swift check | theFirstRunStoresTheKnowledgeBase, trustChecks |
| AC15 | out of scope |  |  |
| AC16 | built | ModelLoading.swift folderGone; MainPage.swift LoadingPage | aFolderThatIsGoneIsNamedAndComesBack (loading at launch, not at 30 s) |
| AC17 | fixed after the review | ModelLoading.swift storageProblem | aBrokenBoardListKeepsTheLastBoards |

### US-38

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | built | Workspace.swift content; ModelLoading.swift settleIds | idsAreGivenAndPrefixesResolve, assignIdsKeepsTheLineText |
| AC3, AC4 | built | Runner.swift add | theMainFlowWritesThroughTheKBCommand (AC3) |
| AC5 | built | Workspace.swift locate | idsAreGivenAndPrefixesResolve, readsMatchTheExamples |
| AC6 | built | Workspace.swift allBoardTasks | aMoveJournalsBeforeTheCallAndReadsSettleCopies |
| AC7 | out of scope |  | twoOpenCopiesOfOneIdAreSplit |
| AC8 | built | Workspace.swift allBoardTasks | identicalCopiesAreSettledToOne |
| AC9 | fixed after the review | Workspace.swift content; ModelLoading.swift settleIds; ModelWrites.swift update | none |
| AC10 | built | Workspace.swift content | aNewerBoardFormatIsReadOnly |
| AC11, AC12 | built | Workspace.swift content | none |
| AC13 | built | Runner.swift checkId | usageErrorsComeFirstAndAreOneLine |

### US-39

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | built | Runner.swift add | theMainFlowWritesThroughTheKBCommand (part of AC2) |
| AC3 | built | Runner.swift add | anAddWithAStoredIdWritesNothing, addReadsBackAndRetryIsUnchanged |
| AC4 | built | Validation.swift; ModelCapture.swift submitCapture | refusalsAndFailuresGiveTheirExitCodes, fieldLimits |
| AC5 | built | Validation.swift | fieldLimits |
| AC6, AC7, AC8 | built | BoardFormat.swift | "Escaped title tokens round trip", "Description lines that look like subtasks are escaped" |
| AC9, AC10, AC11 | built | Validation.swift | fieldLimits |
| AC12 | built | Runner.swift add | refusalsAndFailuresGiveTheirExitCodes |
| AC13, AC14 | built | Runner.swift add | none |

### US-40

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | Runner.swift edit; ModelWrites.swift setTitle | updateChecksTheHashAfterApplying, typedTextIsSavedRevertedAndRefused |
| AC2 | built | Runner.swift edit | none for the whole criterion |
| AC3, AC4 | built | Runner.swift move; ModelWrites.swift moveTo | theMainFlowWritesThroughTheKBCommand, theBoardsLoadAndAChangeIsStoredThroughFocus |
| AC5 | built | Runner.swift move; ModelWrites.swift moveTo | moveKeepsTheIdAndLeavesNoCopy, theBoardsLoadAndAChangeIsStoredThroughFocus |
| AC6, AC7, AC8 | built | Runner.swift state; ModelWrites.swift setState | theBoardsLoadAndAChangeIsStoredThroughFocus (AC6), theMainFlowWritesThroughTheKBCommand (AC8) |
| AC9, AC10 | built | Runner.swift due; ModelWrites.swift setDue | theMainFlowWritesThroughTheKBCommand |
| AC11 | built | Runner.swift commandType | usageErrorsComeFirstAndAreOneLine (another unknown command) |
| AC12 | built | Runner.swift edit | theMainFlowWritesThroughTheKBCommand (exit code only) |
| AC13 | built | Runner.swift edit | theMainFlowWritesThroughTheKBCommand |
| AC14 | built | Validation.swift | fieldLimits |
| AC15 | built | Runner.swift edit | aLostAnswerRetriedIsSuccessNotAConflict |
| AC16 | built | Runner.swift edit | none for the whole criterion |

### US-41

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | Store.swift kbBoards | readsMatchTheExamples |
| AC2 | built | Views.swift MatrixView.build; MatrixPage.swift sections | readsMatchTheExamples (part) |
| AC3, AC4 | built | Views.swift MatrixView.build | setStateAndUnknownTokensSurvive (other tokens, not a key) |
| AC5 | built | ModelSettings.swift renameQuadrant | quadrantsAreRenamedAddedAndRemoved |
| AC6, AC7, AC8 | built | ModelSettings.swift addQuadrant; QuadrantRules | quadrantKeysFromLabels, quadrantsAreRenamedAddedAndRemoved |
| AC9, AC10 | built | ModelSettings.swift saveQuadrants | quadrantKeysFromLabels, quadrantsAreRenamedAddedAndRemoved |
| AC11 | built | BoardFormat.swift | "Unknown tokens and child lines keep their place" |
| AC12 | built | Settings.swift quadrants | none |

### US-42

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | Runner.swift done, state; ModelWrites.swift markDone | completeMovesToTheDoneFileTargetFirst, doneAndRestoreMoveTheTask |
| AC2, AC3 | built | Views.swift DoneList.build; AppModel.swift BoardCache.done | theDoneListKeepsTheWindow, readsMatchTheExamples |
| AC4 | built | Runner.swift restore; ModelWrites.swift restore | completeMovesToTheDoneFileTargetFirst, doneAndRestoreMoveTheTask |
| AC5 | built | Runner.swift restore | none |
| AC6 | built | Runner.swift done | theMainFlowWritesThroughTheKBCommand |
| AC7 | built | Runner.swift done, state; ModelWrites.swift markDone | completeMovesToTheDoneFileTargetFirst, doneAndRestoreMoveTheTask |
| AC8 | fixed after the review | Runner.swift restore; ModelWrites.swift failed | none |
| AC9 | built | Views.swift DoneList.build; AppModel.swift BoardCache.done | theDoneListKeepsTheWindow, readsMatchTheExamples |
| AC10 | fixed after the review | Workspace.swift applyFirstSeen, flushFirstSeen; AppModel.swift BoardCache.load | aDoneTaskWithoutATimeGetsItsFirstSeenTime, aFirstSeenTimeIsWrittenWithTheNextWrite (CLI only) |
| AC11, AC12 | built | Runner.swift restore | none |
| AC13 | built | Runner.swift restore | theMainFlowWritesThroughTheKBCommand |
| AC14 | built | Runner.swift restore | none |
| AC15 | built | BoardEngine.swift | none |
| AC16 | fixed after the review | Workspace.swift applyFirstSeen, flushFirstSeen; AppModel.swift BoardCache.load | aDoneTaskWithoutATimeGetsItsFirstSeenTime, aFirstSeenTimeIsWrittenWithTheNextWrite (CLI only) |
| AC17 | built | Runner.swift state | theMainFlowWritesThroughTheKBCommand |
| AC18 | built | Runner.swift state | none |
| AC19 | fixed after the review | Workspace.swift applyFirstSeen, flushFirstSeen; AppModel.swift BoardCache.load | aDoneTaskWithoutATimeGetsItsFirstSeenTime, aFirstSeenTimeIsWrittenWithTheNextWrite (CLI only) |

### US-43

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | Workspace.swift write; ModelWrites.swift conflicted | refusalsAndFailuresGiveTheirExitCodes, anOutsideChangeShowsAndTheOutsideVersionWins |
| AC2 | built | BoardEngine.swift | none |
| AC3 | built | Workspace.swift write; ModelWrites.swift conflicted | refusalsAndFailuresGiveTheirExitCodes, anOutsideChangeShowsAndTheOutsideVersionWins |
| AC4 | built | Workspace.swift writer; ModelLoading.swift writer | none |
| AC5, AC6 | built | Workspace.swift alreadyApplied | aLostAnswerRetriedIsSuccessNotAConflict |
| AC7, AC8 | built | Workspace.swift alreadyApplied | none |
| AC9, AC10, AC11 | out of scope |  | aCrashBeforeTheReplaceLeavesTheBoardWhole, anOutsideChangeBeforeTheReplaceIsMergedNotLost, aBoardThatKeepsChangingFailsCleanly |
| AC12 | built | ChangeStream.swift BoardChangeStream (the app itself uses ModelLoading.swift watchBoards) | oneEventPerChangedBoardAndNoneForATouch, fileEventsTellAboutARealWrite |

### US-44

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2 | built | Workspace.swift write; ModelCapture.swift submitCapture | aCaptureIsStoredOnceAlsoAfterAFailure |
| AC3 | built | ProcessRunner.swift run | none |
| AC4 | built | Runner.swift edit | refusalsAndFailuresGiveTheirExitCodes |
| AC5 | built | Workspace.swift boardWriter | none |
| AC6 | fixed after the review | Runner.swift add; ModelWrites.swift keepFailed, saved | refusalsAndFailuresGiveTheirExitCodes, aQuarantinedTitleNamesTheReason |
| AC7 | out of scope |  | aFullDiskWritesNothing |
| AC8 | built | Workspace.swift write | aNewerBoardFormatRefusesEveryWrite |
| AC9, AC10 | built | Workspace.swift content, errorClass | aNewerBoardFormatIsReadOnly (part of AC9) |
| AC11 | fixed after the review | ModelWrites.swift failed, discard; Notices.swift discardFailure | discardPutsTheStoredTaskBack (a quadrant change, cause locked) |
| AC12 | built | FocusRunner.swift run; ProcessRunner.swift run | aHangingCallIsCutOff |

### US-45

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | BoardFormat.swift | "Unreadable task lines are reported with their line number" |
| AC2 | fixed after the review | Store.swift BoardReader.read; MatrixPage.swift BoardStateLine | "Unreadable task lines are reported with their line number" |
| AC3, AC4 | built | BoardFormat.swift | "Unknown tokens and child lines keep their place" |
| AC5, AC6, AC7 | built | Store.swift BoardReader.read; CommonViews.swift readOnlyReason | notDownloadedAndUnreadableBoardsRefuse |
| AC8 | built | BoardFormat.swift | "CRLF and no final newline are kept" |
| AC9 | built | Store.swift BoardReader.read | none |
| AC10 | fixed after the review | Store.swift BoardReader.read; MatrixPage.swift BoardStateLine | aLargeBoardAndDoneFileGiveCapacityNotices |
| AC11, AC12 | built for the CLI; the app has no text for it (spec gap 4) | Workspace.swift boards; Store.swift readDone | none |
| AC13 | built | BoardFormat.swift | "Version 0 lines read" (reading only) |
| AC14 | built | BoardFormat.swift | none |

### US-46

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built; the app follows through ModelLoading.swift stateChanged | StateStore.swift updateDay, updateSettings | none |
| AC2 | built | StateStore.swift | none |
| AC3 | fixed after the review | StateStore.swift setAside; ModelLoading.swift start | aDamagedDayPlanIsSetAsideAndReset, damagedSettings |
| AC4 | built | StateStore.swift updateSettings; ModelLoading.swift noticeStateFiles | aNewerSettingsFileIsReadOnly |
| AC5 | built | StateStore.swift | none |
| AC6 | built | StateStore.swift withLock | aHeldStateLockIsBusy |
| AC7, AC8, AC9 | built | StateStore.swift | none |
| AC10, AC11 | built; the app follows through ModelLoading.swift stateChanged | StateStore.swift updateDay, updateSettings | none |

### US-47

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | Workspace.swift write, flushEvents | writesAreLoggedWithSourceAndHash |
| AC2, AC3 | built | Workspace.swift source | none |
| AC4 | built | EventLog.swift append | itRotatesAtOneMegabyteAndReadsNewestFirst |
| AC5 | fixed after the review | Workspace.swift flushEvents; ModelLoading.swift logNow | none |
| AC6 | built | EventLog.swift read | itRotatesAtOneMegabyteAndReadsNewestFirst |
| AC7 | not testable here: needs the credential scan after a full run |  | none |
| AC8 | built | Runner.swift calendar | none |
| AC9 | fixed after the review | Runner.swift backendSet; ModelSettings.swift switchBackend, setCommand; ModelFirstRun.swift storeFirst | none |

### US-48

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | Views.swift Horizon.hides, MatrixView.build; CommonViews.swift HiddenCountLine | horizonsHideLaterTasksOnly |
| AC2 | built | CommonViews.swift HiddenCountLine; AppModel.swift horizon | none |
| AC3 | built | AppModel.swift showAllDates (memory only) | none |
| AC4 | built | CommonViews.swift HiddenCountLine; AppModel.swift horizon | none |
| AC5 | built | Views.swift homeList; HomePage.swift | homeListCountsWhatTheHorizonHides |
| AC6 | built | ModelLoading.swift clockChanged, timePassed | none (midnightTurnsTheDayAndAChosenDayStays covers the date only) |
| AC7 | built | Views.swift Horizon.hides, MatrixView.build; CommonViews.swift HiddenCountLine | horizonsHideLaterTasksOnly |
| AC8 | built | CommonViews.swift HiddenCountLine | horizonsHideLaterTasksOnly |

### US-49

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | fixed after the review | Notices.swift waitingNotices; StatusItem.swift draw | aRefusedWriteIsKeptAndTriedAgain (no popover, no icon) |
| AC2 | out of scope |  | aCopyInTheFolderIsAskedAboutOnce |
| AC3 | built | AppScheduler.swift MissedNotice; ModelDay.swift apply | aMissedSlotLeavesOneNoticeThatSurvivesARestart, missedNoticesSurviveInTheDayFile |
| AC4 | built | Notices.swift noticeStintFailed | none |
| AC5 | built | ModelDay.swift apply | none |
| AC6 | partly: the mark shows; the name of a paused timer does not count the notices (no text, D32) | StatusItem.swift state | everyStateHasItsNameAndMark |
| AC7 | fixed after the review | Notices.swift dismiss; ModelLoading.swift storageProblem | aMissedSlotLeavesOneNoticeThatSurvivesARestart (missed slot only) |
| AC8 | out of scope |  | aCopyInTheFolderIsAskedAboutOnce |
| AC9 | fixed after the review | Shell.swift applicationShouldTerminate, quitWarning | none |
| AC10 | fixed after the review | Notices.swift noticeMissed, notify; Notifier.swift send | aMissedSlotLeavesOneNoticeThatSurvivesARestart |
| AC11 | out of scope |  | aCopyInTheFolderIsAskedAboutOnce |
| AC12 | built | ModelLoading.swift askCopies, noteCopies | aCopyInTheFolderIsAskedAboutOnce |
| AC13, AC14 | built | ModelLoading.swift askCopies; Store.swift folderBoards | none (only the copy answer is tested) |
| AC15 | fixed after the review | Notices.swift noticesSeen; CommonViews.swift NoticeStack.shown | hiddenNotices |

### US-50

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Runner.swift plan`, `DayRules.swift nextFreeQuarter` | nextFreeQuarterAndOverlaps, aTaskTakesTheNextFreeQuarterAndMovesTheSecondTime |
| AC2, AC3 | built | `Runner.swift plan, day` | theMainFlowWritesThroughTheKBCommand (`--at`), theTimerFlowWithTheStintStandIn (`--length`); none for `--date` |
| AC4, AC5 | built | `Runner.swift unplan` | theTimerFlowWithTheStintStandIn |
| AC6 | built | `DayPlanner.swift place` | aTaskTakesTheNextFreeQuarterAndMovesTheSecondTime |
| AC7 | built | `ArmEngine.swift takeOff` (completed title), `Runner.swift done` | aFailedStopOnCompletionIsANoticeAndRetriedOnce (entry marked done) |
| AC8 | built | `Runner.swift calendar, plan` | none |
| AC9 | built | `TimeMath validStartMinute` | movingFollowsTheDstGap, anEntryOverMidnightIsCutAndDSTGapsMove |
| AC10 | built | entries hold local minutes, `Runner.swift day` | none |
| AC11 | built | `DayRules.swift pruned`, `Runner.swift day` | dayDropsQuickItemsOfEarlierDays |
| AC12 | built | `Runner.swift plan` | theTimerFlowWithTheStintStandIn (two tasks at 10:00) |
| AC13 | built | `Runner.swift plan, day` | none |
| AC14, AC15 | built | `Runner.swift plan` | inputGrammar (25:00); none for the exit codes of plan |
| AC16 | built | `Runner.swift unplan` | none |
| AC17 | built | `DayRules.swift nextFreeQuarter` | nextFreeQuarterAndOverlaps |

### US-51

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | `Runner.swift start`, `ArmEngine.swift startRequest` | theTimerFlowWithTheStintStandIn (exit 7), otherRefusalsFailuresAndMissingStintMarkTheSlotMissed |
| AC2, AC3 | built | `ArmEngine.swift startRequest, settle`, `Runner.swift start` | otherRefusalsFailuresAndMissingStintMarkTheSlotMissed (entry and outcome, not stderr) |
| AC4 | built | `ArmEngine.swift settle` | aLostAnswerWithOurTimerShowingCountsAsStarted (status shows the timer before the request) |
| AC5 | built | `Timer.swift TimerOwnership.owns` | none |
| AC6 | built | `Adapters.swift contractVersion, start` | none |
| AC7 | built; an unreadable status file is now reported | `Adapters.swift readStatus`, `ArmEngine.swift start` | none |
| AC8 | built | `Runner.swift status` | statusSaysNotInstalledWhenTheProgramIsGone, theTimerFlowWithTheStintStandIn |
| AC9 | built | `Adapters.swift start` | none |

### US-52

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | Runner.swift show | readsMatchTheExamples (exit code) |
| AC2 | built | Runner.swift, Output.swift | none for the whole criterion |
| AC3, AC4 | built | Commands.swift; Runner.swift helpText | helpAndVersionNeedNoBackend (some commands), helpForOneCommandIsThatCommandsHelp |
| AC5 | built | Runner.swift, Output.swift | none for the whole criterion |
| AC6 | built | Output.swift | readsMatchTheExamples |
| AC7, AC8 | built | Output.swift | colourOnlyOnATerminal |
| AC9 | built | Runner.swift usageFailure | usageErrorsComeFirstAndAreOneLine |
| AC10, AC11 | built | Runner.swift, Output.swift | none for the whole criterion |
| AC12 | built | Runner.swift done | theMainFlowWritesThroughTheKBCommand |
| AC13 | not testable here: timing on the reference machine (tools/perf.py) |  | none |
| AC14 | built | Workspace.swift source | theMainFlowWritesThroughTheKBCommand |

### US-53

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1, AC2, AC3, AC4 | built | Runner.swift list, home; Views.swift Horizon | horizonsHideLaterTasksOnly, readsMatchTheExamples (matrix only) |
| AC5 | built | Runner.swift usageFailure | none |
| AC6 | built | Runner.swift usageFailure | usageErrorsComeFirstAndAreOneLine |
| AC7 | built | Runner.swift list, home; Views.swift Horizon | horizonsHideLaterTasksOnly, readsMatchTheExamples (matrix only) |
| AC8, AC9, AC10 | built | Views.swift Horizon.init | none confirmed (inputGrammar was not read) |
| AC11 | built | Views.swift Horizon.hides | horizonsHideLaterTasksOnly |

### US-54

| Criterion | Status | Code | Own tests |
|---|---|---|---|
| AC1 | built | Runner.swift day | readsMatchTheExamples |
| AC2 | built | Runner.swift calendar | none |
| AC3 | built | Runner.swift calendar | readsMatchTheExamples |
| AC4, AC5 | built | Runner.swift start | theTimerFlowWithTheStintStandIn |
| AC6 | built | Runner.swift start | refusalsAndFailuresGiveTheirExitCodes |
| AC7, AC8 | built | Runner.swift stop | theTimerFlowWithTheStintStandIn |
| AC9, AC10 | built | Runner.swift disarm | theTimerFlowWithTheStintStandIn |
| AC11 | built | Runner.swift status | theTimerFlowWithTheStintStandIn (part) |
| AC12, AC13, AC14 | built | Runner.swift stop, start | none |

## Criteria without an own test

211 of 629. The black box suite of the factory is not visible to this build.

- US-01: AC2, AC3, AC4, AC5, AC7, AC11, AC13
- US-02: AC4, AC6, AC7, AC8, AC9, AC10, AC11, AC12, AC17
- US-03: AC8
- US-04: AC2, AC4, AC5, AC6, AC8, AC9, AC10, AC14, AC15
- US-05: AC5, AC6, AC9
- US-06: AC3, AC7, AC8
- US-07: AC5, AC6
- US-08: AC5, AC6, AC7, AC8, AC9, AC11
- US-09: AC1, AC2, AC6, AC7, AC8, AC11, AC13, AC16
- US-10: AC4, AC5, AC8, AC10, AC13, AC14, AC15
- US-11: AC3, AC4, AC6, AC8, AC10, AC11
- US-12: AC6, AC7, AC8
- US-13: AC6, AC10
- US-14: AC3
- US-15: AC4, AC8, AC9, AC11, AC13
- US-16: AC2, AC3
- US-17: AC3, AC5, AC11, AC15, AC19, AC20
- US-18: AC3, AC5, AC6, AC9
- US-19: AC4, AC5, AC16, AC19, AC22
- US-20: AC1, AC3, AC4, AC5, AC6, AC7, AC8, AC9, AC10, AC11, AC12, AC14
- US-21: AC1, AC2, AC3, AC6, AC7, AC8, AC9, AC10
- US-22: AC1, AC2, AC4, AC5
- US-25: AC11
- US-26: AC3, AC4, AC6, AC8, AC13, AC15, AC17
- US-27: AC10
- US-28: AC7, AC8
- US-30: AC4, AC5, AC10
- US-31: AC11, AC13
- US-32: AC11, AC12
- US-33: AC4, AC6
- US-34: AC2
- US-35: AC5, AC7, AC8, AC10
- US-37: AC11, AC12
- US-38: AC9, AC11, AC12
- US-39: AC13, AC14
- US-40: AC2, AC16
- US-41: AC12
- US-42: AC5, AC8, AC11, AC12, AC14, AC15, AC18
- US-43: AC2, AC4, AC7, AC8
- US-44: AC3, AC5
- US-45: AC9, AC11, AC12, AC14
- US-46: AC1, AC2, AC5, AC7, AC8, AC9, AC10, AC11
- US-47: AC2, AC3, AC5, AC7, AC8, AC9
- US-48: AC2, AC3, AC4, AC6
- US-49: AC4, AC5, AC9, AC13, AC14
- US-50: AC8, AC10, AC13, AC16
- US-51: AC5, AC6, AC7, AC9
- US-52: AC2, AC5, AC10, AC11, AC13
- US-53: AC5, AC8, AC9, AC10
- US-54: AC2, AC12, AC13, AC14
