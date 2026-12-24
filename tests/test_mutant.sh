#!/bin/sh
# Tests for skills/mutation-testing/mutant.sh: isolation, restore and cleanup,
# all on temporary repositories with a temporary HOME.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
mutant=$repo/skills/mutation-testing/mutant.sh

W=$(mktemp -d "${TMPDIR:-/tmp}/crew-t-mutant.XXXXXX")
W=$(cd "$W" && pwd -P)
trap 'rm -rf "$W"' EXIT
export HOME="$W/home" TMPDIR="$W/tmp"
mkdir -p "$HOME" "$TMPDIR"
unset CREW_HOME GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE MUTANT_NO_NET MUTANT_ERROR MUTANT_ENV
export MUTANT_ASSERT='not ok limit'
export GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid
export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid

n=0
failed=0
ok() { n=$((n + 1)); echo "ok $n - $1"; }
nok() { n=$((n + 1)); failed=1; echo "not ok $n - $1"; }
check() { d=$1; shift; if "$@"; then ok "$d"; else nok "$d"; fi; }

if ! command -v timeout >/dev/null 2>&1; then
    echo "ok 1 - mutant.sh # SKIP timeout not installed"
    echo "1..1"
    exit 0
fi

# m args... : runs mutant.sh inside the original repo; sets rc, $W/out, $W/err
m() {
    set +e
    (cd "$O" && sh "$mutant" "$@") > "$W/out" 2> "$W/err" < /dev/null
    rc=$?
    set -e
}
verdict() { tail -n 1 "$W/out"; }
# every file, link and mode outside .git
snap() {
    (cd "$O" && find . -path ./.git -prune -o \( -type f -o -type l \) -print | LC_ALL=C sort |
        while IFS= read -r f; do
            if [ -L "$f" ]; then echo "$f -> $(readlink "$f")"; else echo "$f"; [ ! -x "$f" ] || echo exec; cksum < "$f"; fi
        done
    git status --porcelain)
}

O=$W/orig
mkdir -p "$O"
cd "$O"
git init -q .
printf 'limit=10\n' > prod.txt
printf 'other=1\n' > other.txt
printf 'old\n' > gone.txt
echo 'ignored.log' > .gitignore
git add -A
git commit -qm one
# uncommitted state: unstaged, staged, deleted, untracked and a symlink
printf 'limit=10\nextra=2\n' > prod.txt
printf 'other=2\n' > other.txt
git add other.txt
rm gone.txt
mkdir sub
printf 'new test\n' > 'sub/new test.txt'
ln -s prod.txt link
printf '#!/bin/sh\necho hooked > "%s/hook-ran"\n' "$W" > .git/hooks/post-checkout
chmod +x .git/hooks/post-checkout
cd "$W"
snap > "$W/before"

m setup
S=$(cat "$W/out")
T=$S/wt
check "setup: exit 0 and prints a state dir outside the repo" sh -c "test $rc = 0 && test -d '$T' && case '$S' in '$O'/*) exit 1 ;; esac"
check "setup: no checkout hook ran" test ! -e "$W/hook-ran"
check "setup: tracked changes reproduced" sh -c "cmp -s '$O/prod.txt' '$T/prod.txt' && cmp -s '$O/other.txt' '$T/other.txt' && test ! -e '$T/gone.txt'"
check "setup: untracked file and symlink reproduced" sh -c "cmp -s '$O/sub/new test.txt' '$T/sub/new test.txt' && test -L '$T/link'"
snap > "$W/after"
check "setup: original byte-identical" cmp -s "$W/before" "$W/after"

# mutant patches: made in a scratch copy of the reproduced files
mkpatch() { # out file sed-expression
    rm -rf "$W/p"
    mkdir -p "$W/p/a" "$W/p/b"
    cp "$T/$2" "$W/p/a/$2"
    sed "$3" "$T/$2" > "$W/p/b/$2"
    (cd "$W/p" && git diff --no-index --no-prefix "a/$2" "b/$2" > "$1") || true
}
mkpatch "$W/mut.patch" prod.txt 's/limit=10/limit=11/'
mkpatch "$W/other.patch" other.txt 's/other=2/other=3/'
cat "$W/mut.patch" "$W/other.patch" > "$W/multi.patch"

