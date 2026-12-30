# Quadrant test suite, run 1

Black-box tests (Python, behave) for the shared core of Quadrant, driven through the `focus` CLI and the data files. Run 1 covers the CLI, the KB backend and the Stint adapter. There is no app, folder backend or widget.

## Run

```
./run.sh api     # default scenarios, report in reports/api.json
./run.sh load    # large data test, report in reports/load.json
./run.sh ui      # empty report: the app is not in scope of run 1
```

`run.sh` makes its own `.venv` on first use. It exits 0 when the run worked, whether scenarios pass or fail.

## Settings

| Variable | Meaning |
|---|---|
| `APP_CLI` | The `focus` executable. Default: `work/build/focus`. |

The build must have the test seams of decision E1 (a debug or test build). The suite sets `QUADRANT_STATE_DIR`, `QUADRANT_NOW`, `QUADRANT_CLOCK=fixed`, `TZ`, `QUADRANT_STINT_STATUS`, `QUADRANT_CALENDAR_FIXTURE` and `HOME` for every call.

## Layout

| Path | Content |
|---|---|
| `features/specified/` | The specified scenarios. Only tag lines were added. |
| `features/own/` | Own corner and abuse scenarios. |
| `features/steps/` | Step definitions. |
| `support/` | Per-scenario world, KB file reader, KB write stand-in, Stint stand-in, CLI texts. |
| `load/` | The full fixture and the timing code. |
| `COVERAGE.md` | What is covered, what is not, and why. Findings on the inputs. |

## Tags

`@ui` (step 60), `@wip` (cannot run yet, reason in `COVERAGE.md`), `@manual` and `@load` are left out of `./run.sh api`.

## Isolation

Each scenario makes its own temporary folder (KB boards, state, home, stand-ins) and removes it afterwards. No scenario waits for the clock. A few wait for real lock or command time limits.

## Check without a build

```
.venv/bin/behave --dry-run
```

behave 1.3 prints "failed" for a feature that holds a Scenario Outline in a dry run, even when nothing is wrong. Look at the scenario and step lines: no errors and no undefined steps.

## Limits

Times in the load test include the start of the Python KB stand-in for each write. The report gives that start time as `standinStartSeconds`.
