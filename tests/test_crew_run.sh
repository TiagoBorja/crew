#!/bin/sh
# Tests for bin/crew: --dry-run output per agent kind, exit-code mapping through
# stub engines on PATH, agent lookup, list, doctor, version, usage errors.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
crew=$repo/bin/crew

W=$(mktemp -d "${TMPDIR:-/tmp}/crew-t-run.XXXXXX")
trap 'rm -rf "$W"' EXIT
export HOME="$W/home"
mkdir -p "$HOME" "$W/proj" "$W/stubs"
unset CREW_HOME
S=$W/src
cp -R "$here/fixtures/good" "$S"
echo 0.0.0-test > "$S/VERSION"

n=0
failed=0
ok() { n=$((n + 1)); echo "ok $n - $1"; }
nok() { n=$((n + 1)); failed=1; echo "not ok $n - $1"; }
check() { d=$1; shift; if "$@"; then ok "$d"; else nok "$d"; fi; }
# shellcheck disable=SC2329 # called indirectly through check
has() { grep -q -- "$2" "$1"; }
# shellcheck disable=SC2329 # called indirectly through check
hasnt() { ! grep -q -- "$2" "$1"; }

CREW_SRC=$S sh "$repo/install.sh" --global > "$W/inst.out" 2>&1 || { cat "$W/inst.out"; echo "Bail out! install failed"; exit 1; }

# stub engines: record arguments and stdin, print $STUB_OUT
for e in codex claude copilot; do
    cat > "$W/stubs/$e" <<'EOF'
#!/bin/sh
printf '%s\n' "$@" > "$STUB_LOG.args"
cat > "$STUB_LOG.stdin"
cat "$STUB_OUT"
exit "${STUB_RC:-0}"
EOF
    chmod +x "$W/stubs/$e"
done
export STUB_LOG="$W/stub" STUB_OUT="$W/stub.out"
PATH=$W/stubs:$PATH

run() { # args... : runs crew, sets rc, output in $W/out and $W/err
    set +e
    sh "$crew" "$@" > "$W/out" 2> "$W/err" < /dev/null
    rc=$?
    set -e
}
say() { printf '%s\n' "$@" > "$STUB_OUT"; }

# ---- dry-run ----------------------------------------------------------------

run run beta-gate "review the change" --dry-run
check "dry-run gate (codex): exit 0" test "$rc" = 0
check "dry-run gate: tier profile and read-only sandbox" has "$W/out" '^command: codex exec --profile crew-standard --sandbox read-only -$'
check "dry-run gate: prompt has guardrails, agent file and handoff" sh -c "grep -q 'Never print secrets' '$W/out' && grep -q '^# beta-gate' '$W/out' && grep -q '^HANDOFF\$' '$W/out' && grep -q '^to: beta-gate\$' '$W/out' && grep -q '^objective: review the change\$' '$W/out'"
check "dry-run did not start the engine" test ! -e "$STUB_LOG.args"

run run alpha-worker "add a thing" --dry-run
check "dry-run worker (codex): fast profile, no sandbox flag" has "$W/out" '^command: codex exec --profile crew-fast -$'
check "dry-run worker: no read-only sandbox" hasnt "$W/out" 'sandbox'

run run beta-gate "review" --engine claude --dry-run
check "dry-run gate (claude): model and read-only tools" sh -c "grep -q '^model: sonnet\$' '$W/out' && grep -q -- '--allowedTools \"Read,Grep,Glob\"' '$W/out'"
check "dry-run gate (claude): no edit tools" hasnt "$W/out" 'Edit'
run run alpha-worker "work" --engine claude --dry-run
check "dry-run worker (claude): haiku and edit tools" sh -c "grep -q '^model: haiku\$' '$W/out' && grep -q -- '--allowedTools \"Read,Grep,Glob,Edit,Write,Bash\"' '$W/out'"

