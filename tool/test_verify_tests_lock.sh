#!/usr/bin/env bash
# Mutant harness for tool/verify_tests_lock.sh (VERIFY-LOCK-1).
#
# Builds throwaway sandbox repos and checks the gate's behaviour on each:
#   C0  clean lock                          -> rc 0, "verify_tests_lock: OK"
#   A   file deleted together with its lock line (header not regenerated)
#                                           -> FAIL (COUNT/LISTHASH)
#   B   lock line deleted for a file outside the four scanned dirs
#       (content_pipeline/...)              -> FAIL (COUNT/LISTHASH)
#   C   lock line commented out             -> FAIL (COMMENTED)
#   D   last lock line has no trailing newline and its file changed
#                                           -> FAIL (CHANGED/NOEOL)
#   E   file whose path only matches a lock line through regex dots
#       (test/a_test.dart vs test/a_testXdart) -> FAIL (UNLOCKED exact match)
#   F   file content changed, lock untouched -> FAIL (CHANGED, classic case)
#   G   entry dropped AND header regenerated over the truncated list
#       (the #192 re-lock case)              -> rc 0: NOT caught, by design
#                                                limit (header is
#                                                self-referential)
#   H   header lines removed                  -> FAIL (NOHEADER)
#   I   duplicated entry line, header regenerated
#                                           -> FAIL (DUPLICATE)
#   J   empty line inserted                   -> FAIL (BADLINE)
#   K   one path swapped for another, entry count unchanged, header stale
#                                           -> FAIL (LISTHASH only)
#
# Against the pre-VERIFY-LOCK-1 script, nine cases pass the gate (rc 0):
# A-E, H, I, J and K — those nine "UNMET" lines are the leak evidence
# (verified by running this harness against main's script). G passes
# both scripts by design: it documents the known limit. Against the
# patched script every case must be MET.
#
# Usage: bash tool/test_verify_tests_lock.sh [path-to-verify_tests_lock.sh]
set -u
VERIFY="${1:-tool/verify_tests_lock.sh}"
if [ ! -f "$VERIFY" ]; then
  echo "FAIL: verify script not found: $VERIFY"
  exit 1
fi
VERIFY_ABS=$(cd "$(dirname "$VERIFY")" && pwd)/$(basename "$VERIFY")
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
unmet=0

# build_base <dir>: three locked files; a_test.dart is the LAST lock line.
build_base() {
  local dir="$1"
  mkdir -p "$dir/harness" "$dir/test" "$dir/content_pipeline/tests"
  printf 'alpha\n' > "$dir/test/a_test.dart"
  printf 'bravo\n' > "$dir/test/b_test.dart"
  printf 'xray\n'  > "$dir/content_pipeline/tests/test_x.py"
  printf 'yankee\n' > "$dir/content_pipeline/tests/test_y.py"
  (
    cd "$dir"
    sha256sum test/b_test.dart \
              content_pipeline/tests/test_x.py \
              content_pipeline/tests/test_y.py \
              test/a_test.dart > harness/tests.lock.body
    count=$(wc -l < harness/tests.lock.body | tr -d ' ')
    listhash=$(awk '{print $2}' harness/tests.lock.body | LC_ALL=C sort | sha256sum | awk '{print $1}')
    {
      echo "# verify-lock-count: $count"
      echo "# verify-lock-listhash: $listhash"
      cat harness/tests.lock.body
    } > harness/tests.lock
    rm harness/tests.lock.body
  )
}

# regen_header <dir>: rewrite the two header lines from the lock's current
# entry lines, using the contract formula (filter entry lines first).
regen_header() {
  local dir="$1"
  (
    cd "$dir"
    grep -E '^[0-9a-f]{64}  ' harness/tests.lock > lock.entries
    count=$(wc -l < lock.entries | tr -d ' ')
    listhash=$(awk '{print $2}' lock.entries | LC_ALL=C sort | sha256sum | awk '{print $1}')
    {
      echo "# verify-lock-count: $count"
      echo "# verify-lock-listhash: $listhash"
      cat lock.entries
    } > harness/tests.lock
    rm lock.entries
  )
}

# run_case <name> <dir> <ok|fail> <grep-pattern-or-empty>
run_case() {
  local name="$1" dir="$2" mode="$3" pattern="$4"
  local out rc
  out=$(cd "$dir" && bash "$VERIFY_ABS" 2>&1)
  rc=$?
  local met=1
  if [ "$mode" = "ok" ]; then
    { [ $rc -eq 0 ] && printf '%s' "$out" | grep -q "verify_tests_lock: OK"; } || met=0
  else
    { [ $rc -ne 0 ] && { [ -z "$pattern" ] || printf '%s' "$out" | grep -Eq "$pattern"; }; } || met=0
  fi
  if [ $met -eq 1 ]; then
    echo "MET   $name (rc=$rc)"
  else
    echo "UNMET $name (rc=$rc) output: $(printf '%s' "$out" | tr '\n' ' ')"
    unmet=$((unmet + 1))
  fi
}

# C0 clean
d="$WORK/c0"; build_base "$d"
run_case "C0 clean lock passes" "$d" ok ""

