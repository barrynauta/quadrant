# Component: quadrant

Quadrant, the task app of the Focus app v2 experiment: a macOS menu bar app, its main window and widgets, and the `focus` command line, over one shared Swift core. Steps 1 to 4 were written and approved in the parent folder with the spec-lifecycle skill; this component is their handover to the factory (life-cycle steps 5 and 6).

- Input: `specs/`, copied from the parent folder at the commit named in `sources.yaml`, with the sha256 of every file in `specs/SOURCES.json`. Never edit the copies: a change goes back to the step in the parent folder, gets approved there, and is copied again.
- SAT: Personal App (`pna`), channels macOS and CLI. No HTTP API, no business processes, no CDM, so steps 21 to 23 do not run.
- Progress: `RUN-JOURNAL.md`. The handover note for the operator: `../../../05-code/HANDOVER.md`.