run run beta-gate "review" --engine copilot --dry-run
check "dry-run gate (copilot): silent, no shell, no writes, inherited model" sh -c "grep -q '^command: copilot -s --no-ask-user --allow-all-tools --deny-tool shell --deny-tool write -p <prompt>\$' '$W/out' && grep -q '^model: (inherited)\$' '$W/out'"
run run alpha-worker "work" --engine copilot --dry-run
check "dry-run worker (copilot): shell and writes allowed" has "$W/out" '^command: copilot -s --no-ask-user --allow-all-tools -p <prompt>$'
printf 'COPILOT_MODEL_FAST=copilot-small\n' > "$HOME/.crew/config"
run run alpha-worker "work" --engine copilot --dry-run
check "config: Copilot model per tier" has "$W/out" '^command: copilot -s --no-ask-user --allow-all-tools --model copilot-small -p <prompt>$'

printf 'CLAUDE_MODEL_FAST=my-small-model\nRUN_ENGINE=claude\n' > "$HOME/.crew/config"
run run alpha-worker "work" --dry-run
check "config: RUN_ENGINE and model are honoured" sh -c "grep -q '^engine: claude\$' '$W/out' && grep -q '^model: my-small-model\$' '$W/out'"
run run alpha-worker "work" --engine codex --dry-run
check "--engine overrides config" has "$W/out" '^engine: codex$'
rm "$HOME/.crew/config"

printf 'objective from stdin\n' > "$W/handoff.txt"
set +e
sh "$crew" run alpha-worker - --dry-run < "$W/handoff.txt" > "$W/out" 2> "$W/err"
rc=$?
set -e
check "task '-' takes the handoff from stdin" sh -c "test $rc = 0 && grep -q '^objective from stdin\$' '$W/out' && ! grep -q '^to: alpha-worker\$' '$W/out'"

# ---- tier override ----------------------------------------------------------

run run alpha-worker "work" --tier deep --dry-run
check "--tier raises a worker" sh -c "grep -q '^command: codex exec --profile crew-deep -\$' '$W/out' && grep -q '^default_tier: fast\$' '$W/out'"
run run alpha-worker "work" --tier standard --engine claude --dry-run
check "--tier picks the claude model" has "$W/out" '^model: sonnet$'
run run beta-gate "review" --tier deep --dry-run
check "--tier raises a gate" has "$W/out" 'crew-deep --sandbox read-only'
run run beta-gate "review" --tier fast --dry-run
check "--tier never lowers a gate: exit 2" test "$rc" = 2
run run alpha-worker "work" --tier huge --dry-run
check "invalid --tier: exit 2" test "$rc" = 2
printf 'HANDOFF\nto: alpha-worker\ntier: standard\nobjective: x\n' > "$W/handoff.txt"
set +e
sh "$crew" run alpha-worker - --dry-run < "$W/handoff.txt" > "$W/out" 2> "$W/err"
rc=$?
set -e
check "tier: line in the handoff is used" sh -c "test $rc = 0 && grep -q 'crew-standard' '$W/out' && grep -q '^tier: standard\$' '$W/out'"
set +e
sh "$crew" run alpha-worker - --tier deep --dry-run < "$W/handoff.txt" > "$W/out" 2> "$W/err"
set -e
check "--tier wins over the handoff tier" has "$W/out" 'crew-deep'

# ---- agent lookup -----------------------------------------------------------

mkdir -p "$W/proj/.crew/agents"
sed 's/^tier: fast$/tier: deep/' "$HOME/.crew/agents/alpha-worker.md" > "$W/proj/.crew/agents/alpha-worker.md"
run run alpha-worker "x" --cwd "$W/proj" --dry-run
check "project agent overrides the user-level one" has "$W/out" 'crew-deep'
run run alpha-worker "x" --dry-run
check "without --cwd the user-level agent is used" has "$W/out" 'crew-fast'
run run no-such-agent "x" --dry-run
check "unknown agent: exit 2" test "$rc" = 2
run run ../etc/passwd "x" --dry-run
check "path-like agent name: exit 2" test "$rc" = 2

# ---- exit-code mapping through stub engines ---------------------------------

