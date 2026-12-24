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
# Exit: 0 ok, 1 original changed or failure, 2 usage or refused, 3 DIRTY.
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

fingerprint() { # repo
    (
        cd "$1"
        g rev-parse HEAD
        g symbolic-ref -q HEAD || echo detached
        g --no-optional-locks status --porcelain=v2 -z --untracked-files=all
        patchdiff --no-optional-locks diff --cached
        patchdiff --no-optional-locks diff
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
    if [ "${MUTANT_NO_NET:-}" = 1 ]; then
        unshare -rn true 2>/dev/null || die "MUTANT_NO_NET=1: cannot remove the network here"
        set -- unshare -rn "$@"
    fi
    verify_clean

    stat=$(g -C "$T" apply --numstat "$patch") || die "not a valid patch: $patch"
    [ "$(printf '%s\n' "$stat" | wc -l)" -eq 1 ] || die "a mutant changes exactly one file"
    [ -z "$(g -C "$T" apply --summary "$patch")" ] || die "a mutant cannot create, delete, rename or chmod"
    target=$(printf '%s\n' "$stat" | cut -f3-)
    g -C "$T" --literal-pathspecs ls-files --error-unmatch -- "$target" >/dev/null 2>&1 ||
        die "the patch target is not in the baseline: $target"

    pid=
    trap restore EXIT
    trap 'exit 130' INT TERM HUP
    g -C "$T" apply --whitespace=nowarn "$patch" || die "the patch does not apply: $patch"
    cd "$T"
    # no .pyc files: a stale one can keep the mutant alive after the restore
    PYTHONDONTWRITEBYTECODE=1 timeout -k 5 "$limit" "$@" &
    pid=$!
    rc=0
    wait "$pid" || rc=$?
    pid=
    cd "$S"
    trap - EXIT
    restore
    verify_clean
    case $rc in
        0) echo SURVIVED ;;
        124 | 137) echo TIMEOUT ;;
        125 | 126 | 127) die "the test command did not run (exit $rc)" ;;
        *) echo KILLED ;;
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
