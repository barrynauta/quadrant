# Quadrant: macOS wireframes (step 4)

Low fidelity on purpose: grey boxes, real texts from [texts.json](../texts.json), no colours beyond hints (a red line is an error, a blue line a link). Circles stand for icons; hover one in a browser to see the SF Symbol or custom symbol name from [tokens.json](../tokens.json). The look of the build comes from the tokens, not from these drawings. Sizes are in points: the popover is 420 x 600, the window opens at 900 x 640, the widgets are drawn at 170 x 170, 364 x 170 and 364 x 382 (U6). Content longer than the popover scrolls. Test data only: the boards, tasks and calendars are invented.

The drawings show the app before D51 to D60 (30 Dec 2026) and were not drawn again. Where they differ, SURFACES.md and the pictures in [media/screenshots](../../../../media/screenshots/) hold: 02 (weather card, Waiting on me, only tasks due today or overdue), 05 and 06 (a grid in the popover, quadrant colours, All boards), 07 (On my day, Start focus now), 08 (bell), 10 (no longer shown at a new start), 13 (new rows), 14 (close button), 16 (notes) and 18 (N4 and N5).

| File | Surface and state | Section of SURFACES.md |
|---|---|---|
| [01-menubar-states.svg](01-menubar-states.svg) | MB1: idle, timer running, paused, notice waits, both | MB1 |
| [02-home.svg](02-home.svg) | V1 Home, normal: photo, weather, Pomodoro, rows with overdue, on-day, in-progress and saving markers, hidden-count line | V1, P1, P11 |
| [03-home-empty.svg](03-home-empty.svg) | V1 Home: empty (neutral home line), empty because of the horizon, no photo, no boards shown | V1 |
| [04-notices-and-loading.svg](04-notices-and-loading.svg) | SF1 notice stack (failed write with Try again and Discard, outside change, missed slot, more line) and the loading state | SF1, P2, P5 |
| [05-matrix.svg](05-matrix.svg) | V2 Matrix in the popover: stacked quadrants, empty drop area, unsorted strip, markers, horizon chip, hidden-count line | V2, U4 |
| [06-matrix-board-states.svg](06-matrix-board-states.svg) | V2 E5: unreadable lines, unreadable board, downloading, not available offline with Try again, over capacity | V2 |
| [07-item-view.svg](07-item-view.svg) | V3 Item view: conflict choice, unsaved marker, refusal line, every field, handoff error | V3 |
| [08-day.svg](08-day.svg) | V4 My day: timer strip, all-day band, events, task blocks with arm states, a block under 30 minutes in the compact form, the E14 task menu with the arm items, quick item, overlap, now line | V4, P12, U5, V1 |
| [09-done.svg](09-done.svg) | V5 Done tasks with Restore (completed time alone for today), and the empty line | V5 |
| [10-first-run.svg](10-first-run.svg) | V6 First run in the SF2 window: welcome, KB found, not a KB folder, KB write command with the untrusted refusal, calendar, photo | V6, V2 |
| [11-storage-states.svg](11-storage-states.svg) | V7: no boards yet, folder gone, iCloud Drive off | V7 |
| [12-window-matrix.svg](12-window-matrix.svg) | SF2 detached window: matrix grid with the item view beside it | SF2, P10 |
| [13-settings.svg](13-settings.svg) | SF3 Settings, Day and focus tab, with a refused value | SF3 |
| [14-capture-box.svg](14-capture-box.svg) | SF4 Capture box: ready, default board not available, failed save with Try again | SF4 |
| [15-alerts.svg](15-alerts.svg) | SF5 Quit warning, SF6 Board or copy question | SF5, SF6 |
| [16-day-item-editor.svg](16-day-item-editor.svg) | SF7: add quick item with the limit refusal, change length | SF7 |
| [17-widgets.svg](17-widgets.svg) | W1 small, W2 medium, W3 large (title Home tasks), and the no-data state | section 3 |
| [18-notifications.svg](18-notifications.svg) | N1 missed slot, N2 Stint missing, N3 Stint request failed | section 4 |

Every drawing stands for both light and dark: the tokens give each appearance its values. States without their own drawing (for example the busy Send to Claude Code button, the quick switch on, the waiting-notice mark with a timer) are described in section 2 of [SURFACES.md](../SURFACES.md); the reference screenshots of step 6 cover every state in both appearances (NAT-20).

