#!/bin/sh
# mutant.sh - run hand-made mutants in a disposable git worktree.
#
#   sh mutant.sh setup                   (inside the repo) prints the state dir
#   sh mutant.sh run STATE SECONDS PATCH -- CMD...
#   sh mutant.sh accept STATE PATH...    add test changes to the baseline
#   sh mutant.sh export STATE            diff of the accepted changes
#   sh mutant.sh check STATE             is the original repository unchanged?
#   sh mutant.sh cleanup STATE
#
# Exit: 0 ok, 1 original changed or failure, 2 usage or refused, 3 DIRTY,
# 4 ERROR (the result cannot be attributed to the mutant).
#
# run prints SURVIVED, KILLED (confirm cause), TIMEOUT or ERROR. KILLED needs a green baseline
# before and after, and output that matches MUTANT_ASSERT (grep -E).
# MUTANT_ERROR (grep -E) adds error patterns. CMD gets a minimal environment;
# MUTANT_ENV lists more variable names to pass, separated by spaces.
# MUTANT_NO_NET=1 runs CMD without a network (unshare -rn) or not at all.
# Guarantees and limits: see SKILL.md.
set -eu

# inherited when called from a git hook: they would redirect git to the original
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY

die() { echo "mutant: $1" >&2; exit "${2:-2}"; }
dirty() { die "DIRTY: $1. Read the worktree, then run cleanup and setup again." 3; }
# no hooks or fsmonitor command: they must not cause side effects
g() { git -c core.hooksPath=/dev/null -c core.fsmonitor=false -c core.quotepath=false "$@"; }
patchdiff() { g "$@" --binary --no-color --no-ext-diff --no-textconv --src-prefix=a/ --dst-prefix=b/; }
# output that shows a broken run, not a failed assertion
errors='compilation (error|failure|failed)|compile error|syntax ?error|connection (refused|reset|timed out)|could not connect|cannot find (module|symbol)|module ?not ?found|no module named|out of ?memory|no space left'
errors="$errors"'|error TS[0-9]+|ImportError|NameError|IndentationError|error\[E[0-9]+\]|could not compile|\[build failed\]'
errors="$errors"'|ECONNREFUSED|ENOTFOUND|UnknownHostException|permission denied|ENOSPC|too many open files'

fingerprint() { # repo
    (
        cd "$1"
        g rev-parse HEAD
        g symbolic-ref -q HEAD || echo detached
        g --no-optional-locks status --porcelain=v2 -z --untracked-files=all
        patchdiff --no-optional-locks diff --cached
        patchdiff --no-optional-locks diff
        # shellcheck disable=SC2016 # expands in the inner shell
        g ls-files -z --others --exclude-standard | xargs -0 sh -c '
            for f do
                if [ -L "$f" ]; then printf "link %s %s\n" "$f" "$(readlink "$f")"
                elif [ -f "$f" ]; then
                    x=-; [ ! -x "$f" ] || x=x
                    printf "file %s %s %s\n" "$f" "$x" "$(git hash-object --no-filters -- "$f")"
                fi
            done' sh
    )
}

