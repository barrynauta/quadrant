# Validation 2-r4: lens ARC (closing check, narrow scope)

Reviewer: one fresh agent, this lens only. Scope: the two fixes made after 02-r3/ARC.md: (1) the I7 step 1 ready-marker command, (2) the W1 retry rule in 5.1.

Files read: 02-architecture/ARCHITECTURE.md (0 spike row, 5.1, 5.7, I2, I5, AD-05, AD-06, AD-07, AD-30, section 13), validation/02-r3/ARC.md, templates/FINDINGS.md, agents/reviewer-architecture.md.

| Id | Severity | Step and id | Quote | Problem | Proposed fix |
|---|---|---|---|---|---|
| ARC-1 | minor (below the reporting threshold, listed for the builder) | 2, 5.1 contract table, row "Ids" | "Contract cases cover these three." / "a retry after a lost answer ends with one write and no conflict, for update, move and state (W1)" | The sentence claims cases for the move lookup, the additive edit retry (last entry match) and complete or restore with a base. The table row names update, move and state only. A builder working from the table skips two of the three. | Add to the "Ids" or "Complete and restore" row: retry of `--add-note`/`--add-link`/`--add-subtask` (applied once; same text twice in a row kept once), and retry of `complete` and `restore` with a base. |
| ARC-2 | minor (below the threshold) | 2, I2, I5, AD-07 | "unless the stored task already equals the change, which is success (W1)" | These three still say "equals the change", while 5.1 says the test is "apply, then compare", not field equality. 5.1 governs, but a builder reading AD-07 alone may build field equality, the r3 ARC-2 problem. | Use the same words in I2, I5 and AD-07: "applying the change would change nothing (5.1)". |

Areas checked with no finding:
- Fix 1 (I7 step 1): the order is right. The `sh -c '...'` script is one single-quoted word, `$$` is the pid that becomes `claude` through `exec`, the marker path is `$1` and one word after the quoting, and `'\''` also works in zsh, bash and fish. Backslashes are doubled only by the later YAML escape, which the stated order handles. The contract case (path with a space and a quote, parsed back into words) tests exactly the failure of r3.
- Fix 1 against AD-30, the diagram (marker written only when `claude` still runs after 1 s), 5.7 steps 3 and 6, and the section 13 spike: consistent. Small gap only: the spike row names a path with a space, the contract case a space and a quote (not worth a finding).
- Fix 2 against the hash compare: the retry after a lost answer always meets a hash mismatch (the first write changed the task) for update, move, additive edits and complete, so the rule is reached. Without `--expect` the CLI uses the current hash, so no mismatch and no rule; that is the stated human-use form and the app and agents send `--expect`.
- Fix 2, `move`: lookup by id on any board removes the r3 `notFound` hole. A later move by Barry to a third board gives a conflict, not a false success. Interrupted move (target written, source not removed, group stopped at the limit): both copies exist, the retry is success, and AD-06 (copy changed last, which is the target because the target is written first, FOC-R75) removes the source on the next read. Works, though 5.1 does not say it.
- Fix 2, additive edits: the match runs only on a mismatch, so on a matching hash the same note twice is added twice; the stated price is therefore narrower than written, and no defect. A later entry after the note gives a conflict, not a duplicate.
- Fix 2, `complete` and `restore` with a base: consistent with the repeatable forms without a base (FOC-R83, first `completedAt` kept) and with the done file lookup.
- AD-05 and `add`: unchanged and consistent (id from the caller, stored id returns the stored task).
- I1/I2 exit codes (3 conflict, 2 not found): a move to a target where the task already is no longer exits 2; consistent with 5.1.
- I5 limits and process group stop: consistent with the retry rule.

RESULT: 0 major