say 'noise' 'STATUS: PASS' 'done'
run run alpha-worker "do it"
check "STATUS: PASS -> 0" test "$rc" = 0
check "engine output is streamed to stdout" has "$W/out" '^done$'
check "codex receives the prompt on stdin and the profile in args" sh -c "grep -q '^HANDOFF\$' '$STUB_LOG.stdin' && grep -qx 'crew-fast' '$STUB_LOG.args' && grep -qx -- '-' '$STUB_LOG.args'"
say 'STATUS: FAIL'
run run alpha-worker "do it"
check "STATUS: FAIL -> 1" test "$rc" = 1
say 'STATUS: BLOCKED' '- need approval'
run run alpha-worker "do it"
check "STATUS: BLOCKED -> 3" test "$rc" = 3
say 'no status here'
run run alpha-worker "do it"
check "no STATUS line -> 4" test "$rc" = 4
# shellcheck disable=SC2016 # backticks are literal text in the stub output
say 'Start your final message with `STATUS: PASS|FAIL|BLOCKED`.'
run run alpha-worker "do it"
check "the contract text itself is not a STATUS line -> 4" test "$rc" = 4
say 'STATUS: PASS' 'VERDICT: PASS' '- ok'
run run beta-gate "review"
check "gate: STATUS PASS + VERDICT PASS -> 0" test "$rc" = 0
say 'STATUS: PASS' 'VERDICT: FAIL' '- [major] bug'
run run beta-gate "review"
check "gate: VERDICT: FAIL -> 1" test "$rc" = 1
say 'STATUS: PASS'
run run beta-gate "review"
check "gate: STATUS PASS without VERDICT -> 4" test "$rc" = 4
check "read-only agent: sandbox flag reaches codex" grep -qx 'read-only' "$STUB_LOG.args"
say 'STATUS: PASS'
STUB_RC=7
export STUB_RC
run run alpha-worker "do it"
unset STUB_RC
check "engine failure status does not override a valid STATUS" test "$rc" = 0
check "engine failure status is reported" has "$W/err" 'exited with status 7'

say 'STATUS: PASS'
run run alpha-worker "do it" --engine claude
check "claude engine: STATUS PASS -> 0" test "$rc" = 0
check "claude receives model, tools, system prompt and handoff" sh -c "grep -qx -- '-p' '$STUB_LOG.args' && grep -qx 'haiku' '$STUB_LOG.args' && grep -qx 'Read,Grep,Glob,Edit,Write,Bash' '$STUB_LOG.args' && grep -q 'Never print secrets' '$STUB_LOG.args' && grep -q 'objective: do it' '$STUB_LOG.args'"

run run beta-gate "review it" --engine copilot
check "copilot engine: gate without VERDICT -> 4" test "$rc" = 4
check "copilot receives flags and the full prompt" sh -c "grep -qx -- '--deny-tool' '$STUB_LOG.args' && grep -qx -- '-p' '$STUB_LOG.args' && grep -q 'Never print secrets' '$STUB_LOG.args' && grep -q 'objective: review it' '$STUB_LOG.args'"

# engine missing: only meaningful when the real CLI is not on the fallback PATH
rm "$W/stubs/codex"
if (PATH=/usr/bin:/bin; command -v codex > /dev/null 2>&1); then
    echo "ok $((n + 1)) - engine missing -> 127 # SKIP a real codex is installed"
    n=$((n + 1))
else
    set +e
    PATH=$W/stubs:/usr/bin:/bin sh "$crew" run alpha-worker "x" --engine codex > "$W/out" 2> "$W/err" < /dev/null
    rc=$?
    set -e
    check "engine missing -> 127" test "$rc" = 127
fi

# ---- usage ------------------------------------------------------------------

run
check "no arguments: exit 2" test "$rc" = 2
run frobnicate
check "unknown command: exit 2" test "$rc" = 2
run run
check "run without agent: exit 2" test "$rc" = 2
run run alpha-worker
check "run without task: exit 2" test "$rc" = 2
run run alpha-worker "x" --engine nope --dry-run
check "bad engine: exit 2" test "$rc" = 2
run run alpha-worker "x" --cwd "$W/nowhere" --dry-run
check "bad --cwd: exit 2" test "$rc" = 2
run run alpha-worker "x" --bogus
check "unknown run option: exit 2" test "$rc" = 2
run help
check "help: exit 0" test "$rc" = 0 -a -s "$W/out"

# ---- agy engine -------------------------------------------------------------