load() { # state dir: sets S, T (worktree) and O (original)
    [ -n "${1:-}" ] && [ -d "$1" ] || die "no state dir: ${1:-}"
    S=$(cd "$1" && pwd -P)
    case ${S##*/} in crew-mutant.*) ;; *) die "not a mutant state dir: $S" ;; esac
    [ -f "$S/.crew-mutant" ] && [ "$(cat "$S/.crew-mutant")" = "$S" ] || die "not a mutant state dir: $S"
    T=$S/wt
    O=$(cat "$S/repo")
}

# git -C on a swapped or broken worktree would act on another repository
check_wt() {
    [ ! -L "$T" ] && [ "$(g -C "$T" rev-parse --show-toplevel 2>/dev/null)" = "$T" ] ||
        dirty "$T is not the worktree that setup made"
}

verify_clean() {
    check_wt
    [ "$(g -C "$T" rev-parse HEAD)" = "$(cat "$S/head")" ] || dirty "the worktree HEAD moved"
    g -C "$T" diff --quiet --no-ext-diff || dirty "files differ from the baseline"
    [ -z "$(g -C "$T" ls-files --others --exclude-standard)" ] || dirty "new untracked files"
    [ "$(g -C "$T" write-tree)" = "$(cat "$S/baseline")" ] || dirty "the index differs from the baseline"
}

# shellcheck disable=SC2329 # called by the EXIT trap
setup_failed() {
    g -C "$O" worktree remove --force "$T" >/dev/null 2>&1 || :
    rm -rf "$S"
}

cmd_setup() {
    O=$(g rev-parse --show-toplevel) || die "run setup inside a git repository"
    head=$(g -C "$O" rev-parse --verify -q HEAD) || die "the repository has no commit"
    [ -z "$(g -C "$O" ls-files -u)" ] || die "resolve the merge conflicts first"
    # changes behind these flags are invisible to diff and status
    ! g -C "$O" ls-files -v | grep -q '^[a-zS] ' ||
        die "clear assume-unchanged and skip-worktree first (git ls-files -v shows them)"
    S=$(mktemp -d "${TMPDIR:-/tmp}/crew-mutant.XXXXXX")
    S=$(cd "$S" && pwd -P)
    T=$S/wt
    trap setup_failed EXIT
    trap 'exit 130' INT TERM HUP
    case $S/ in "$O"/*) die "TMPDIR is inside the repository" ;; esac
    printf '%s\n' "$S" > "$S/.crew-mutant"
    printf '%s\n' "$O" > "$S/repo"
    printf '%s\n' "$head" > "$S/head"
    fingerprint "$O" > "$S/original"

    g -C "$O" worktree add --quiet --detach "$T" "$head" >&2
    patchdiff -C "$O" --no-optional-locks diff --ignore-submodules HEAD > "$S/tracked.patch"
    [ ! -s "$S/tracked.patch" ] || g -C "$T" apply --index --whitespace=nowarn "$S/tracked.patch"
    (
        cd "$O"
        # shellcheck disable=SC2016 # expands in the inner shell
        g ls-files -z --others --exclude-standard | xargs -0 sh -c '
            set -e
            t=$1; shift
            for f do
                case $f in */) echo "mutant: skipped nested repository $f" >&2; continue ;; esac
                mkdir -p "$t/$(dirname "./$f")"
                cp -pP "./$f" "$t/$f"
            done' sh "$T"
    )
    # a test that writes through such a link would change the original
    find "$T" -type l -exec sh -c '
        o=$1; shift
        for l do
            r=$(readlink -f "$l") || r=$(readlink "$l")
            case $r/ in "$o"/*) echo "mutant: link into the original: $l -> $r" >&2; exit 1 ;; esac
            case $o/ in "${r%/}"/*) echo "mutant: link above the original: $l -> $r" >&2; exit 1 ;; esac
        done' sh "$O" {} + || die "remove or make relative the links that reach the repository"
    g -C "$T" add -A
    g -C "$T" write-tree > "$S/baseline"
    cp "$S/baseline" "$S/snapshot"
    fingerprint "$O" | cmp -s - "$S/original" || die "the original changed during setup" 1
    trap - EXIT INT TERM HUP
    printf '%s\n' "$S"
}

restore() {
    [ -z "$pid" ] || { kill -TERM "$pid" 2>/dev/null || :; wait "$pid" 2>/dev/null || :; pid=; }
    check_wt
    # one path only, from the baseline index
    g -C "$T" checkout-index -f -- "$target"
}

run_cmd() { # log CMD... : runs in the worktree; sets rc and elapsed
    log=$1
    shift
    cd "$T"
    start=$(date +%s)
    timeout -k 5 "$limit" "$@" > "$log" 2>&1 &
    pid=$!
    rc=0
    wait "$pid" || rc=$?
    pid=
    elapsed=$(($(date +%s) - start))
    cd "$S"
}

result() { # verdict reason : the log and rc of the last run_cmd
    echo "exit: $rc"
    echo "log: $log"
    echo "--- last lines"
    tail -n 20 "$log"
    echo "---"
    [ -z "$2" ] || echo "reason: $2"
    echo "$1"
    [ "$1" != ERROR ] || exit 4
}

# 0 found, 1 not found; validated before use
matches() { grep -q -E -e "$1" "$2"; }

cmd_run() {
    load "${1:-}"
    [ $# -ge 5 ] && [ "$4" = -- ] || die "usage: run STATE SECONDS PATCH -- CMD..."
    limit=$2
    patch=$3
    shift 4
    case $limit in '' | *[!0-9]* | 0*) die "timeout must be a positive integer: '$limit'" ;; esac
    command -v timeout >/dev/null 2>&1 || die "the 'timeout' command is missing"
    [ -f "$patch" ] || die "no patch file: $patch"
    patch=$(cd "$(dirname "$patch")" && pwd)/${patch##*/}
    assert=${MUTANT_ASSERT:-}
    errors="$errors${MUTANT_ERROR:+|$MUTANT_ERROR}"
    for re in "$assert" "$errors"; do
        rc=0
        printf '\n' | grep -q -E -e "$re" 2>/dev/null || rc=$?
        [ "$rc" -le 1 ] || die "invalid pattern: $re"
    done
    [ -z "$assert" ] || ! printf '\n' | grep -q -E -e "$assert" ||
        die "MUTANT_ASSERT matches an empty line, so it matches any output: $assert"
    if [ "${MUTANT_NO_NET:-}" = 1 ]; then
        unshare -rn true 2>/dev/null || die "MUTANT_NO_NET=1: cannot remove the network here"
        set -- unshare -rn "$@"
    fi

    # minimal environment: inherited secrets must not reach CMD
    mkdir -p "$S/home"
    for name in ${MUTANT_ENV:-}; do
        case $name in [0-9]* | *[!A-Za-z0-9_]*) die "invalid name in MUTANT_ENV: $name" ;; esac
    done
    # no .pyc files: a stale one can keep the mutant alive after the restore
    set -- PYTHONDONTWRITEBYTECODE=1 "$@"
    for name in ${MUTANT_ENV:-} PATH LANG TMPDIR $(env | sed -n 's/^\(LC_[A-Z_]*\)=.*/\1/p'); do
        if value=$(printenv "$name"); then set -- "$name=$value" "$@"; fi
    done
    # first, so that a HOME from MUTANT_ENV wins
    set -- env -i "HOME=$S/home" "$@"
    verify_clean

    stat=$(g -C "$T" apply --numstat "$patch") || die "not a valid patch: $patch"
    [ "$(printf '%s\n' "$stat" | wc -l)" -eq 1 ] || die "a mutant changes exactly one file"
    [ -z "$(g -C "$T" apply --summary "$patch")" ] || die "a mutant cannot create, delete, rename or chmod"
    target=$(printf '%s\n' "$stat" | cut -f3-)
    g -C "$T" --literal-pathspecs ls-files --error-unmatch -- "$target" >/dev/null 2>&1 ||
        die "the patch target is not in the baseline: $target"

    logs=$(mktemp -d "$S/run.XXXXXX")
    pid=
    trap restore EXIT
    trap 'exit 130' INT TERM HUP
    run_cmd "$logs/before.log" "$@"
    verify_clean
    [ "$rc" = 0 ] || result ERROR "the command fails on the clean baseline"

    g -C "$T" apply --whitespace=nowarn "$patch" || die "the patch does not apply: $patch"
    run_cmd "$logs/mutant.log" "$@"
    restore
    verify_clean

    case $rc in
        0) result SURVIVED "" ;;
        124) result TIMEOUT "" ;;
        125 | 126 | 127) result ERROR "the test command did not run" ;;
        137)
            [ "$elapsed" -ge "$limit" ] || result ERROR "stopped by a signal"
            result TIMEOUT ""
            ;;
        *)
            [ "$rc" -le 128 ] || result ERROR "stopped by a signal"
            [ -n "$assert" ] || result ERROR "MUTANT_ASSERT is not set: the failure cannot be attributed"
            ! grep -q -i -E -e "$errors" "$log" || result ERROR "the output matches an error pattern"
            matches "$assert" "$log" || result ERROR "no assertion match in the output"
            ! matches "$assert" "$logs/before.log" || result ERROR "MUTANT_ASSERT also matches the green baseline"
            mrc=$rc
            mlog=$log
            run_cmd "$logs/after.log" "$@"
            verify_clean
            [ "$rc" = 0 ] || result ERROR "the command also fails after the mutant was removed"
            rc=$mrc
            log=$mlog
            result "KILLED (confirm cause)" ""
            ;;
    esac
}

