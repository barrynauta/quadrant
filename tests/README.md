# Quadrant test suite, runs 1 and 2, with the macOS screens

This is the suite of run 2b (22 Dec 2026). The app was changed by hand after that (D51 to D60) and this suite was not updated, so some scenarios describe the older app. The unit tests in [app/Tests/](../app/Tests/) are up to date.

From this folder, after `./stack.sh up` in [app/](../app/docs/README.md): `APP_CLI=../app/build/focus APP_BUNDLE=../app/build/Quadrant.app ./run.sh api`.

Black-box tests (Python, behave) for the shared core of Quadrant, driven through the `focus` CLI and the data files. It covers the CLI, the KB backend, the Stint adapter and, with the app running, its scheduler and board watcher (`@app`). The `@ui` scenarios drive the screens of the macOS app. No folder backend, no widget.

## Run

```
./run.sh api     # default scenarios, report in reports/api.json
./run.sh load    # large data test, report in reports/load.json
./run.sh ui      # screen scenarios, report in reports/ui.json, about 30 minutes
```

`./run.sh ui` needs two things:

- A person grants the accessibility permission once to the terminal (System Settings, Privacy and Security, Accessibility). Without it the run stops with one line.
- `APP_BUNDLE` and `APP_CLI` point at a test build.

The pipeline runs it in a throwaway VM. On a real Mac the app comes to the front, keys are typed and the pointer drags for a moment. Do not use the Mac during the run.

`run.sh` makes its own `.venv` on first use. It exits 0 when the run worked, whether scenarios pass or fail.

## Settings

| Variable | Meaning |
|---|---|
| `APP_CLI` | The `focus` executable. Default: `work/build/focus`. |
| `APP_BUNDLE` | `Quadrant.app`, for the `@app` scenarios. Default: `work/build/Quadrant.app`. |

The build must have the test seams of decision E1 (a debug or test build). The suite sets `QUADRANT_STATE_DIR`, `QUADRANT_NOW`, `QUADRANT_CLOCK=fixed`, `TZ`, `QUADRANT_STINT_STATUS`, `QUADRANT_CALENDAR_FIXTURE` and `HOME` for every call.

## Layout

| Path | Content |
|---|---|
| `features/specified/` | The specified scenarios. Only tag lines were added. |
| `features/own/` | Own corner and abuse scenarios. |
| `features/steps/` | Step definitions. |
| `support/macax.py`, `support/ui.py`, `support/uisteps.py` | Accessibility driver, app screens, shared UI steps. |
| `support/manual.py` | The `@manual` screen criteria and why. |
| `support/seams.py` | Fixtures and records of the test seams E6 to E13. |
| `support/` | Per-scenario world, app process, KB file reader, KB write stand-in, Stint stand-in, CLI texts. |
| `load/` | The full fixture and the timing code. |
| `COVERAGE.md` | What is covered, what is not, and why. Findings on the inputs. |

## Tags

`@app` starts `Quadrant.app` with a running clock and runs in `./run.sh api`. It needs a logged-in macOS session.

`@ui` drives the screens through the accessibility interface and runs in `./run.sh ui`. Each scenario starts its own app process and state folder, and quits it afterwards. Controls are found by the texts and labels of the screen spec (`support/ui_texts.json`), never by identifiers or fixed positions.

`@ui`, `@wip` (cannot run yet, reason in `COVERAGE.md`), `@manual` and `@load` are left out of `./run.sh api`.

## Isolation

Each scenario makes its own temporary folder (KB boards, state, home, stand-ins) and removes it afterwards. The CLI scenarios never wait for the clock. `@app` scenarios wait a few seconds, never more than 5 s at once. A few wait for real lock or command time limits.

## Check without a build

```
.venv/bin/behave --dry-run
```

behave 1.3 prints "failed" for a feature that holds a Scenario Outline in a dry run, even when nothing is wrong. Look at the scenario and step lines: no errors and no undefined steps.

## Limits

Times in the load test include the start of the Python KB stand-in for each write. The report gives that start time as `standinStartSeconds`.
