---
name: mutation-testing
description: Run a mutation campaign that finds behaviour the tests do not protect, triage survivors and strengthen tests. Use when coverage looks good but test value is doubtful, or before trusting tests on risky code.
tags: [testing]
---

# Mutation testing

A mutant is a small deliberate fault. If the tests stay green, it survived: they may not protect that behaviour. Add, strengthen and layer decisions follow skill:testing-strategy. Its mutation tiers say when to run this skill at all.

## Campaign
1. **Scope.** Changed lines and high-risk code first (money, auth, validation, state). Not the whole repository. Skip generated code, logging, plain data holders and bootstrap.
2. **Isolate and baseline.** Set up the worktree (below) and run the relevant tests in it. They must be green. Use fake data and no production credentials: mutants disable guards.
3. **Mutate** with the project's tool (PIT, Stryker or another) only if the project already has it. Otherwise mutate by hand. Never install a tool without user approval.
4. **Triage** every survivor and uncovered mutant.
5. **Fix** tests, then run the same scope again. After test edits, run all mutants again, not only the survivors. Not once per TDD step. Run a long campaign in the background.

## Isolated workspace
The whole iteration happens in a disposable worktree: mutate, strengthen tests, prove the kill and the final run. Do not edit the original tree until the end. `mutant.sh` is in the directory of this skill.

```sh
sh mutant.sh setup                        # in the repository; prints STATE
sh mutant.sh run STATE 300 m.patch -- CMD # prints SURVIVED, KILLED or TIMEOUT
sh mutant.sh accept STATE path/to/test    # keep a new, changed or deleted test file
sh mutant.sh check STATE                  # original unchanged?
sh mutant.sh export STATE > STATE/tests.patch
sh mutant.sh cleanup STATE
```

- The worktree is `STATE/wt`. It holds HEAD plus your uncommitted and untracked (not ignored) files. Paths for `accept` are relative to it.
- Ignored files are not there. If the tests need a dependency folder, copy it in. Link it only if a copy is too costly: a link is writable and shared.
- Run CMD once in `STATE/wt` without a mutant. It must be green, or every mutant looks killed.
- A mutant is a patch that changes one existing file. A project tool (PIT, Stryker) also runs inside `STATE/wt`.
- To make a patch: edit the file in `STATE/wt`, save the diff outside the worktree, then restore that file (`accept` your test changes first, so the diff holds only the mutant):

```sh
git -C STATE/wt diff --no-color --no-ext-diff --src-prefix=a/ --dst-prefix=b/ > STATE/m.patch
git -C STATE/wt checkout-index -f -- path/to/file
```

- One mutant at a time: flip a condition, move a boundary, drop a call or guard, change a returned value, skip an error.
- Set a timeout. Never run a mutant that removes a guard on a delete, a filesystem path or an external network call unless that target is faked or sandboxed.
- Add `MUTANT_NO_NET=1` when the tests need no network.
- `cleanup` deletes STATE, with the accepted tests and any patch kept there. Before it (for example between measurements), `export` the accepted tests and keep that patch and your mutant patches outside STATE.
- `DIRTY` means the worktree is not the baseline (for example a test wrote a file). Stop. Do not trust the last result. Run `cleanup`, then `setup` again.

## Finish
A test removed only to measure is never exported: `cleanup`, then a fresh `setup` before any `export`.

1. `check`. If the original changed, tell the user before you apply anything.
2. `export`. List every path in the patch (`git apply --numstat`) for review: all must be tests, and a removal needs user approval. Then at the root of the original repository (from a subfolder `git apply` skips other paths silently): `git apply --check` and `git apply`.
3. Run the tests in the original tree and write the results (skill:testing-strategy).
4. `cleanup`. Run it also after a failure or a stop, but keep a copy of a patch that is not applied yet.

## Guarantees and limits
Guaranteed: the script does not write to your files; a `run` that ends or gets INT, TERM or HUP restores the mutated file, and a completed `run` verifies the worktree against the baseline; `check` compares HEAD, branch, status, staged and unstaged diffs and untracked file contents with the values at `setup`; `cleanup` removes only the worktree and state directory that `setup` created. It uses no `reset`, `clean` or `prune`.

Not guaranteed:
- A worktree is not a sandbox. CMD can change the original through an absolute path, and can reach databases, services and files outside the worktree. The network is open unless `MUTANT_NO_NET=1`. That option does not block Unix sockets (for example the Docker daemon).
- `setup` refuses links that resolve into the original or into a parent folder of it, and files flagged assume-unchanged or skip-worktree. It does not check links that you or CMD add later.
- `check` does not cover ignored files, stashes, other refs or git config. The worktree shares these with the original.
- Ignored files are not copied. Linked dependency folders are shared and writable. Submodules, LFS content and nested repositories are not set up. Uncommitted changes inside a submodule are not copied, and `check` does not compare them.
- SIGKILL stops the script without a restore. The next `run` reports `DIRTY`.
- A background process that CMD starts can outlive CMD, even in the same process group. A process that leaves the group survives the timeout.
- `setup` writes objects and worktree metadata into `.git`. The content of untracked files stays there as unreachable objects after `cleanup`: put secrets in `.gitignore` before `setup`.
- Hooks and `core.fsmonitor` are off for the script's git commands only, not for CMD or for git commands that you run. Configured git filters still run.
- A clean `run` does not detect new ignored files, such as build caches. A stale cache can change a result.
- `KILLED` means only that CMD failed. It can be a compile or environment error: read the output.

## Triage
| Class | Meaning | Action |
|---|---|---|
| Missing behaviour | No test runs this case | Add a test |
| Weak assertion | A test runs the code but does not check the result | Strengthen it |
| Missing boundary | Inputs avoid the edge value | Add the boundary case to the existing test |
| Equivalent | No input gives a different observable result | Record a one-line proof; user approves the exclusion |
| Unreachable | The code cannot run | Report as dead code; do not test it |
| Not a business contract | The difference does not matter to any caller | Record why; user approves the exclusion |
| Defensive, input cannot occur | A guard for input that no caller can send | Record why; user approves the exclusion |
| Needs a layer not run | Only a test layer outside this run can kill it | Status unknown, not equivalent; report the layer |

Do not trust your own "equivalent" call: try to write the killing input first.

## Kill loop
Strengthen before you add. Then prove the kill: the test fails with the mutant applied and passes with the code restored. One fault can fail many tests: count causes, not failures.

## Report
Counts of killed, survived, uncovered and timed out (timeouts apart); each survivor with location, class and action; commands run. Set no score target before a baseline exists. Compare scores only for the same mutators and scope. Store the result as skill:testing-strategy says.