limit_test="grep -q '^limit=10\$' prod.txt || { echo 'not ok limit'; exit 1; }"
m run "$S" 20 "$W/mut.patch" -- sh -c "$limit_test"
check "killed: failing command" sh -c "test $rc = 0 && test '$(verdict)' = 'KILLED (confirm cause)'"
check "restore after a failing command" cmp -s "$O/prod.txt" "$T/prod.txt"
check "killed: raw exit code, output tail and full logs" sh -c "grep -q '^exit: 1\$' '$W/out' && grep -q 'not ok limit' '$W/out' && test -f \"\$(sed -n 's/^log: //p' '$W/out')\""
m run "$S" 20 "$W/mut.patch" -- grep -q '^extra=2$' prod.txt
check "survived: passing command" sh -c "test $rc = 0 && test '$(verdict)' = SURVIVED"
m run "$S" 1 "$W/mut.patch" -- sh -c "grep -q '^limit=10\$' prod.txt || sleep 30"
check "timeout: reported apart from killed" sh -c "test $rc = 0 && test '$(verdict)' = TIMEOUT"
check "restore after a timed-out command" cmp -s "$O/prod.txt" "$T/prod.txt"
# every failure that the mutant cannot be blamed for is ERROR (exit 4)
is_error() { # description reason : after m run
    check "$1" sh -c "test $rc = 4 && test '$(verdict)' = ERROR && grep -q '$2' '$W/out' && cmp -s '$O/prod.txt' '$T/prod.txt'"
}
mutated="! grep -q '^limit=10\$' prod.txt"
red() { m run "$S" 20 "$W/mut.patch" -- sh -c "$1"; }
red 'echo "not ok limit"; exit 1'
is_error "red baseline" 'fails on the clean baseline'
m run "$S" 20 "$W/mut.patch" -- no-such-command-here
is_error "missing command" 'fails on the clean baseline'
red "if $mutated; then no-such-command-here; fi"
is_error "command not found with the mutant" 'did not run'
red "if $mutated; then kill -KILL \$\$; fi"
is_error "killed by a signal" 'signal'
red "if $mutated; then echo 'Compilation failed: not ok limit'; exit 1; fi"
is_error "compile error, even when the assertion pattern matches" 'error pattern'
red "if $mutated; then echo 'db: Connection refused'; exit 1; fi"
is_error "infrastructure failure after a green baseline" 'error pattern'
# one case per group of the built-in list; each also matches the assert pattern
for msg in 'a.ts(1,1): error TS2304: x' 'ImportError: x' 'NameError: x' 'IndentationError: x' \
    'error[E0425]: x' 'error: could not compile x' 'FAIL pkg [build failed]' \
    'connect ECONNREFUSED' 'getaddrinfo ENOTFOUND db' 'java.net.UnknownHostException: db' \
    'open x: Permission denied' 'write: ENOSPC' 'accept: Too many open files'; do
    red "if $mutated; then echo '$msg'; echo 'not ok limit'; exit 1; fi"
    is_error "built-in error: $msg" 'error pattern'
done
export MUTANT_ERROR='disk quota'
red "if $mutated; then echo 'disk quota; not ok limit'; exit 1; fi"
unset MUTANT_ERROR
is_error "project error pattern" 'error pattern'
red "if $mutated; then echo 'not ok other'; exit 1; fi"
is_error "unrelated failing test" 'no assertion'
MUTANT_ASSERT=''
red "$limit_test"
is_error "no assertion pattern given" 'MUTANT_ASSERT'
MUTANT_ASSERT='limit'
red "echo 'ok limit'; $limit_test"
is_error "pattern that also matches the green run" 'also matches'
MUTANT_ASSERT='not ok limit'
rm -f "$W/broke"
red "if $mutated; then : > '$W/broke'; fi; test ! -e '$W/broke' || { echo 'not ok limit'; exit 1; }"
is_error "baseline red after the failure" 'after the mutant'
for re in '.*' 'x*' '^'; do
    MUTANT_ASSERT=$re
    red true
    check "pattern '$re' matches an empty line: refused" test "$rc" = 2
