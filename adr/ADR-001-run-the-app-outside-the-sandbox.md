# ADR-001: Run the Quadrant app outside the App Sandbox

## 1. Context and scope

### 1.1 Metadata

| Field | Value |
|---|---|
| Id | ADR-001 |
| Title | Run the Quadrant app outside the App Sandbox, with the hardened runtime |
| Author(s) | step 2 writer (AI), for the architect |
| Date | 2026-12-21 |
| Status | Accepted (Barry, 21 Dec 2026, answer A1) |
| Baseline entries affected | rule NAT-10 (deviate, for the app target only); STD-10 and STD-11 unchanged |
| Scope | one process: Quadrant (Focus app v2) |
| Related process steps and requirements | FLOW.02, FLOW.05, FLOW.07; FOC-R27, FOC-R34, FOC-R35, FOC-R79, FOC-R97 |
| Related non-functional requirements | FOC-R67, FOC-R73, FOC-R79, FOC-R81 |

### 1.2 Problem statement and context

NAT-10 asks the app to run sandboxed. The approved requirements need the app to: run the `focus` CLI for every KB write, so the KB's write gate applies (FOC-R34, D35); run the `stint` CLI and read Stint's status file in Stint's own folder (FOC-R97, D42); start Warp and paste the task text into Claude Code without pressing Enter (FOC-R27, D9). A sandboxed process cannot post a key event to another app, and a child process it starts inherits its sandbox, so the KB tools could not write the KB folder. FOC-R79 and Q23 route this to step 2: a mechanism that fits the sandbox, or a proposed ADR with an exception to NAT-10.

### 1.3 Scope and non-scope

Covers the app target. Not the widget extension (WidgetKit requires a sandbox; it stays sandboxed) and not the CLI (a command line tool, never sandboxed). Does not change which programs the app may start (FOC-R79). What the app touches is listed in 6.3.

## 2. Capability context

| Capability | Description | Related process steps | Importance | Domains affected |
|---|---|---|---|---|
| KB write through the gate | the app hands each KB write to the CLI, which runs the KB's own write tools | FLOW.02, FLOW.03, FLOW.06 | critical | application, security |
| Timer requests | the app asks Stint to start, stop and retime, and reads its status | FLOW.05 | high | application |
| Handoff paste | the app pastes cleaned task text into a new Warp tab | FLOW.07 | high | application, security |
| Folder access by choice | the app touches only the folder Barry picked, its state folder, Warp's launch configuration file and Stint's status folder (6.3) | FLOW.01 | high | security |

## 3. Decision drivers

| Driver | What is assessed | Evidence |
|---|---|---|
| Functional coverage | all four capabilities | option A covers all; option B covers all with a second process; option C cannot paste |
| Architectural fit | NAT-04 (one core), NAT-10 | A deviates from NAT-10 for one target; B keeps it with a helper and an XPC contract |
| Security | what a compromised app could reach | A: the user's files, as any unsandboxed Mac app; mitigated by the hardened runtime, a fixed list of programs started by absolute path with argument arrays, no shell, input validation (NAT-18) and a fixed list of places it touches (6.3), kept by code and a test. B: the helper has the same reach, so the gain is small |
| Maintainability | parts, contracts, tests | A: none added. B: a launch agent, its registration, an XPC protocol, its own tests and signing |
| Risk | unknown platform behaviour | B depends on a sandboxed app registering an unsandboxed agent with local signing, not yet checked; A has no such unknown |
| Cost | one person, personal app | A is the cheapest |

### 3.1 Governance check

The architect (Barry) approves; the deviation affects one personal app on one Mac (STD-10: local signing, no App Store, where the sandbox is required).

## 4. Considered options

- A. The app outside the App Sandbox, hardened runtime, local signing; the widget sandboxed.
- B. Keep the app sandboxed; add an unsandboxed helper (a launch agent registered with `SMAppService`) reached over XPC, which runs `focus`, `stint` and the paste.
- C. Keep the app sandboxed with temporary exception entitlements only (read Stint's folder, `stint://` links, a URL to Warp). Cannot run the KB tools outside the sandbox and cannot paste: fails FOC-R27 and FOC-R34.

## 6. Outcome

### 6.1 Decision

Accepted: option A.

### 6.2 Justification

It meets every capability with no extra process. Option B adds a process and a contract for little security gain, since the helper would hold the same reach. Option C does not meet the requirements.

### 6.3 Consequences

- The app keeps the rule's intent by design: it reads the folder Barry picked and writes it only in the folder backend; it reads and writes its own state folder (with `handoff/`); it writes Warp's launch configuration file; it reads Stint's status folder. It starts only `focus`, `stint` and Warp (FOC-R79). The limit is kept by code and by a test that checks every file write of the app.
- macOS asks for the Accessibility permission at the first handoff; with stable local signing (AD-45) it survives rebuilds.
- Known limit (W2): a program running as Barry can redirect the Stint and KB write commands, by editing `settings.json` or the target file, and the app then runs it with its Calendar, Photos and Accessibility permissions. The path checks (absolute, a regular file owned by Barry, not writable by others, set from the app only, `focus` refuses to change them) catch mistakes, not such a program. On a one-user Mac it can already edit shell start files, launch agents and the files themselves. No Keychain or hash binding: it would cost a re-approval at each edit of Barry's own KB script and still not stop a same-user program. The decision stands.

### 6.4 Change to the baseline

| Entry | Before | After |
|---|---|---|
| NAT-10 (rule) | the app runs sandboxed | the app target runs outside the sandbox with the hardened runtime; the widget stays sandboxed; the app touches only the places of 6.3, the picked folder kept as a setting |

Carried as decision D45 in DECISIONS.md; applies from step 2 on (AD-02).

## 7. Related initiatives

Stint (D42): its CLI and status file are read by the app. The KB's own write tools (D35): started by the CLI.

## 8. Approval

| Role | Decision | Date |
|---|---|---|
| owner of the baseline entry | Barry: "all five as proposed" (answer to A1 to A5, 02-architecture/QUESTIONS.md) | 2026-12-21 |
| architect | Barry: "all five as proposed"; he kept A1 after the challenge of the blind second opinion (inputs/second-opinion-step2-kimi.md) | 2026-12-21 |
| architect | Barry: "yes on all three" (answer to W1 to W3; W2 records the known limit of 6.3) | 2026-12-21 |