cat > "$W/stubs/agy" <<'EOF'
#!/bin/sh
printf '%s\n' "$@" > "$STUB_LOG.args"
cat > "$STUB_LOG.stdin"
cat "$STUB_OUT"
EOF
chmod +x "$W/stubs/agy"
ag=$HOME/.crew/agents
sed -e 's/^name: beta-gate$/name: no-shell/' -e 's/^capabilities:.*/capabilities: [read, search]/' "$ag/beta-gate.md" > "$ag/no-shell.md"
sed 's/^capabilities:.*/capabilities: [read, search, edit, shell]/' "$ag/alpha-worker.md" > "$ag/full-worker.md"
sed -e 's/^name:.*/name: ro-worker/' -e 's/^reads_only:.*/reads_only: true/' "$ag/full-worker.md" > "$ag/ro-worker.md"
rm -f "$STUB_LOG.args"

run run ro-worker "x" --engine agy --dry-run
check "agy dry-run: reads_only denies writes even with the edit capability" grep -qxF 'command: agy --mode auto --settings {"permissions":{"deny":["write_file(*)"]}} -p <prompt>' "$W/out"
run run no-shell "review" --engine agy --dry-run
check "agy dry-run: read-only gate without shell gets both deny rules" grep -qxF 'command: agy --mode auto --settings {"permissions":{"deny":["write_file(*)","command(*)"]}} -p <prompt>' "$W/out"
check "agy dry-run: default model" grep -qxF 'model: (agy default)' "$W/out"
check "agy dry-run did not start the engine" test ! -e "$STUB_LOG.args"
run run full-worker "work" --engine agy --dry-run
check "agy dry-run: edit and shell, no --settings" grep -qxF 'command: agy --mode auto -p <prompt>' "$W/out"

printf '%s\n' AGY_RUN_MODEL_FAST=slug-f AGY_RUN_MODEL_STANDARD=slug-s AGY_RUN_MODEL_DEEP=slug-d \
    AGY_MODEL_FAST=flash AGY_MODEL_STANDARD=pro AGY_MODEL_DEEP=pro > "$HOME/.crew/config"
for p in fast:slug-f standard:slug-s deep:slug-d; do
    run run full-worker "work" --engine agy --tier "${p%:*}" --dry-run
    check "agy: run model for tier ${p%:*}" grep -qxF "command: agy --mode auto --model ${p#*:} -p <prompt>" "$W/out"
done
run run full-worker "work" --engine agy --model cli-slug --dry-run
check "agy: --model wins over the config" has "$W/out" '^model: cli-slug$'
printf 'AGY_MODEL_FAST=flash\nRUN_ENGINE=agy\n' > "$HOME/.crew/config"
run run full-worker "work" --dry-run
check "agy: RUN_ENGINE=agy" has "$W/out" '^engine: agy$'
check "agy: AGY_MODEL_* never reaches --model" grep -qxF 'command: agy --mode auto -p <prompt>' "$W/out"
printf 'RUN_ENGINE_FAST=agy\n' > "$HOME/.crew/config"
run run full-worker "work" --dry-run
check "agy: per-tier RUN_ENGINE_FAST" has "$W/out" '^engine: agy$'
printf 'AGY_RUN_MODEL_FAST=slug-f\nAGY_MODEL_FAST=flash\nRUN_ENGINE=agy\n' > "$HOME/.crew/config"
run explain full-worker
check "agy explain: effective run model" grep -qxF 'effective: agy / slug-f' "$W/out"
check "agy explain: separate agent file tier" grep -qxF '  agy:     slug-f (crew run; agent file tier: flash)' "$W/out"
rm "$HOME/.crew/config"

printf 'HANDOFF\nto: full-worker\nobjective: x\nengine: agy\n' > "$W/handoff.txt"
set +e
sh "$crew" run full-worker - --dry-run < "$W/handoff.txt" > "$W/out" 2> "$W/err"
set -e
check "agy: engine: line in a HANDOFF" has "$W/out" '^engine: agy$'