done
MUTANT_ASSERT='['
red true
check "invalid pattern is refused" test "$rc" = 2
MUTANT_ASSERT='not ok limit'

# CMD gets a minimal environment
export CREW_TEST_SECRET=s3cret CREW_TEST_PASS=passed
# shellcheck disable=SC2016 # expands in the inner shell
env_test='test -z "${CREW_TEST_SECRET+x}" && test "$HOME" = "$1/home"'
red_env() { m run "$S" 20 "$W/mut.patch" -- sh -c "$1" sh "$S"; }
red_env "$env_test && test -z \"\${CREW_TEST_PASS+x}\""
check "secret variable and real HOME do not reach the command" test "$(verdict)" = SURVIVED
export MUTANT_ENV='CREW_TEST_PASS CREW_TEST_UNSET'
red_env "$env_test && test \"\$CREW_TEST_PASS\" = passed && test -z \"\${CREW_TEST_UNSET+x}\""
check "MUTANT_ENV passes the listed names only" test "$(verdict)" = SURVIVED
export MUTANT_ENV='HOME'
# shellcheck disable=SC2016 # expands in the inner shell
red 'test "$HOME" = '"'$HOME'"
check "MUTANT_ENV can pass the real HOME" test "$(verdict)" = SURVIVED
export MUTANT_ENV='A=B'
red true
check "invalid MUTANT_ENV name is refused" test "$rc" = 2
unset MUTANT_ENV CREW_TEST_SECRET CREW_TEST_PASS

(cd "$O" && exec sh "$mutant" run "$S" 60 "$W/mut.patch" -- sh -c "grep -q '^limit=10\$' prod.txt || { : > '$W/started'; sleep 30; }") > /dev/null 2>&1 &
pid=$!
i=0
while [ ! -e "$W/started" ] && [ "$i" -lt 20 ]; do sleep 1; i=$((i + 1)); done
kill -TERM "$pid"
wait "$pid" 2>/dev/null || true
check "restore after the run is terminated" cmp -s "$O/prod.txt" "$T/prod.txt"

for bad in 0 abc ''; do
    m run "$S" "$bad" "$W/mut.patch" -- true
    check "timeout '$bad' is refused" test "$rc" = 2
done
m run "$S" 20 "$W/multi.patch" -- true
check "multi-file patch rejected" sh -c "test $rc = 2 && cmp -s '$O/other.txt' '$T/other.txt'"
if unshare -rn true 2>/dev/null; then expect=0; else expect=2; fi
export MUTANT_NO_NET=1
m run "$S" 20 "$W/mut.patch" -- true
unset MUTANT_NO_NET
check "MUTANT_NO_NET runs without network or fails closed" test "$rc" = "$expect"

# accept and export: a new test, a strengthened one and a removed one
printf 'assert limit is 10\n' > "$T/new_test.txt"
printf 'new test\nstronger\n' > "$T/sub/new test.txt"
rm "$T/link"
m run "$S" 20 "$W/mut.patch" -- true
check "unaccepted changes: run refuses with DIRTY" sh -c "test $rc = 3 && grep -q DIRTY '$W/err'"
m export "$S"
check "unaccepted changes: export refuses" test "$rc" = 3
m accept "$S" .
check "accept refuses a directory" test "$rc" = 2
m accept "$S" new_test.txt 'sub/new test.txt' link
check "accept: stages new, changed and deleted files" test "$rc" = 0
m run "$S" 20 "$W/mut.patch" -- sh -c "$limit_test"
check "accept: new baseline is clean" sh -c "test $rc = 0 && test '$(verdict)' = 'KILLED (confirm cause)'"
m check "$S"
check "check: original unchanged" test "$rc" = 0
m export "$S"
cp "$W/out" "$W/export.patch"
check "export: holds only accepted changes" sh -c "grep -q stronger '$W/export.patch' && ! grep -q 'limit=1' '$W/export.patch'"
snap > "$W/after"
check "original byte-identical after the whole iteration" cmp -s "$W/before" "$W/after"
check "export: applies cleanly to the original" git -C "$O" apply "$W/export.patch"
check "export: round trip matches the worktree" sh -c "cmp -s '$O/new_test.txt' '$T/new_test.txt' && cmp -s '$O/sub/new test.txt' '$T/sub/new test.txt' && test ! -e '$O/link'"
m check "$S"
check "check: detects a change to the original" test "$rc" = 1