# A: delete a file together with its lock line; header left stale.
d="$WORK/a"; build_base "$d"
rm "$d/test/b_test.dart"
grep -v "test/b_test.dart" "$d/harness/tests.lock" > "$d/harness/lock.tmp"
mv "$d/harness/lock.tmp" "$d/harness/tests.lock"
run_case "A file+line deleted is caught" "$d" fail "COUNT|LISTHASH"

# B: delete the lock line of a content_pipeline file (outside scanned dirs).
d="$WORK/b"; build_base "$d"
grep -v "content_pipeline/tests/test_x.py" "$d/harness/tests.lock" > "$d/harness/lock.tmp"
mv "$d/harness/lock.tmp" "$d/harness/tests.lock"
run_case "B line deleted outside scanned dirs is caught" "$d" fail "COUNT|LISTHASH"

# C: comment out a lock line.
d="$WORK/c"; build_base "$d"
sed -i 's|^\(.*test/b_test\.dart\)$|# \1|' "$d/harness/tests.lock"
run_case "C commented-out line is caught" "$d" fail "COMMENTED"

# D: strip the lock's trailing newline and change the last entry's file.
d="$WORK/d"; build_base "$d"
printf '%s' "$(cat "$d/harness/tests.lock")" > "$d/harness/lock.tmp"
mv "$d/harness/lock.tmp" "$d/harness/tests.lock"
printf 'alpha-CHANGED\n' > "$d/test/a_test.dart"
run_case "D no trailing newline + last file changed is caught" "$d" fail "CHANGED: test/a_test\.dart|NOEOL"

# E: path that only matches through regex dots must not count as locked.
d="$WORK/e"
mkdir -p "$d/harness" "$d/test"
printf 'alpha\n' > "$d/test/a_test.dart"
printf 'other\n' > "$d/test/a_testXdart"
(
  cd "$d"
  sha256sum test/a_testXdart > harness/tests.lock.body
  count=$(wc -l < harness/tests.lock.body | tr -d ' ')
  listhash=$(awk '{print $2}' harness/tests.lock.body | LC_ALL=C sort | sha256sum | awk '{print $1}')
  {
    echo "# verify-lock-count: $count"
    echo "# verify-lock-listhash: $listhash"
    cat harness/tests.lock.body
  } > harness/tests.lock
  rm harness/tests.lock.body
)
run_case "E regex-dot lookalike does not unlock a_test.dart" "$d" fail "UNLOCKED: test/a_test\.dart"

# F: classic content change still caught.
d="$WORK/f"; build_base "$d"
printf 'bravo-CHANGED\n' > "$d/test/b_test.dart"
run_case "F content change is caught" "$d" fail "CHANGED: test/b_test\.dart"

# G: the #192 case — drop an entry outside the scanned dirs AND regenerate
# the header over the truncated list. The header is self-referential, so
# the gate passes: this case documents the limit, it must stay rc 0.
d="$WORK/g"; build_base "$d"
# The #192 shape exactly: the file stays on disk, only its lock line is
# dropped, and the header is regenerated over the truncated list.
grep -v "content_pipeline/tests/test_x.py" "$d/harness/tests.lock" > "$d/harness/lock.tmp"
mv "$d/harness/lock.tmp" "$d/harness/tests.lock"
regen_header "$d"
run_case "G re-lock with fresh header is NOT caught (known limit)" "$d" ok ""

# H: header lines removed entirely.
d="$WORK/h"; build_base "$d"
grep -v "^# verify-lock-" "$d/harness/tests.lock" > "$d/harness/lock.tmp"
mv "$d/harness/lock.tmp" "$d/harness/tests.lock"
run_case "H missing header is caught" "$d" fail "NOHEADER"

# I: duplicate an entry line and regenerate the header, so only the
# duplicate check can fire.
d="$WORK/i"; build_base "$d"
grep "test/b_test.dart" "$d/harness/tests.lock" > "$d/harness/dup.tmp"
cat "$d/harness/dup.tmp" >> "$d/harness/tests.lock"
rm "$d/harness/dup.tmp"
regen_header "$d"
run_case "I duplicated entry is caught" "$d" fail "DUPLICATE"

# J: insert an empty line (entries and header otherwise untouched).
d="$WORK/j"; build_base "$d"
printf '\n' >> "$d/harness/tests.lock"
run_case "J empty line is caught" "$d" fail "BADLINE: empty line"

# K: swap one locked path for another file, entry count unchanged,
# header left stale: COUNT still matches, only LISTHASH can fire.
d="$WORK/k"; build_base "$d"
printf 'zulu\n' > "$d/content_pipeline/tests/test_z.py"
grep -v "content_pipeline/tests/test_y.py" "$d/harness/tests.lock" > "$d/harness/lock.tmp"
mv "$d/harness/lock.tmp" "$d/harness/tests.lock"
(cd "$d" && sha256sum content_pipeline/tests/test_z.py >> harness/tests.lock)
run_case "K same-count path swap is caught by LISTHASH" "$d" fail "LISTHASH"

echo "---"
if [ $unmet -eq 0 ]; then
  echo "test_verify_tests_lock: ALL MET"
else
  echo "test_verify_tests_lock: $unmet UNMET"
fi
exit $unmet