say 'STATUS: PASS'
set +e
echo leak | sh "$crew" run no-shell "do it" --engine agy > "$W/out" 2> "$W/err"
rc=$?
set -e
check "agy: gate without VERDICT -> 4" test "$rc" = 4
check "agy receives deny settings" grep -qxF '{"permissions":{"deny":["write_file(*)","command(*)"]}}' "$STUB_LOG.args"
check "agy receives the whole prompt after -p" sh -c "sed -n '/^-p\$/,\$p' '$STUB_LOG.args' | grep -q 'Never print secrets' && sed -n '/^-p\$/,\$p' '$STUB_LOG.args' | grep -q '^objective: do it\$'"
check "agy gets empty stdin" test ! -s "$STUB_LOG.stdin"
for p in PASS:0 FAIL:1 BLOCKED:3 none:4; do
    say "STATUS: ${p%:*}"
    run run full-worker "do it" --engine agy
    check "agy: STATUS ${p%:*} -> ${p#*:}" test "$rc" = "${p#*:}"
done
run doctor
check "agy: doctor reports agy" grep -qxF 'ok   agy on PATH' "$W/out"
run run full-worker "x" --engine nope --dry-run
check "invalid engine message names agy" has "$W/err" 'codex, claude, copilot or agy'

# a PATH with only the tools crew needs, so a real agy cannot be found
mkdir -p "$W/bin"
for t in sh awk cat mktemp rm dirname readlink tee; do ln -s "$(command -v "$t")" "$W/bin/$t"; done
set +e
PATH=$W/bin sh "$crew" run full-worker "x" --engine agy > "$W/out" 2> "$W/err" < /dev/null
rc=$?
set -e
check "agy missing -> 127" sh -c "test $rc = 127 && grep -q 'engine not found on PATH: agy' '$W/err'"
rm "$ag/no-shell.md" "$ag/full-worker.md" "$ag/ro-worker.md"

# ---- list, version, doctor --------------------------------------------------

run list
check "list shows agents with tier, gate and description" sh -c "grep -q '^alpha-worker .*fast .*false .*Use when' '$W/out' && grep -q '^beta-gate .*standard .*true .*Use for' '$W/out'"
run version
check "version prints the source version" sh -c "grep -q '^crew [0-9]' '$W/out'"

run doctor
check "doctor on a fresh install: exit 0" test "$rc" = 0
check "doctor reports matching manifest entries" has "$W/out" 'manifest entries match'
echo "edit" >> "$HOME/.claude/agents/alpha-worker.md"
run doctor
check "doctor detects drift: exit 1" test "$rc" = 1
check "doctor names the drifted file" has "$W/out" "drift.*alpha-worker.md"
rm "$HOME/.claude/agents/beta-gate.md"
run doctor
check "doctor detects missing files" has "$W/out" "missing: .*beta-gate.md"

# ---- explain, learn, update, cross-harness routing --------------------------

# reinstall cleanly in a fresh HOME to test explain, learn, update and per-tier engine routing
HOME=$W/home2
CREW_HOME=$HOME/.crew
export HOME CREW_HOME
mkdir -p "$HOME"
CREW_SRC=$W/src sh "$repo/install.sh" --global --target all >/dev/null 2>&1

run explain beta-gate
check "explain: exit 0" test "$rc" = 0
check "explain: shows tier, effective route, gate and models" sh -c "grep -q '^tier: standard$' '$W/out' && grep -q '^effective: codex /' '$W/out' && grep -q '^gate: true (can be raised, never lowered)$' '$W/out' && grep -q 'claude:  sonnet' '$W/out'"
run explain alpha-worker --cwd "$W/proj"
check "explain: detects project override" has "$W/out" 'project override'
run explain no-such-agent
check "explain: unknown agent exits 2" test "$rc" = 2