m run "$S" 20 "$W/mut.patch" -- sh -c 'echo x > stray.txt'
check "stray file written by the command gives DIRTY" sh -c "test $rc = 3 && grep -q DIRTY '$W/err' && cmp -s '$O/prod.txt' '$T/prod.txt'"

mkdir -p "$W/tmp/crew-mutant.foreign"
echo keep > "$W/tmp/crew-mutant.foreign/keep"
m cleanup "$W/tmp/crew-mutant.foreign"
check "cleanup refuses a foreign directory" sh -c "test $rc = 2 && test -f '$W/tmp/crew-mutant.foreign/keep'"
cp -R "$S" "$W/tmp/crew-mutant.copy"
m cleanup "$W/tmp/crew-mutant.copy"
check "cleanup refuses a copied state dir" sh -c "test $rc = 2 && test -d '$T'"
snap > "$W/before"
m cleanup "$S"
check "cleanup: removes its own state, dirty worktree included" sh -c "test $rc = 0 && test ! -e '$S'"
check "cleanup: worktree unregistered" test "$(git -C "$O" worktree list | wc -l)" -eq 1
snap > "$W/after"
check "cleanup: original untouched" cmp -s "$W/before" "$W/after"
m cleanup "$S"
check "cleanup: second call is harmless" test "$rc" = 0

# a failed setup leaves nothing behind
mkdir -p "$W/fail"
printf '#!/bin/sh\nexit 1\n' > "$W/fail/cp"
chmod +x "$W/fail/cp"
echo u > "$O/untracked-for-cp"
set +e
(cd "$O" && PATH="$W/fail:$PATH" sh "$mutant" setup) > /dev/null 2>&1
rc=$?
set -e
check "partial setup failure cleans up" sh -c "test $rc != 0 && test \"\$(git -C '$O' worktree list | wc -l)\" -eq 1 && test \"\$(ls '$TMPDIR' | grep -c '^crew-mutant\\.[A-Za-z0-9]\\{6\\}\$')\" = 0"

# a quote in the repository path must not break the failure cleanup
Q="$W/o'quote"
git init -q "$Q"
git -C "$Q" commit -qm one --allow-empty
echo u > "$Q/u"
set +e
(cd "$Q" && PATH="$W/fail:$PATH" sh "$mutant" setup) > /dev/null 2>&1
rc=$?
set -e
check "setup failure with a quote in the path cleans up" test "$rc" != 0 -a "$(git -C "$Q" worktree list | wc -l)" -eq 1

# gate findings: a fresh repository with hostile git config
O=$W/gate
git init -q "$O"
cd "$O"
printf 'limit=10\n' > prod.txt
printf 'a=1\n' > 'prix_é.txt'
echo 'ignored.log' > .gitignore
git add -A
git commit -qm one
printf 'limit=10\nwip=1\n' > prod.txt
git config color.ui always
printf '#!/bin/sh\necho ran > "%s/fsmonitor-ran"\n' "$W" > "$W/fsmonitor"
chmod +x "$W/fsmonitor"
git config core.fsmonitor "$W/fsmonitor"
cd "$W"

refused() { # description : setup fails and leaves no worktree or state
    check "$1" sh -c "test $rc != 0 && test \"\$(git -C '$O' -c core.fsmonitor=false worktree list | wc -l)\" -eq 1 && test \"\$(ls '$TMPDIR' | grep -c '^crew-mutant\\.[A-Za-z0-9]\\{6\\}\$')\" = $states"
}
states=$(find "$TMPDIR" -maxdepth 1 -name 'crew-mutant.??????' | wc -l)

m setup
S=$(cat "$W/out")
T=$S/wt
check "setup: works with color.ui=always" sh -c "test $rc = 0 && cmp -s '$O/prod.txt' '$T/prod.txt'"
check "setup: core.fsmonitor command is not run" test ! -e "$W/fsmonitor-ran"
git -C "$O" config --unset core.fsmonitor

