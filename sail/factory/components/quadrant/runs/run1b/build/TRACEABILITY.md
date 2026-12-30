# Traceability: run 1 stories to code and tests

Scope from build.yaml: 27 stories, the shared core and the `focus` CLI. "App part" marks criteria
that need the macOS app, which is not in run 1. Test files: `CT` ContractTests, `AT` ArmEngineTests,
`CO` CoreTests, `BF` BoardFormatTests, `CLI` CLITests (all under Tests/).

| Story | Code | Tests | Status |
|---|---|---|---|
| US-05 Order by date, mark overdue | Views.swift (TaskOrder, MatrixView), Output.swift (taskLine, colour) | CO horizonsHideLaterTasksOnly, CLI readsMatchTheExamples, colourOnlyOnATerminal | built |
| US-16 Optional duration | Model, BoardFormat (dur token), Validation (1 to 1440), Runner add/edit/plan | BF, CO fieldLimits, CLI theMainFlow | built |
| US-25 One backend in settings | Settings, Workspace.backend, Runner backendSet | CLI helpAndVersionNeedNoBackend, hidingABoardAndSwitchingTheBackend | built; settings screen is an app part |
| US-27 Read boards and tasks in the terminal | Runner boards/matrix/home/list/show | CLI readsMatchTheExamples, tools/check_examples.py | built |
| US-28 Time horizon | Views.swift Horizon | CO horizonsHideLaterTasksOnly, CLI | built; horizon control in the app is an app part |
| US-29 Focus and break split | DayRules.swift SlotTimes, ArmEngine.startRequest | AT aRunningSlotStartsFocusAndBreak, aShortSlotHasNoBreak, contractOneCannotRunABreakAlone | built |
| US-30 One timer at a time | ArmEngine.start/settle, Adapters StintCLI | AT aRefusalBecauseAnotherTimerRunsWaits, CLI theTimerFlow | built |
| US-31 Timer stays with a replanned task | ArmEngine.replan | AT movingARunningSlot..., movingAnArmedSlotToNowRequestsIt | built |
| US-32 End a timer when a task completes or leaves the day | ArmEngine.takeOff, Runner done/unplan/move/hide | AT takeOffStopsDisarmsAndRemoves, aFailedStopOnCompletion..., CLI movingToAHiddenBoard... | built |
| US-34 Choose shown boards | Settings.hiddenBoards, Runner boardsSetHidden | CO quadrantKeysFromLabels, CLI hidingABoard..., refusalsAndFailures | built |
| US-35 KB boards as backend | BoardCatalog.kbBoards, KBCommandWriter, kb-write-standin | CT (kb backend), CLI theMainFlowWritesThroughTheKBCommand | built |
| US-36 Plain folder backend | BoardCatalog.folderBoards, FolderWriter, BoardEngine | CT (folder backend), CO conflictAndPossibleCopiesAreNoticed | built (beyond run 1 scope, DEVIATIONS D2) |
| US-38 Stable ids | TaskID, Workspace ids and duplicates, BoardEngine.assignIds | CT assignIdsKeepsTheLineText, CO idsAreGiven..., twoOpenCopies..., identicalCopies... | built |
| US-39 Add a task with details | Runner add, Validation, BlockWriter.newBlock | CT addReadsBack..., CLI theMainFlow, refusalsAndFailures | built |
| US-40 Change a task | Runner edit/move/state/due, BoardEngine.update | CT updateChecksTheHashAfterApplying, CLI | built |
| US-41 Boards and quadrants from configuration | Settings.quadrants, QuadrantRules, BoardCatalog | CO quadrantKeysFromLabels, CT setStateAndUnknownTokensSurvive | built; quadrant editing is an app part |
| US-42 Complete and restore within a day | BoardEngine complete/restore, DoneList, Runner done/restore/completed | CT completeMovesToTheDoneFile..., CO theDoneListKeepsTheWindow, CLI | built |
| US-43 Merge outside changes | BoardEngine merge with hash check, FileWriter | AT/CT anOutsideChangeBeforeTheReplaceIsMergedNotLost, aBoardThatKeepsChangingFailsCleanly | built; live file watching is an app part |
| US-44 Never show a failed save as saved | FileWriter, error mapping, exit codes | CT aCrash..., aFullDisk..., aStopBetweenTargetAndSource..., CLI refusalsAndFailures | built |
| US-45 Keep what is not understood | TaskLine unknown tokens, unreadable lines, newer format read only | BF, CT setStateAndUnknownTokensSurvive, CO aNewerBoardFormatIsReadOnly | built |
| US-46 Share day plan and settings safely | StateStore (lock, set aside, newer schema) | CO StateStoreTests | built |
| US-47 Log without task contents | EventLog, Workspace.flushEvents | CO EventLogTests, writesAreLogged..., CLI (kb-requests has no text) | built |
| US-50 Plan a task and take it off | Runner plan/unplan, DayRules | CO nextFreeQuarterAndOverlaps, AT anEntryOverMidnight..., CLI | built |
| US-51 Timer app missing or failing | StintCLI, ArmEngine outcomes, status | AT otherRefusals..., CLI theTimerFlow (Stint missing) | built |
| US-52 Scripts and agents | --json everywhere, exit codes, usage errors, --source | CLI usageErrorsComeFirst..., helpAndVersion... | built |
| US-53 Horizon in the terminal | --within on matrix/home/list, refused on completed/day | CLI readsMatchTheExamples, usageErrors... | built |
| US-54 Day and timer in the terminal | Runner day/start/stop/disarm/status | CLI theTimerFlow, readsMatchTheExamples | built |

## Gherkin scenarios

The in-scope feature files hold 327 scenarios. They are not run as Gherkin in this build (no
feature runner, DEVIATIONS D7). The tests above check the behaviours by hand-written cases; the
number of acceptance criteria without a one-to-one test was not counted scenario by scenario, so
by DOD-03 they count as not met until mapped.

## Example transcripts

`tools/check_examples.py` runs every example of `specs/ux/cli/examples` that has no "Given" line on
a fresh fixture: 53 of 67 match stdout, stderr and the exit code byte for byte. The 14 others depend
on an earlier example or an unstated fixture change (for example "No backend set" without a Given);
their scenarios were run by hand or in CLITests with the needed state.
