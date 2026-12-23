#!/usr/bin/env bash
# Gate: every test file must match the sha256 recorded in harness/tests.lock,
# and every test file on disk must be present in the lock.
#
# VERIFY-LOCK-1 hardening. The lock carries an integrity header:
#   # verify-lock-count: <number of entry lines>
#   # verify-lock-listhash: <sha256 of the sorted entry paths, one per line>
# and is parsed strictly (entry lines and the two header lines only), so a
# lock entry can no longer disappear silently:
#   - deleting a file together with its lock line, header left stale
#                                                  -> COUNT/LISTHASH mismatch
#   - deleting a line whose file lives outside the four scanned dirs
#     (e.g. content_pipeline/...), header stale  -> COUNT/LISTHASH mismatch
#   The header is self-referential: a re-lock that regenerates the header
#   over a truncated entry list passes this gate (the #192 case). See
#   harness/contracts/VERIFY-LOCK-1.md section 2 for the exact limit.
#   - commenting a lock line out                   -> COMMENTED
#   - a missing trailing newline used to make the read loop skip the last
#     entry                                          -> NOEOL + the loop now
#     still processes the final line
#   - the UNLOCKED scan used an unanchored regex, so test/a_test.dart could
#     be "matched" by a line for test/a_testXdart    -> exact fixed-string
#     whole-path comparison
# Regenerate the header whenever entries are added/removed on purpose.
# Filter to entry lines FIRST: the unfiltered pipeline would also feed
# the two header lines into the hash and produce a listhash the gate
# itself then rejects (Fable CHỈNH 7953134483, point 1).
#   count    = grep -cE '^[0-9a-f]{64}  ' harness/tests.lock
#   listhash = grep -E '^[0-9a-f]{64}  ' harness/tests.lock |
#              awk '{print $2}' | LC_ALL=C sort | sha256sum
# Mutant harness: tool/test_verify_tests_lock.sh (cases A-K).
set -u
LOCK="harness/tests.lock"
if [ ! -f "$LOCK" ]; then
  echo "FAIL: $LOCK not found. Tests are locked from Phase E onward."
  exit 1
fi
status=0

# A missing final newline is a defect in itself: it used to hide the last
# entry from the read loop below.
if [ -n "$(tail -c 1 "$LOCK")" ]; then
  echo "NOEOL: $LOCK must end with a newline"
  status=1
fi

declared_count=""
declared_listhash=""
entries_file=$(mktemp)
locked_paths=$(mktemp)
trap 'rm -f "$entries_file" "$locked_paths"' EXIT

while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in
    "# verify-lock-count: "*)
      declared_count=${line#"# verify-lock-count: "}
      ;;
    "# verify-lock-listhash: "*)
      declared_listhash=${line#"# verify-lock-listhash: "}
      ;;
    "#"*)
      echo "COMMENTED: lock lines must not be comments: $line"
      status=1
      ;;
    "")
      echo "BADLINE: empty line in $LOCK"
      status=1
      ;;
    *)
      if ! printf '%s' "$line" | grep -Eq '^[0-9a-f]{64}  [^ ]+$'; then
        echo "BADLINE: malformed lock line: $line"
        status=1
        continue
      fi
      hash=${line%%  *}
      path=${line#*  }
      printf '%s\t%s\n' "$path" "$hash" >> "$entries_file"
      ;;
  esac
done < "$LOCK"

if [ -z "$declared_count" ] || [ -z "$declared_listhash" ]; then
  echo "NOHEADER: $LOCK lacks the verify-lock integrity header"
  status=1
fi

entry_count=$(wc -l < "$entries_file" | tr -d ' ')
if [ -n "$declared_count" ] && [ "$declared_count" != "$entry_count" ]; then
  echo "COUNT: header declares $declared_count entries, lock has $entry_count"
  status=1
fi

actual_listhash=$(cut -f1 "$entries_file" | LC_ALL=C sort | sha256sum | awk '{print $1}')
if [ -n "$declared_listhash" ] && [ "$declared_listhash" != "$actual_listhash" ]; then
  echo "LISTHASH: lock path list does not match the header listhash"
  status=1
fi

dup=$(cut -f1 "$entries_file" | LC_ALL=C sort | uniq -d)
if [ -n "$dup" ]; then
  echo "DUPLICATE: $dup"
  status=1
fi

while IFS="$(printf '\t')" read -r path hash; do
  if [ ! -f "$path" ]; then
    echo "MISSING: $path"
    status=1
    continue
  fi
  actual=$(sha256sum "$path" | awk '{print $1}')
  if [ "$actual" != "$hash" ]; then
    echo "CHANGED: $path"
    status=1
  fi
done < "$entries_file"

cut -f1 "$entries_file" | LC_ALL=C sort -u > "$locked_paths"
for f in $(find test integration_test .maestro test_driver -type f 2>/dev/null | LC_ALL=C sort); do
  if ! grep -qxF "$f" "$locked_paths"; then
    echo "UNLOCKED: $f"
    status=1
  fi
done

if [ $status -eq 0 ]; then
  echo "verify_tests_lock: OK"
fi
exit $status