# the documented way to make a mutant patch
mk() { # file sed-expression out
    sed "$2" "$T/$1" > "$W/mk" && cp "$W/mk" "$T/$1"
    git -C "$T" diff --no-color --no-ext-diff --src-prefix=a/ --dst-prefix=b/ > "$3"
    git -C "$T" checkout-index -f -- "$1"
}
mk 'prix_é.txt' 's/a=1/a=2/' "$W/utf.patch"
m run "$S" 20 "$W/utf.patch" -- sh -c "grep -q '^a=1\$' 'prix_é.txt' || { echo 'not ok limit'; exit 1; }"
check "non-ASCII target: killed and restored" sh -c "test $rc = 0 && test '$(verdict)' = 'KILLED (confirm cause)' && cmp -s '$O/prix_é.txt' '$T/prix_é.txt'"

printf 'diff --git a/n b/n\nnew file mode 100644\n--- /dev/null\n+++ b/n\n@@ -0,0 +1 @@\n+x\n' > "$W/create.patch"
printf 'diff --git a/prix_é.txt b/prix_é.txt\ndeleted file mode 100644\n--- a/prix_é.txt\n+++ /dev/null\n@@ -1 +0,0 @@\n-a=1\n' > "$W/delete.patch"
printf 'diff --git a/prod.txt b/prod.txt\nold mode 100644\nnew mode 100755\n' > "$W/chmod.patch"
for p in create delete chmod; do
    m run "$S" 20 "$W/$p.patch" -- true
    check "$p patch is refused" sh -c "test $rc = 2 && grep -q 'cannot create, delete' '$W/err'"
done
echo a > "$T/ignored.log"
printf -- '--- a/ignored.log\n+++ b/ignored.log\n@@ -1 +1 @@\n-a\n+b\n' > "$W/outside.patch"
m run "$S" 20 "$W/outside.patch" -- true
check "target outside the baseline is refused" sh -c "test $rc = 2 && grep -q 'not in the baseline' '$W/err'"

mk prod.txt 's/limit=10/limit=11/' "$W/gate.patch"
snap > "$W/before"
# shellcheck disable=SC2016 # $1 belongs to the inner shell
m run "$S" 20 "$W/gate.patch" -- sh -c 'grep -q "^limit=10$" prod.txt || { cd .. && mv wt moved && ln -s "$1" wt; }' sh "$O"
snap > "$W/after"
check "worktree swapped for a link: DIRTY and original untouched" sh -c "test $rc = 3 && cmp -s '$W/before' '$W/after'"
m export "$S"
check "linked worktree: export refuses" test "$rc" = 3
m cleanup "$S"
snap > "$W/after"
check "linked worktree: cleanup removes it, original untouched" sh -c "test $rc = 0 && test ! -e '$S' && cmp -s '$W/before' '$W/after' && test \"\$(git -C '$O' worktree list | wc -l)\" -eq 1"

ln -s "$O/prod.txt" "$O/abs-link"
m setup
refused "setup refuses a link into the original"
rm "$O/abs-link"
ln -s "$O/not-yet" "$O/dangling"
m setup
refused "setup refuses a dangling link into the original"
rm "$O/dangling"
ln -s "$W" "$O/up-link"
m setup
refused "setup refuses a link to a parent folder of the original"
rm "$O/up-link"
for flag in assume-unchanged skip-worktree; do
    git -C "$O" update-index "--$flag" prod.txt
    m setup
    refused "setup refuses $flag files"
    git -C "$O" update-index "--no-$flag" prod.txt
done
GIT_OBJECT_DIRECTORY=$W/nowhere
export GIT_OBJECT_DIRECTORY
m setup
unset GIT_OBJECT_DIRECTORY
check "setup ignores GIT_OBJECT_DIRECTORY" test "$rc" = 0
m cleanup "$(cat "$W/out")"

sh "$repo/install.sh" --global > "$W/inst.out" 2>&1 || { cat "$W/inst.out"; echo "Bail out! install failed"; exit 1; }
check "install: mutant.sh ships with the skill" cmp -s "$mutant" "$HOME/.claude/skills/mutation-testing/mutant.sh"

echo "1..$n"
exit "$failed"
