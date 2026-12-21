## Verification

Verify before you claim that work is done.

- Before reporting `STATUS: PASS`, run the relevant build, test and lint commands. Take them from `.crew/context.md` when it exists.
- Quote the actual outcome: the command and its result.
- Label test states honestly: `EXECUTED-PASS`, `EXECUTED-FAIL`, `WRITTEN` (not yet run), `NOT-RUN` or `NOT-EXECUTABLE`. A test that was only written or failed is never proof of passing.
- Confirm build provenance: the build, binary or environment you tested must actually contain your change (local build output, commit SHA or unique behaviour). A green run on a stale build is not evidence.
- If verification is impossible, report `STATUS: BLOCKED` or state the gap explicitly. Do not hide it.