cmd_accept() {
    load "${1:-}"
    shift
    [ $# -gt 0 ] || die "usage: accept STATE PATH..."
    for p do
        case $p in /* | .. | ../* | */.. | */../*) die "use a path relative to the worktree: $p" ;; esac
        [ -L "$T/$p" ] || [ ! -d "$T/$p" ] || die "name files, not directories: $p"
    done
    check_wt
    [ "$(g -C "$T" write-tree)" = "$(cat "$S/baseline")" ] || dirty "the index differs from the baseline"
    g -C "$T" --literal-pathspecs add -A -- "$@"
    g -C "$T" write-tree > "$S/baseline"
}

cmd_export() {
    load "${1:-}"
    verify_clean
    patchdiff -C "$T" diff "$(cat "$S/snapshot")" "$(cat "$S/baseline")"
}

cmd_check() {
    load "${1:-}"
    if fingerprint "$O" | cmp -s - "$S/original"; then
        echo "original: unchanged"
    else
        echo "original: CHANGED since setup"
        return 1
    fi
}

cmd_cleanup() {
    if [ -n "${1:-}" ] && [ ! -e "$1" ]; then echo "already removed: $1"; return 0; fi
    load "${1:-}"
    cmd_check "$S" || :
    cd "$O"
    # remove a link itself, never what it points to
    [ ! -L "$T" ] || rm "$T"
    if ! g worktree remove --force "$T" >/dev/null 2>&1; then
        # broken or half-removed worktree: delete our copy, then unregister it
        rm -rf "$T"
        g worktree remove --force "$T" >/dev/null 2>&1 || :
    fi
    rm -rf "$S"
    echo "removed: $S"
}

[ $# -gt 0 ] || die "usage: mutant.sh setup|run|accept|export|check|cleanup"
sub=$1
shift
case $sub in
    setup | run | accept | export | check | cleanup) "cmd_$sub" "$@" ;;
    *) die "unknown command: $sub" ;;
esac