# per-tier cross-harness routing via RUN_ENGINE_FAST|STANDARD|DEEP + --model + HANDOFF engine:/model:
cat >> "$CREW_HOME/config" <<'EOF'
RUN_ENGINE_FAST=claude
RUN_ENGINE_STANDARD=copilot
RUN_ENGINE_DEEP=codex
EOF
run run alpha-worker "quick rename" --dry-run
check "per-tier engine: fast routes to claude" has "$W/out" '^engine: claude$'
run run beta-gate "review diff" --dry-run
check "per-tier engine: standard routes to copilot" has "$W/out" '^engine: copilot$'
run run beta-gate "deep review" --tier deep --dry-run
check "per-tier engine: --tier deep switches engine to codex" has "$W/out" '^engine: codex$'
run explain beta-gate
check "explain reflects per-tier effective engine" has "$W/out" '^effective: copilot /'
run run alpha-worker "override model" --model custom-fast --dry-run
check "--model overrides configured tier model" has "$W/out" '^model: custom-fast$'
printf 'HANDOFF\nto: alpha-worker\nobjective: x\ninputs:\n  - none\nconstraints:\n  - none\nexpected_output:\n  - none\nengine: copilot\nmodel: handoff-m\n' > "$W/ho_eng"
sh "$crew" run alpha-worker - --dry-run < "$W/ho_eng" > "$W/out" 2> "$W/err"
check "HANDOFF engine: and model: lines are honoured" sh -c "grep -q '^engine: copilot$' '$W/out' && grep -q '^model: handoff-m$' '$W/out'"
sh "$crew" run alpha-worker - --model cli-m --dry-run < "$W/ho_eng" > "$W/out" 2> "$W/err"
check "--model CLI flag wins over HANDOFF model:" has "$W/out" '^model: cli-m$'

LP=$W/learnproj
mkdir -p "$LP/.crew"
run learn add "Always run targeted tests during red-green loops" --tag testing --scope project --cwd "$LP"
check "learn add (project): exit 0" test "$rc" = 0
check "learn add (project): writes formatted entry" sh -c "grep -q '\[testing\] Always run targeted tests' '$LP/.crew/learnings.md'"
run learn add "Always run targeted tests during red-green loops" --tag testing --scope project --cwd "$LP"
check "learn add: duplicate is skipped idempotently" sh -c "test '$rc' = 0 && grep -q 'already recorded' '$W/out'"
run learn add "Keep replies concise and scannable" --tag workflow --scope personal --cwd "$LP"
check "learn add (personal): exit 0" test "$rc" = 0
run learn list --tag testing --cwd "$LP"
check "learn list --tag filters entries" sh -c "test '$rc' = 0 && grep -q '\[project\].*targeted tests' '$W/out' && ! grep -q 'concise' '$W/out'"
run learn search "scannable" --cwd "$LP"
check "learn search finds matching entry" sh -c "test '$rc' = 0 && grep -q '\[personal\].*scannable' '$W/out'"
run learn stats --cwd "$LP"
check "learn stats reports counts" sh -c "test '$rc' = 0 && grep -q 'project:  1 / 200' '$W/out' && grep -q 'personal: 1 / 200' '$W/out'"
g1=ghp_; g2=0123456789abcdefghijABCDEFGHIJ0123456789
run learn add "token ${g1}${g2}" --tag security --scope personal --cwd "$LP"
check "learn add refuses secret pattern" test "$rc" = 1

# update --check and update --project
UP=$W/uproj
mkdir -p "$UP"
echo "0.1.0" > "$W/src/VERSION"
CREW_SRC=$W/src sh "$repo/install.sh" --global --target claude >/dev/null 2>&1
CREW_SRC=$W/src sh "$repo/install.sh" --project "$UP" --target claude >/dev/null 2>&1
run update --check --project "$UP"
check "update --check flags outdated project vs repo VERSION" sh -c "test '$rc' = 1 && grep -q '^outdated project' '$W/out'"
(cd "$UP" && "$repo/bin/crew" doctor > "$W/out" 2> "$W/err") || true
check "doctor warns on outdated project install" has "$W/out" 'warn project install'
head -n 1 "$repo/VERSION" | tr -d ' \r' > "$W/src/VERSION"
CREW_SRC=$W/src run update --project "$UP" --target claude
check "update --project updates project files: exit 0" test "$rc" = 0
run update --check --project "$UP"
check "update --check passes after project update" sh -c "test '$rc' = 0 && grep -q '^ok       project' '$W/out'"

rm -rf "$HOME/.crew"
run doctor
check "doctor without an install: exit 1" test "$rc" = 1

echo "1..$n"
exit "$failed"
