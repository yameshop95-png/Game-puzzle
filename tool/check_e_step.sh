#!/usr/bin/env bash
# E-step pre-checks, extracted from evaluate.sh so CI can run them too
# (code-review of PR #9: a gate that only runs by hand is not a gate).
# Usage: tool/check_e_step.sh <STEP>   e.g. tool/check_e_step.sh E1
# Checks, for the step's contract:
#   - the contract file exists;
#   - the step's engine package exists (mapping below; an unmapped step
#     FAILs loudly instead of being skipped);
#   - test/engine exists and contains no skipped tests;
#   - every test ID in the contract is declared as test('<ID>...' or
#     testWidgets('<ID>...' in a *_test.dart file (comments stripped,
#     test( joined with the next line when split, digit boundary after
#     the ID).
set -u
cd "$(dirname "$0")/.."
STEP="${1:-}"
if [ -z "$STEP" ]; then
  echo "FAIL: usage: tool/check_e_step.sh <STEP>"
  exit 1
fi
contract="harness/contracts/${STEP}.md"
if [ ! -f "$contract" ]; then
  echo "FAIL: $contract not found"
  exit 1
fi
# S-step pre-checks (S1-01, contract SA-6): the S steps live outside
# lib/engine + test/engine, so they get their own branch here instead
# of the engine mapping below. Checks, mirroring the E-step ones:
#   - the step's test file and lib file exist;
#   - no skipped tests in the step's test directory;
#   - every UNIT-AL ID in the contract is declared as test('<ID>...'
#     in the step's test file.
if [ "$STEP" = "S1-01" ]; then
  s_test="test/data/asset_loader_test.dart"
  s_lib="lib/services/asset_loader.dart"
  if [ ! -f "$s_test" ]; then
    echo "FAIL: $s_test does not exist"
    exit 1
  fi
  if [ ! -f "$s_lib" ]; then
    echo "FAIL: $s_lib does not exist"
    exit 1
  fi
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/data | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/data || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/data:"
    echo "$skip_hits"
    exit 1
  fi
  s_ids=$(grep -oE "UNIT-AL-[0-9]+" "$contract" | sort -u)
  if [ -z "$s_ids" ]; then
    echo "FAIL: no UNIT-AL test IDs found in $contract"
    exit 1
  fi
  for id in $s_ids; do
    if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$s_test"; then
      echo "FAIL: contract test ID $id has no test() declaration in $s_test"
      exit 1
    fi
  done
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S1-02 branch (contract SA-DB-6): same shape as S1-01, for the
# drift data layer. Checks:
#   - the step's test file and both lib files exist;
#   - no skipped tests in the step's test directory;
#   - every UNIT-DB ID in the contract is declared as test('<ID>...'
#     in the step's test file.
if [ "$STEP" = "S1-02" ]; then
  s_test="test/data/app_database_test.dart"
  s_libs="lib/data/app_database.dart lib/data/progress_dao.dart"
  if [ ! -f "$s_test" ]; then
    echo "FAIL: $s_test does not exist"
    exit 1
  fi
  for s_lib in $s_libs; do
    if [ ! -f "$s_lib" ]; then
      echo "FAIL: $s_lib does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/data | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/data || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/data:"
    echo "$skip_hits"
    exit 1
  fi
  s_ids=$(grep -oE "UNIT-DB-[0-9]+" "$contract" | sort -u)
  if [ -z "$s_ids" ]; then
    echo "FAIL: no UNIT-DB test IDs found in $contract"
    exit 1
  fi
  # dart format wraps long test names: a line ending in test( is
  # joined onto the next line before matching, mirroring the
  # E-step mirror logic below.
  s_joined=$(mktemp)
  awk '
    {
      if (hold != "") { $0 = hold $0; hold = "" }
      if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
      print
    }
    END { if (hold != "") print hold }' "$s_test" > "$s_joined"
  for id in $s_ids; do
    if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$s_joined"; then
      echo "FAIL: contract test ID $id has no test() declaration in $s_test"
      rm -f "$s_joined"
      exit 1
    fi
  done
  rm -f "$s_joined"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S1-03 branch (contract SA-UI-6): same shape as S1-01/S1-02, for
# the theme-select feature. Checks:
#   - lib/features/theme_select/ exists;
#   - the step's widget test file exists;
#   - the golden PNG and the test bootstrap exist (SA-UI-5);
#   - no skipped tests under test/features;
#   - every WID-TS ID in the contract is declared as test('<ID>...'
#     or testWidgets('<ID>...' in a *_test.dart under
#     test/features/theme_select/ (unit + widget files together).
if [ "$STEP" = "S1-03" ]; then
  s_dir="test/features/theme_select"
  s_test="$s_dir/theme_select_test.dart"
  if [ ! -d lib/features/theme_select ]; then
    echo "FAIL: lib/features/theme_select/ does not exist"
    exit 1
  fi
  if [ ! -f "$s_test" ]; then
    echo "FAIL: $s_test does not exist"
    exit 1
  fi
  if [ ! -f test/goldens/theme_select.png ]; then
    echo "FAIL: test/goldens/theme_select.png does not exist"
    exit 1
  fi
  if [ ! -f test/flutter_test_config.dart ]; then
    echo "FAIL: test/flutter_test_config.dart does not exist"
    exit 1
  fi
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/features | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/features || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/features:"
    echo "$skip_hits"
    exit 1
  fi
  s_ids=$(grep -oE "WID-TS-[0-9]+" "$contract" | sort -u)
  if [ -z "$s_ids" ]; then
    echo "FAIL: no WID-TS test IDs found in $contract"
    exit 1
  fi
  # Join lines ending in test( / testWidgets( onto the next line
  # (dart format wraps long names), mirroring the S1-02 block.
  s_joined=$(mktemp)
  for f in "$s_dir"/*_test.dart; do
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$f" >> "$s_joined"
  done
  for id in $s_ids; do
    if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$s_joined"; then
      echo "FAIL: contract test ID $id has no test() declaration under $s_dir"
      rm -f "$s_joined"
      exit 1
    fi
  done
  rm -f "$s_joined"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S1-04 branch (contract S1-04 §11): same shape as
# S1-01..03, for the jigsaw play feature. Three test
# ID families live in three different places:
#   - WID-JP widget IDs in test/features/jigsaw_play/;
#   - IT-J integration IDs in integration_test/
#     (checked as declarations only — running them is
#     the CI android-it gate, contract S1-04 §11);
#   - the step's new ENG-J ID in
#     test/engine/jigsaw/board_test.dart.
# Checks:
#   - lib/features/jigsaw_play/ and lib/app.dart exist;
#   - both integration files and the widget test file
#     exist;
#   - no skipped tests under test/features or
#     integration_test;
#   - every WID-JP / IT-J / ENG-J ID in the contract
#     is declared as test('<ID>...' or
#     testWidgets('<ID>...' in its family's files.
if [ "$STEP" = "S1-04" ]; then
  w_dir="test/features/jigsaw_play"
  w_test="$w_dir/jigsaw_play_test.dart"
  i_dir="integration_test"
  i_files="$i_dir/jigsaw_snap_test.dart $i_dir/completion_event_test.dart"
  e_test="test/engine/jigsaw/board_test.dart"
  if [ ! -d lib/features/jigsaw_play ]; then
    echo "FAIL: lib/features/jigsaw_play/ does not exist"
    exit 1
  fi
  if [ ! -f lib/app.dart ]; then
    echo "FAIL: lib/app.dart does not exist"
    exit 1
  fi
  if [ ! -f "$w_test" ]; then
    echo "FAIL: $w_test does not exist"
    exit 1
  fi
  for i_file in $i_files; do
    if [ ! -f "$i_file" ]; then
      echo "FAIL: $i_file does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/features "$i_dir" | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/features "$i_dir" || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/features or $i_dir:"
    echo "$skip_hits"
    exit 1
  fi
  # check_family greps the contract for one ID prefix
  # and requires every such ID to be declared in the
  # family's files, joining lines that end in test( /
  # testWidgets( onto the next line first (dart format
  # wraps long names), mirroring S1-02/S1-03.
  check_family() {
    local prefix="$1" label="$2"; shift 2
    local ids joined id
    ids=$(grep -oE "${prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$ids" ]; then
      echo "FAIL: no $prefix test IDs found in $contract"
      exit 1
    fi
    joined=$(mktemp)
    for f in "$@"; do
      awk '
        {
          if (hold != "") { $0 = hold $0; hold = "" }
          if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
          print
        }
        END { if (hold != "") print hold }' "$f" >> "$joined"
    done
    for id in $ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$joined"; then
        echo "FAIL: contract test ID $id has no test() declaration in $label"
        rm -f "$joined"
        exit 1
      fi
    done
    rm -f "$joined"
  }
  check_family "WID-JP" "$w_dir" "$w_dir"/*_test.dart
  check_family "IT-J" "$i_dir" "$i_dir"/*_test.dart
  check_family "ENG-J" "$e_test" "$e_test"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S1-05 branch (contract S1-05 §9, SA-S5-8): same shape
# as S1-01..04, for the completion feature. Checks:
#   - test/features/completion/ exists;
#   - the completion widget test, the app-shell flow
#     test, the completion screen lib file and the
#     Maestro flow all exist;
#   - no skipped tests under test/features/completion
#     or test/features/app_shell;
#   - every WID-CP ID in the contract is declared in
#     the completion test file and every INT-CS ID in
#     the app-shell flow test file.
if [ "$STEP" = "S1-05" ]; then
  c_dir="test/features/completion"
  c_test="$c_dir/completion_screen_test.dart"
  a_dir="test/features/app_shell"
  a_test="$a_dir/completion_flow_test.dart"
  if [ ! -d "$c_dir" ]; then
    echo "FAIL: $c_dir/ does not exist"
    exit 1
  fi
  if [ ! -f "$c_test" ]; then
    echo "FAIL: $c_test does not exist"
    exit 1
  fi
  if [ ! -f "$a_test" ]; then
    echo "FAIL: $a_test does not exist"
    exit 1
  fi
  if [ ! -f lib/features/completion/completion_screen.dart ]; then
    echo "FAIL: lib/features/completion/completion_screen.dart does not exist"
    exit 1
  fi
  if [ ! -f .maestro/persistence_restart.yaml ]; then
    echo "FAIL: .maestro/persistence_restart.yaml does not exist"
    exit 1
  fi
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" "$c_dir" "$a_dir" | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" "$c_dir" "$a_dir" || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under $c_dir or $a_dir:"
    echo "$skip_hits"
    exit 1
  fi
  # check_ids greps the contract for one ID prefix and
  # requires every such ID to be declared in the given
  # file, joining lines that end in test( / testWidgets(
  # onto the next line first (dart format wraps long
  # names), mirroring the S1-04 block.
  check_ids() {
    local prefix="$1" file="$2"
    local ids joined id
    ids=$(grep -oE "${prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$ids" ]; then
      echo "FAIL: no $prefix test IDs found in $contract"
      exit 1
    fi
    joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$file" > "$joined"
    for id in $ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$joined"; then
        echo "FAIL: contract test ID $id has no test() declaration in $file"
        rm -f "$joined"
        exit 1
      fi
    done
    rm -f "$joined"
  }
  check_ids "WID-CP" "$c_test"
  check_ids "INT-CS" "$a_test"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S1-06 branch (contract S1-06 §7, SA-S6-6): same
# shape as S1-01..05, for performance + text
# scaling. Checks:
#   - the perf test, the perf driver and the
#     text-scale test all exist;
#   - no skipped tests in the text-scale directory
#     or the perf test;
#   - every PERF ID in the contract is declared in
#     integration_test/perf_test.dart and every
#     WID-FS ID in the text-scale test (declarations
#     only for PERF — running it is the CI
#     android-it gate, contract S1-04 Đ11).
if [ "$STEP" = "S1-06" ]; then
  p_test="integration_test/perf_test.dart"
  p_driver="test_driver/perf_driver.dart"
  f_dir="test/features/text_scale"
  f_test="$f_dir/text_scale_test.dart"
  if [ ! -f "$p_test" ]; then
    echo "FAIL: $p_test does not exist"
    exit 1
  fi
  if [ ! -f "$p_driver" ]; then
    echo "FAIL: $p_driver does not exist"
    exit 1
  fi
  if [ ! -f "$f_test" ]; then
    echo "FAIL: $f_test does not exist"
    exit 1
  fi
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" "$f_dir" "$p_test" | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" "$f_dir" "$p_test" || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under $f_dir or in $p_test:"
    echo "$skip_hits"
    exit 1
  fi
  # check_ids mirrors the S1-05 block: grep the
  # contract for one ID prefix and require every
  # such ID to be declared in the given file,
  # joining lines that end in test( / testWidgets(
  # onto the next line first (dart format wraps
  # long names).
  check_ids() {
    local prefix="$1" file="$2"
    local ids joined id
    ids=$(grep -oE "${prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$ids" ]; then
      echo "FAIL: no $prefix test IDs found in $contract"
      exit 1
    fi
    joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$file" > "$joined"
    for id in $ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$joined"; then
        echo "FAIL: contract test ID $id has no test() declaration in $file"
        rm -f "$joined"
        exit 1
      fi
    done
    rm -f "$joined"
  }
  check_ids "PERF" "$p_test"
  check_ids "WID-FS" "$f_test"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S2-01 branch (contract S2-01 §9, SA-WP-8): same
# shape as S1-05/S1-06, for the word play screen.
# Checks:
#   - both new lib screens exist;
#   - the widget test, the app-shell flow test and
#     the loader word test exist;
#   - the golden PNG exists (SA-WP-8; the PNG
#     travels via the GitHub web UI, S1-03
#     precedent);
#   - no skipped tests under test/features/word_play,
#     test/features/app_shell or test/data;
#   - every WID-WP ID in the contract is declared
#     in the widget test, every INT-WP ID in the
#     flow test and every UNIT-AW ID in the loader
#     word test.
if [ "$STEP" = "S2-01" ]; then
  w_dir="test/features/word_play"
  w_test="$w_dir/word_play_test.dart"
  a_test="test/features/app_shell/word_completion_flow_test.dart"
  l_test="test/data/asset_loader_word_test.dart"
  if [ ! -f lib/features/word_play/word_play_screen.dart ]; then
    echo "FAIL: lib/features/word_play/word_play_screen.dart does not exist"
    exit 1
  fi
  if [ ! -f lib/features/mode_select/mode_select_screen.dart ]; then
    echo "FAIL: lib/features/mode_select/mode_select_screen.dart does not exist"
    exit 1
  fi
  if [ ! -f "$w_test" ]; then
    echo "FAIL: $w_test does not exist"
    exit 1
  fi
  if [ ! -f "$a_test" ]; then
    echo "FAIL: $a_test does not exist"
    exit 1
  fi
  if [ ! -f "$l_test" ]; then
    echo "FAIL: $l_test does not exist"
    exit 1
  fi
  if [ ! -f test/goldens/word_play.png ]; then
    echo "FAIL: test/goldens/word_play.png does not exist"
    exit 1
  fi
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" "$w_dir" test/features/app_shell test/data | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" "$w_dir" test/features/app_shell test/data || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under $w_dir, test/features/app_shell or test/data:"
    echo "$skip_hits"
    exit 1
  fi
  # check_ids mirrors the S1-05/S1-06 blocks: grep
  # the contract for one ID prefix and require
  # every such ID to be declared in the given
  # file, joining lines that end in test( /
  # testWidgets( onto the next line first (dart
  # format wraps long names).
  check_ids() {
    local prefix="$1" file="$2"
    local ids joined id
    ids=$(grep -oE "${prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$ids" ]; then
      echo "FAIL: no $prefix test IDs found in $contract"
      exit 1
    fi
    joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$file" > "$joined"
    for id in $ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$joined"; then
        echo "FAIL: contract test ID $id has no test() declaration in $file"
        rm -f "$joined"
        exit 1
      fi
    done
    rm -f "$joined"
  }
  check_ids "WID-WP" "$w_test"
  check_ids "INT-WP" "$a_test"
  check_ids "UNIT-AW" "$l_test"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S2-02 branch (contract S2-02 §10, SA-J2-9): same
# shape as the S2-01 block, for tap-to-place on the
# jigsaw play screen. Checks:
#   - both lib files of the play screen exist (they
#     are edited in place — SA-J2-8);
#   - the widget test file and the new integration
#     test file exist;
#   - no skipped tests under test/features/jigsaw_play
#     or in the new integration test file;
#   - every WID-JP ID in the contract is declared in
#     the widget test and every IT-J ID in the
#     contract is declared in the tap-place
#     integration test.
if [ "$STEP" = "S2-02" ]; then
  j_dir="test/features/jigsaw_play"
  j_test="$j_dir/jigsaw_play_test.dart"
  t_test="integration_test/jigsaw_tap_place_test.dart"
  if [ ! -f lib/features/jigsaw_play/jigsaw_play_screen.dart ]; then
    echo "FAIL: lib/features/jigsaw_play/jigsaw_play_screen.dart does not exist"
    exit 1
  fi
  if [ ! -f lib/features/jigsaw_play/jigsaw_board_painter.dart ]; then
    echo "FAIL: lib/features/jigsaw_play/jigsaw_board_painter.dart does not exist"
    exit 1
  fi
  if [ ! -f "$j_test" ]; then
    echo "FAIL: $j_test does not exist"
    exit 1
  fi
  if [ ! -f "$t_test" ]; then
    echo "FAIL: $t_test does not exist"
    exit 1
  fi
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" "$j_dir" "$t_test" | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" "$j_dir" "$t_test" || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under $j_dir or in $t_test:"
    echo "$skip_hits"
    exit 1
  fi
  # check_ids mirrors the S2-01 block: grep the
  # contract for one ID prefix and require every
  # such ID to be declared in the given file,
  # joining lines that end in test( / testWidgets(
  # onto the next line first (dart format wraps
  # long names).
  check_ids() {
    local prefix="$1" file="$2"
    local ids joined id
    ids=$(grep -oE "${prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$ids" ]; then
      echo "FAIL: no $prefix test IDs found in $contract"
      exit 1
    fi
    joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$file" > "$joined"
    for id in $ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$joined"; then
        echo "FAIL: contract test ID $id has no test() declaration in $file"
        rm -f "$joined"
        exit 1
      fi
    done
    rm -f "$joined"
  }
  check_ids "WID-JP" "$j_test"
  check_ids "IT-J" "$t_test"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S2-03 branch (contract S2-03 §7, SA-J3-6): same
# shape as the S2-02 block, for grid sizes 4x4/6x6.
# Checks:
#   - both lib files exist (mode select is edited
#     in place and app.dart gains the grid-size
#     wiring — SA-J3-1);
#   - the three test files exist;
#   - no skipped tests under test/features/jigsaw_play,
#     test/features/word_play or in the perf test;
#   - every WID-JP ID in the contract is declared in
#     the jigsaw widget test, every WID-WP ID in the
#     word play test (WID-WP-12 lives there with the
#     other mode-select cases, contract §9) and
#     every PERF ID in the perf test (declarations
#     only for PERF — running it is the CI
#     android-it gate).
if [ "$STEP" = "S2-03" ]; then
  j_test="test/features/jigsaw_play/jigsaw_play_test.dart"
  w_test="test/features/word_play/word_play_test.dart"
  p_test="integration_test/perf_test.dart"
  if [ ! -f lib/features/mode_select/mode_select_screen.dart ]; then
    echo "FAIL: lib/features/mode_select/mode_select_screen.dart does not exist"
    exit 1
  fi
  if [ ! -f lib/app.dart ]; then
    echo "FAIL: lib/app.dart does not exist"
    exit 1
  fi
  if [ ! -f "$j_test" ]; then
    echo "FAIL: $j_test does not exist"
    exit 1
  fi
  if [ ! -f "$w_test" ]; then
    echo "FAIL: $w_test does not exist"
    exit 1
  fi
  if [ ! -f "$p_test" ]; then
    echo "FAIL: $p_test does not exist"
    exit 1
  fi
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/features/jigsaw_play test/features/word_play "$p_test" | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/features/jigsaw_play test/features/word_play "$p_test" || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/features/jigsaw_play, test/features/word_play or in $p_test:"
    echo "$skip_hits"
    exit 1
  fi
  # check_ids mirrors the S2-02 block: grep the
  # contract for one ID prefix and require every
  # such ID to be declared in the given file,
  # joining lines that end in test( / testWidgets(
  # onto the next line first (dart format wraps
  # long names).
  check_ids() {
    local prefix="$1" file="$2"
    local ids joined id
    ids=$(grep -oE "${prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$ids" ]; then
      echo "FAIL: no $prefix test IDs found in $contract"
      exit 1
    fi
    joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$file" > "$joined"
    for id in $ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$joined"; then
        echo "FAIL: contract test ID $id has no test() declaration in $file"
        rm -f "$joined"
        exit 1
      fi
    done
    rm -f "$joined"
  }
  check_ids "WID-JP" "$j_test"
  check_ids "WID-WP" "$w_test"
  check_ids "PERF" "$p_test"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S2-04 branch (contract S2-04 §7, SA-J4-7): same
# shape as the S2-03 block, for Semantics + screen
# reader support. Checks:
#   - both lib files exist (the two play screens
#     are edited in place — SA-J4-1/4);
#   - the four test files exist;
#   - no skipped tests under the four test
#     directories;
#   - every WID-JP ID in the contract is declared
#     in the jigsaw widget test, every WID-WP ID
#     in the word play test, every WID-TS ID in
#     the theme select test and every WID-CP ID
#     in the completion test (guideline cases live
#     in each screen's own file, SA-J4-7).
if [ "$STEP" = "S2-04" ]; then
  j_test="test/features/jigsaw_play/jigsaw_play_test.dart"
  w_test="test/features/word_play/word_play_test.dart"
  t_test="test/features/theme_select/theme_select_test.dart"
  c_test="test/features/completion/completion_screen_test.dart"
  if [ ! -f lib/features/jigsaw_play/jigsaw_play_screen.dart ]; then
    echo "FAIL: lib/features/jigsaw_play/jigsaw_play_screen.dart does not exist"
    exit 1
  fi
  if [ ! -f lib/features/word_play/word_play_screen.dart ]; then
    echo "FAIL: lib/features/word_play/word_play_screen.dart does not exist"
    exit 1
  fi
  for s_file in "$j_test" "$w_test" "$t_test" "$c_test"; do
    if [ ! -f "$s_file" ]; then
      echo "FAIL: $s_file does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/features/jigsaw_play test/features/word_play test/features/theme_select test/features/completion | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/features/jigsaw_play test/features/word_play test/features/theme_select test/features/completion || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under the S2-04 test directories:"
    echo "$skip_hits"
    exit 1
  fi
  # check_ids mirrors the S2-03 block: grep the
  # contract for one ID prefix and require every
  # such ID to be declared in the given file,
  # joining lines that end in test( / testWidgets(
  # onto the next line first (dart format wraps
  # long names).
  check_ids() {
    local prefix="$1" file="$2"
    local ids joined id
    ids=$(grep -oE "${prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$ids" ]; then
      echo "FAIL: no $prefix test IDs found in $contract"
      exit 1
    fi
    joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$file" > "$joined"
    for id in $ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$joined"; then
        echo "FAIL: contract test ID $id has no test() declaration in $file"
        rm -f "$joined"
        exit 1
      fi
    done
    rm -f "$joined"
  }
  check_ids "WID-JP" "$j_test"
  check_ids "WID-WP" "$w_test"
  check_ids "WID-TS" "$t_test"
  check_ids "WID-CP" "$c_test"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-01 branch (contract S3-01 §7, SA-ENT-6): same
# shape as the S1-01 block, for the entitlement
# service layer. Checks:
#   - both lib files, the test file and the Fake
#     helper exist;
#   - no skipped tests under test/services or
#     test/helpers;
#   - every UNIT-ENT ID in the contract is declared
#     as test('<ID>...' in the step's test file.
if [ "$STEP" = "S3-01" ]; then
  s_test="test/services/entitlement_service_test.dart"
  s_fake="test/helpers/fake_entitlement.dart"
  s_libs="lib/services/entitlement_service.dart lib/services/accessible_puzzles.dart"
  if [ ! -f "$s_test" ]; then
    echo "FAIL: $s_test does not exist"
    exit 1
  fi
  if [ ! -f "$s_fake" ]; then
    echo "FAIL: $s_fake does not exist"
    exit 1
  fi
  for s_lib in $s_libs; do
    if [ ! -f "$s_lib" ]; then
      echo "FAIL: $s_lib does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/services test/helpers | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/services test/helpers || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/services or test/helpers:"
    echo "$skip_hits"
    exit 1
  fi
  s_ids=$(grep -oE "UNIT-ENT-[0-9]+" "$contract" | sort -u)
  if [ -z "$s_ids" ]; then
    echo "FAIL: no UNIT-ENT test IDs found in $contract"
    exit 1
  fi
  # dart format wraps long test names: a line ending in test( is
  # joined onto the next line before matching, mirroring the
  # S1-02 block.
  s_joined=$(mktemp)
  awk '
    {
      if (hold != "") { $0 = hold $0; hold = "" }
      if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
      print
    }
    END { if (hold != "") print hold }' "$s_test" > "$s_joined"
  for id in $s_ids; do
    if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" "$s_joined"; then
      echo "FAIL: contract test ID $id has no test() declaration in $s_test"
      rm -f "$s_joined"
      exit 1
    fi
  done
  rm -f "$s_joined"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-02 branch (contract S3-02 §12, SA-ST-11): store
# screen stack. Checks:
#   - every lib/test/helper/flow file in the
#     contract tree exists;
#   - no skipped tests under the step's test dirs;
#   - every WID-ST / UNIT-ST / UNIT-DFS ID in the
#     contract is declared in its own test file;
#   - no hardcoded price in lib, no deprecated
#     purchase call in lib;
#   - config API key empty or goog_-prefixed, no
#     secret-key marker in lib or config;
#   - the four D6 static gates for the debug fake
#     store entry point.
if [ "$STEP" = "S3-02" ]; then
  st_files="lib/services/store_service.dart lib/services/revenuecat_store_service.dart lib/services/store_config.dart lib/services/debug_fake_store.dart lib/main_fake_store.dart lib/features/store/store_screen.dart test/features/store/store_screen_test.dart test/services/store_service_test.dart test/services/debug_fake_store_test.dart test/helpers/fake_store.dart .maestro/store_fake_purchase.yaml"
  for st_f in $st_files; do
    if [ ! -f "$st_f" ]; then
      echo "FAIL: $st_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/features/store test/services test/helpers | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/features/store test/services test/helpers || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/features/store, test/services or test/helpers:"
    echo "$skip_hits"
    exit 1
  fi
  check_ids_in() {
    st_prefix="$1"
    st_file="$2"
    st_ids=$(grep -oE "${st_prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$st_ids" ]; then
      echo "FAIL: no ${st_prefix} test IDs found in $contract"
      exit 1
    fi
    st_joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$st_file" > "$st_joined"
    for st_id in $st_ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${st_id}([^0-9]|$)" "$st_joined"; then
        echo "FAIL: contract test ID $st_id has no test() declaration in $st_file"
        rm -f "$st_joined"
        exit 1
      fi
    done
    rm -f "$st_joined"
  }
  check_ids_in "WID-ST" "test/features/store/store_screen_test.dart"
  check_ids_in "UNIT-ST" "test/services/store_service_test.dart"
  check_ids_in "UNIT-DFS" "test/services/debug_fake_store_test.dart"
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  if grep -rn 'purchasePackage(' lib/; then
    echo "FAIL: deprecated purchasePackage call found in lib/"
    exit 1
  fi
  st_key=$(python3 -c "import json; print(json.load(open('config/game_config.json')).get('revenueCatApiKeyAndroid',''))")
  case "$st_key" in
    ""|goog_*) ;;
    *) echo "FAIL: revenueCatApiKeyAndroid must be empty or start with goog_"; exit 1 ;;
  esac
  if grep -rn "[\"']sk_" lib/ config/; then
    echo "FAIL: secret key marker found in lib/ or config/"
    exit 1
  fi
  st_refs=$(grep -rln "debug_fake_store" lib/ | grep -v -e "lib/main_fake_store.dart" -e "lib/services/debug_fake_store.dart" || true)
  if [ -n "$st_refs" ]; then
    echo "FAIL: debug_fake_store referenced outside its entry point:"
    echo "$st_refs"
    exit 1
  fi
  st_refs=$(grep -rln "main_fake_store" lib/ | grep -v "lib/main_fake_store.dart" || true)
  if [ -n "$st_refs" ]; then
    echo "FAIL: main_fake_store mentioned outside its own file:"
    echo "$st_refs"
    exit 1
  fi
  st_refs=$(grep -rln "FAKE STORE" lib/ | grep -v "lib/services/debug_fake_store.dart" || true)
  if [ -n "$st_refs" ]; then
    echo "FAIL: FAKE STORE sentinel found outside debug_fake_store.dart:"
    echo "$st_refs"
    exit 1
  fi
  if ! grep -q "if (!kDebugMode)" lib/main_fake_store.dart || ! grep -q "throw StateError" lib/main_fake_store.dart; then
    echo "FAIL: lib/main_fake_store.dart lacks the kDebugMode guard"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-03 branch (contract S3-03 §10, SA-SR-8): restore
# button on the store screen. Checks:
#   - the store screen, the step's test file and
#     both store goldens exist;
#   - no skipped tests under test/features/store;
#   - every WID-RS / GLD-RS ID in the contract is
#     declared in store_restore_test.dart;
#   - no hardcoded price in lib (S3 done criteria).
if [ "$STEP" = "S3-03" ]; then
  sr_files="lib/features/store/store_screen.dart test/features/store/store_restore_test.dart test/goldens/store.png test/goldens/store_owned.png"
  for sr_f in $sr_files; do
    if [ ! -f "$sr_f" ]; then
      echo "FAIL: $sr_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/features/store | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/features/store || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/features/store:"
    echo "$skip_hits"
    exit 1
  fi
  sr_joined=$(mktemp)
  awk '
    {
      if (hold != "") { $0 = hold $0; hold = "" }
      if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
      print
    }
    END { if (hold != "") print hold }' "test/features/store/store_restore_test.dart" > "$sr_joined"
  for sr_prefix in WID-RS GLD-RS; do
    sr_ids=$(grep -oE "${sr_prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$sr_ids" ]; then
      echo "FAIL: no ${sr_prefix} test IDs found in $contract"
      rm -f "$sr_joined"
      exit 1
    fi
    for sr_id in $sr_ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${sr_id}([^0-9]|$)" "$sr_joined"; then
        echo "FAIL: contract test ID $sr_id has no test() declaration in test/features/store/store_restore_test.dart"
        rm -f "$sr_joined"
        exit 1
      fi
    done
  done
  rm -f "$sr_joined"
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-04 branch (contract S3-04 §11, SA-PS-10): puzzle
# select flow + the 75% gate wired into the UI. Checks:
#   - every lib/test/golden file of the step exists;
#   - no skipped tests under the step's test dirs;
#   - every UNIT-CFG / UNIT-PS / WID-PS / GLD-PS /
#     INT-UL ID in the contract is declared in its
#     own test file;
#   - ModeSelectScreen( is constructed only in
#     lib/app.dart (the single-guard pre-check of
#     verdict D2);
#   - no 0.75 literal remains in theme_progress.dart
#     (the threshold comes from config);
#   - no hardcoded price in lib (S3 done criteria).
if [ "$STEP" = "S3-04" ]; then
  # ALBUM-1 (PR #212) replaced PuzzleSelectScreen
  # with the gallery wall: puzzle_select_test.dart
  # and its two goldens are gone (case
  # classification in harness/ALBUM-1-test-case-
  # classification.md); the wall cases the verdict
  # of review round 1 (issue #2, 8120412121) pins
  # here are ALB-T1-10/13/17.
  ps_files="lib/services/game_config.dart lib/features/puzzle_select/puzzle_progress.dart lib/features/theme_select/theme_progress.dart lib/features/mode_select/mode_select_screen.dart lib/app.dart test/services/game_config_test.dart test/features/puzzle_select/puzzle_view_model_test.dart test/features/app_shell/unlock_flow_test.dart test/features/gallery_wall/gallery_wall_test.dart"
  for ps_f in $ps_files; do
    if [ ! -f "$ps_f" ]; then
      echo "FAIL: $ps_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/services test/features/puzzle_select test/features/app_shell | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/services test/features/puzzle_select test/features/app_shell || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/services, test/features/puzzle_select or test/features/app_shell:"
    echo "$skip_hits"
    exit 1
  fi
  check_ids_in() {
    ps_prefix="$1"
    ps_file="$2"
    ps_ids=$(grep -oE "${ps_prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$ps_ids" ]; then
      echo "FAIL: no ${ps_prefix} test IDs found in $contract"
      exit 1
    fi
    ps_joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$ps_file" > "$ps_joined"
    for ps_id in $ps_ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${ps_id}([^0-9]|$)" "$ps_joined"; then
        echo "FAIL: contract test ID $ps_id has no test() declaration in $ps_file"
        rm -f "$ps_joined"
        exit 1
      fi
    done
    rm -f "$ps_joined"
  }
  check_ids_in "UNIT-CFG" "test/services/game_config_test.dart"
  check_ids_in "UNIT-PS" "test/features/puzzle_select/puzzle_view_model_test.dart"
  ps_joined=$(mktemp)
  for ps_jf in test/features/gallery_wall/gallery_wall_test.dart; do
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$ps_jf" >> "$ps_joined"
  done
  ps_declared=$(grep -ohE "(test|testWidgets)\([[:space:]]*['\"]ALB-T1-[0-9/]+" "$ps_joined" | sed -E "s/.*['\"]//" | awk -F/ '{ print $1; for (i = 2; i <= NF; i++) print "ALB-T1-" $i }' | sort -u)
  rm -f "$ps_joined"
  for ps_alb in ALB-T1-10 ALB-T1-13 ALB-T1-17; do
    if ! printf '%s\n' "$ps_declared" | grep -qx "$ps_alb"; then
      echo "FAIL: $ps_alb (the ALBUM-1 replacement for the WID-PS/GLD-PS wall cases) has no test() declaration in gallery_wall_test.dart"
      exit 1
    fi
  done
  check_ids_in "INT-UL" "test/features/app_shell/unlock_flow_test.dart"
  ps_modes=$(grep -rln "ModeSelectScreen(" lib/ | grep -v "lib/features/mode_select/mode_select_screen.dart" || true)
  if [ "$ps_modes" != "lib/app.dart" ]; then
    echo "FAIL: ModeSelectScreen( must be constructed only in lib/app.dart, found in:"
    echo "$ps_modes"
    exit 1
  fi
  if grep -n "0\.75" lib/features/theme_select/theme_progress.dart; then
    echo "FAIL: 0.75 literal remains in theme_progress.dart (threshold must come from config)"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-04a branch (contract S3-04a §8, SA-MP-7): the
# masterpiece flag (manifest + validator), the card
# pill/border and the ModeSelect largest-grid lock.
# Checks:
#   - every file of the step exists;
#   - no skipped tests under the step's test dirs;
#   - every UNIT-MP / WID-MP / GLD-MP / INT-MP ID in
#     the contract is declared in its test file
#     (WID-MP spans the card and mode-select files);
#   - ModeSelectScreen( is constructed only in
#     lib/app.dart (the S3-04 gate, kept);
#   - the validator and the schema carry the
#     masterpiece rule;
#   - no hardcoded price in lib (S3 done criteria).
if [ "$STEP" = "S3-04a" ]; then
  # ALBUM-1 (PR #212): masterpiece_card_test.dart
  # and the puzzle_select_masterpiece golden are
  # gone with the card they pinned; the wall's
  # masterpiece treatment is ALB-T1-05/06 (verdict
  # 8120412121 item 20). WID-MP-03/04/05 (the
  # mode-select half) stay pinned below.
  mp_files="lib/services/asset_loader.dart lib/features/mode_select/mode_select_screen.dart lib/app.dart content_pipeline/validate_manifest.py content_pipeline/manifest.schema.json content_pipeline/tests/test_validate_manifest.py test/services/masterpiece_asset_test.dart test/features/mode_select/masterpiece_mode_select_test.dart test/features/app_shell/masterpiece_flow_test.dart test/features/gallery_wall/gallery_wall_test.dart"
  for mp_f in $mp_files; do
    if [ ! -f "$mp_f" ]; then
      echo "FAIL: $mp_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/services test/features/puzzle_select test/features/mode_select test/features/app_shell | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/services test/features/puzzle_select test/features/mode_select test/features/app_shell || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under the S3-04a test dirs:"
    echo "$skip_hits"
    exit 1
  fi
  check_ids_in() {
    mp_prefix="$1"
    mp_file="$2"
    mp_ids=$(grep -oE "${mp_prefix}-[0-9]+" "$contract" | sort -u)
    if [ -z "$mp_ids" ]; then
      echo "FAIL: no ${mp_prefix} test IDs found in $contract"
      exit 1
    fi
    mp_joined=$(mktemp)
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$mp_file" > "$mp_joined"
    for mp_id in $mp_ids; do
      if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${mp_id}([^0-9]|$)" "$mp_joined"; then
        echo "FAIL: contract test ID $mp_id has no test() declaration in $mp_file"
        rm -f "$mp_joined"
        exit 1
      fi
    done
    rm -f "$mp_joined"
  }
  check_ids_in "UNIT-MP" "test/services/masterpiece_asset_test.dart"
  check_ids_in "INT-MP" "test/features/app_shell/masterpiece_flow_test.dart"
  # WID-MP-01/02 pinned the deleted card; their
  # subject (the masterpiece treatment on the
  # picking surface) is now ALB-T1-05/06 on the
  # wall. WID-MP-03/04/05 are the mode-select
  # half and stay pinned to their file.
  mp_joined=$(mktemp)
  for mp_jf in test/features/gallery_wall/gallery_wall_test.dart test/features/gallery_wall/gallery_wall_pixel_test.dart; do
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$mp_jf" >> "$mp_joined"
  done
  mp_declared=$(grep -ohE "(test|testWidgets)\([[:space:]]*['\"]ALB-T1-[0-9/]+" "$mp_joined" | sed -E "s/.*['\"]//" | awk -F/ '{ print $1; for (i = 2; i <= NF; i++) print "ALB-T1-" $i }' | sort -u)
  rm -f "$mp_joined"
  for mp_alb in ALB-T1-05 ALB-T1-06; do
    if ! printf '%s\n' "$mp_declared" | grep -qx "$mp_alb"; then
      echo "FAIL: $mp_alb (the ALBUM-1 replacement for WID-MP-01/02) has no test() declaration in the gallery wall test files"
      exit 1
    fi
  done
  mp_wid_ids="WID-MP-03 WID-MP-04 WID-MP-05"
  mp_wid_joined=$(mktemp)
  for mp_wid_file in test/features/mode_select/masterpiece_mode_select_test.dart; do
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$mp_wid_file" >> "$mp_wid_joined"
  done
  for mp_id in $mp_wid_ids; do
    if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${mp_id}([^0-9]|$)" "$mp_wid_joined"; then
      echo "FAIL: contract test ID $mp_id has no test() declaration in the masterpiece mode-select test file"
      rm -f "$mp_wid_joined"
      exit 1
    fi
  done
  rm -f "$mp_wid_joined"
  mp_modes=$(grep -rln "ModeSelectScreen(" lib/ | grep -v "lib/features/mode_select/mode_select_screen.dart" || true)
  if [ "$mp_modes" != "lib/app.dart" ]; then
    echo "FAIL: ModeSelectScreen( must be constructed only in lib/app.dart, found in:"
    echo "$mp_modes"
    exit 1
  fi
  if ! grep -q "masterpiece" content_pipeline/validate_manifest.py; then
    echo "FAIL: validate_manifest.py carries no masterpiece rule"
    exit 1
  fi
  if ! grep -q '"masterpiece"' content_pipeline/manifest.schema.json; then
    echo "FAIL: manifest.schema.json carries no masterpiece property"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-06 branch (contract S3-06 §7, SA-CI-6): the Level-1
# content integration — 4 themes x 25 records, 200 webp
# files pinned by content/packs/SHA256SUMS.
# Scope note (contract S3-06b §7): this block is pinned
# to the 4 themes of THIS step (animals, landscapes,
# space, maps). Landmarks is integrated by S3-06b and
# checked globally by the S3-06b block; the SHA256SUMS
# and manifest<->disk<->pubspec checks below only look
# at the 4 in-scope themes.
# Checks:
#   - every file of the step exists (incl.
#     CONTENT_PIPELINE.md — verdict 7402591140 item 2);
#   - no skipped tests in the step's test files (Dart
#     asset_loader_test.dart, Python
#     test_validate_manifest.py);
#   - SHA256SUMS matches the disk TWO WAYS within the
#     4 in-scope themes: exactly 200 in-scope lines, path
#     set == webp set under the 4 theme dirs, every path
#     in the pinned shape, sha256sum -c clean on the
#     in-scope lines (sha256sum -c alone catches neither
#     a missing nor an extra line);
#   - manifest <-> disk <-> pubspec two ways: every
#     record has play+thumb, no extra webp or pack dir,
#     every image dir declared in pubspec.yaml;
#   - each in-scope theme has exactly 25 level-1 records
#     and exactly one masterpiece flag at position 24;
#     the first manifest record is a1p1;
#   - the validator passes on the real manifest;
#   - the step's test IDs exist in the pinned forms
#     (def test_val_ss_0N / def test_val_mp_07 in the
#     Python suite, UNIT-AL-12 in the Dart suite);
#   - no hardcoded price in lib (S3 done criteria).
if [ "$STEP" = "S3-06" ]; then
  ci_files="harness/contracts/S3-06.md content/manifest.json content/packs/SHA256SUMS content_pipeline/validate_manifest.py content_pipeline/CONTENT_PIPELINE.md content_pipeline/tests/test_validate_manifest.py test/data/asset_loader_test.dart"
  for ci_f in $ci_files; do
    if [ ! -f "$ci_f" ]; then
      echo "FAIL: $ci_f does not exist"
      exit 1
    fi
  done
  ci_skip=$( { grep -nE "skip[[:space:]]*:" test/data/asset_loader_test.dart | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
               grep -nE "@Skip\(|markTestSkipped\(" test/data/asset_loader_test.dart || true
               grep -n "skip" content_pipeline/tests/test_validate_manifest.py || true; } )
  if [ -n "$ci_skip" ]; then
    echo "FAIL: skipped tests found in the S3-06 test files:"
    echo "$ci_skip"
    exit 1
  fi
  for ci_id in test_val_ss_01 test_val_ss_02 test_val_ss_03 test_val_ss_04 test_val_ss_05 test_val_mp_07; do
    if ! grep -qE "^[[:space:]]*def ${ci_id}([^0-9]|$)" content_pipeline/tests/test_validate_manifest.py; then
      echo "FAIL: Python test def $ci_id missing in content_pipeline/tests/test_validate_manifest.py"
      exit 1
    fi
  done
  if ! grep -q "UNIT-AL-12" test/data/asset_loader_test.dart; then
    echo "FAIL: UNIT-AL-12 missing in test/data/asset_loader_test.dart"
    exit 1
  fi
  ci_sums_tmp=$(mktemp)
  grep -E "^[0-9a-f]{64}  content/packs/(animals|landscapes|space|maps)/" content/packs/SHA256SUMS > "$ci_sums_tmp" || true
  if ! sha256sum -c "$ci_sums_tmp" > /dev/null 2>&1; then
    rm -f "$ci_sums_tmp"
    echo "FAIL: sha256sum -c on the S3-06-scoped SHA256SUMS lines does not verify"
    exit 1
  fi
  rm -f "$ci_sums_tmp"
  if ! python3 - <<'PYEOF'
import json, re, sys
from pathlib import Path

SCOPE = ("animals", "landscapes", "space", "maps")

def in_scope(path_str):
    parts = path_str.split("/")
    return len(parts) > 2 and parts[2] in SCOPE

fail = []
lines = [l for l in Path("content/packs/SHA256SUMS").read_text(encoding="utf-8").splitlines() if l.strip()]
sums_paths = []
shape = re.compile(r"^content/packs/[a-z]+/1/[^/]+/(play|thumb)\.webp$")
for l in lines:
    parts = l.split("  ", 1)
    if len(parts) != 2:
        fail.append(f"SHA256SUMS line not in sha256sum format: {l[:60]}")
        continue
    p = parts[1].strip()
    sums_paths.append(p)
    if not shape.match(p):
        fail.append(f"SHA256SUMS path has wrong shape: {p}")
scoped_paths = [p for p in sums_paths if in_scope(p)]
if len(scoped_paths) != 200:
    fail.append(f"SHA256SUMS has {len(scoped_paths)} in-scope lines, expected 200")
disk = sorted(str(p) for p in Path("content/packs").rglob("*.webp") if in_scope(str(p)))
if sorted(scoped_paths) != disk:
    fail.append("SHA256SUMS in-scope path set != in-scope webp set on disk")

records = json.loads(Path("content/manifest.json").read_text(encoding="utf-8"))
if not records or records[0].get("image_id") != "a1p1":
    fail.append("first manifest record is not a1p1")
pubspec = Path("pubspec.yaml").read_text(encoding="utf-8")
for theme in SCOPE:
    group = [r for r in records if r.get("theme") == theme and r.get("level") == 1]
    if len(group) != 25:
        fail.append(f"{theme} level 1 has {len(group)} records, expected 25")
        continue
    flagged = [i for i, r in enumerate(group) if r.get("masterpiece")]
    if flagged != [23]:
        fail.append(f"{theme} level 1 masterpiece flag not exactly at position 24: {flagged}")
for r in [r for r in records if r.get("theme") in SCOPE]:
    d = Path("content/packs") / r["theme"] / str(r["level"]) / r["image_id"]
    for kind in ("play.webp", "thumb.webp"):
        if not (d / kind).is_file():
            fail.append(f"missing {d}/{kind}")
    if f"content/packs/{r['theme']}/{r['level']}/{r['image_id']}/" not in pubspec:
        fail.append(f"pubspec.yaml does not declare {d}/")
manifest_dirs = {f"content/packs/{r['theme']}/{r['level']}/{r['image_id']}" for r in records if r.get("theme") in SCOPE}
disk_dirs = {str(p.parent) for p in Path("content/packs").rglob("*.webp") if in_scope(str(p))}
if disk_dirs != manifest_dirs:
    fail.append("in-scope pack dirs on disk != in-scope manifest records")
for f in fail:
    print("FAIL:", f)
sys.exit(1 if fail else 0)
PYEOF
  then
    echo "FAIL: S3-06 data cross-checks failed (see above)"
    exit 1
  fi
  ci_val=$(python3 content_pipeline/validate_manifest.py content/manifest.json 2>&1) || {
    echo "FAIL: validator does not pass on content/manifest.json:"
    echo "$ci_val"
    exit 1
  }
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-06b branch (contract S3-06b §7, SA-CI-6): the
# Landmarks Level-1 integration — the fifth and last
# Level-1 theme. Global checks over all 5 themes:
#   - every file of the step exists;
#   - no skipped tests in the step's test file;
#   - SHA256SUMS matches the disk TWO WAYS globally:
#     exactly 250 lines, path set == webp set under
#     content/packs, pinned path shape, sha256sum -c
#     clean;
#   - manifest <-> disk <-> pubspec two ways over all
#     5 themes; each theme has exactly 25 level-1
#     records and exactly one masterpiece flag at
#     position 24; 125 records in total; the first
#     manifest record is a1p1;
#   - REAL landmarks data: every landmarks record has
#     short_side_px >= 2048 (no exceptions) and a
#     text.en_word (contract §7(d); the synthetic side
#     is VAL-MP-08);
#   - the validator passes on the real manifest;
#   - the step's test ID exists (def test_val_mp_08);
#   - no hardcoded price in lib (S3 done criteria).
if [ "$STEP" = "S3-06b" ]; then
  ci_files="harness/contracts/S3-06b.md content/manifest.json content/packs/SHA256SUMS content_pipeline/tests/test_validate_manifest.py"
  for ci_f in $ci_files; do
    if [ ! -f "$ci_f" ]; then
      echo "FAIL: $ci_f does not exist"
      exit 1
    fi
  done
  ci_skip=$(grep -n "skip" content_pipeline/tests/test_validate_manifest.py || true)
  if [ -n "$ci_skip" ]; then
    echo "FAIL: skipped tests found in the S3-06b test file:"
    echo "$ci_skip"
    exit 1
  fi
  if ! grep -qE "^[[:space:]]*def test_val_mp_08([^0-9]|$)" content_pipeline/tests/test_validate_manifest.py; then
    echo "FAIL: Python test def test_val_mp_08 missing in content_pipeline/tests/test_validate_manifest.py"
    exit 1
  fi
  if ! sha256sum -c content/packs/SHA256SUMS > /dev/null 2>&1; then
    echo "FAIL: sha256sum -c content/packs/SHA256SUMS does not verify"
    exit 1
  fi
  if ! python3 - <<'PYEOF'
import json, re, sys
from pathlib import Path

fail = []
lines = [l for l in Path("content/packs/SHA256SUMS").read_text(encoding="utf-8").splitlines() if l.strip()]
if len(lines) != 250:
    fail.append(f"SHA256SUMS has {len(lines)} lines, expected 250")
sums_paths = []
shape = re.compile(r"^content/packs/[a-z]+/1/[^/]+/(play|thumb)\.webp$")
for l in lines:
    parts = l.split("  ", 1)
    if len(parts) != 2:
        fail.append(f"SHA256SUMS line not in sha256sum format: {l[:60]}")
        continue
    p = parts[1].strip()
    sums_paths.append(p)
    if not shape.match(p):
        fail.append(f"SHA256SUMS path has wrong shape: {p}")
disk = sorted(str(p) for p in Path("content/packs").rglob("*.webp"))
if sorted(sums_paths) != disk:
    fail.append("SHA256SUMS path set != webp set on disk")

records = json.loads(Path("content/manifest.json").read_text(encoding="utf-8"))
if len(records) != 125:
    fail.append(f"manifest has {len(records)} records, expected 125")
if not records or records[0].get("image_id") != "a1p1":
    fail.append("first manifest record is not a1p1")
pubspec = Path("pubspec.yaml").read_text(encoding="utf-8")
for theme in ("animals", "landscapes", "space", "maps", "landmarks"):
    group = [r for r in records if r.get("theme") == theme and r.get("level") == 1]
    if len(group) != 25:
        fail.append(f"{theme} level 1 has {len(group)} records, expected 25")
        continue
    flagged = [i for i, r in enumerate(group) if r.get("masterpiece")]
    if flagged != [23]:
        fail.append(f"{theme} level 1 masterpiece flag not exactly at position 24: {flagged}")
for r in records:
    d = Path("content/packs") / r["theme"] / str(r["level"]) / r["image_id"]
    for kind in ("play.webp", "thumb.webp"):
        if not (d / kind).is_file():
            fail.append(f"missing {d}/{kind}")
    if f"content/packs/{r['theme']}/{r['level']}/{r['image_id']}/" not in pubspec:
        fail.append(f"pubspec.yaml does not declare {d}/")
manifest_dirs = {f"content/packs/{r['theme']}/{r['level']}/{r['image_id']}" for r in records}
disk_dirs = {str(p.parent) for p in Path("content/packs").rglob("*.webp")}
if disk_dirs != manifest_dirs:
    fail.append("pack dirs on disk != manifest records")
for r in [r for r in records if r.get("theme") == "landmarks"]:
    if (r.get("image") or {}).get("short_side_px", 0) < 2048:
        fail.append(f"landmarks record {r.get('image_id')} short_side_px below 2048 (no exceptions allowed)")
    if not ((r.get("text") or {}).get("en_word") or "").strip():
        fail.append(f"landmarks record {r.get('image_id')} has no text.en_word")
for f in fail:
    print("FAIL:", f)
sys.exit(1 if fail else 0)
PYEOF
  then
    echo "FAIL: S3-06b data cross-checks failed (see above)"
    exit 1
  fi
  ci_val=$(python3 content_pipeline/validate_manifest.py content/manifest.json 2>&1) || {
    echo "FAIL: validator does not pass on content/manifest.json:"
    echo "$ci_val"
    exit 1
  }
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-07 branch (contract S3-07 §9, SA-CI): the swap
# of two placed pieces and the board -> tray
# unplace (the full-board stuck fix).
# Checks:
#   - every file of the step exists;
#   - no skipped tests in the step's test files;
#   - every test ID of the contract (§7-§8) is
#     declared in its test file;
#   - the engine carries the swap outcome and
#     the UnplacePiece command;
#   - the removed rejection API is gone from
#     lib/ entirely, comments included (Q2);
#   - no hardcoded price in lib (S3 criteria).
if [ "$STEP" = "S3-07" ]; then
  sw_files="harness/contracts/S3-07.md lib/engine/jigsaw/commands.dart lib/features/jigsaw_play/jigsaw_play_screen.dart test/engine/jigsaw/place_piece_test.dart test/engine/jigsaw/unplace_piece_test.dart test/features/jigsaw_play/jigsaw_play_test.dart integration_test/jigsaw_snap_test.dart"
  for sw_f in $sw_files; do
    if [ ! -f "$sw_f" ]; then
      echo "FAIL: $sw_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -nE "skip[[:space:]]*:" test/engine/jigsaw/place_piece_test.dart test/engine/jigsaw/unplace_piece_test.dart test/features/jigsaw_play/jigsaw_play_test.dart integration_test/jigsaw_snap_test.dart | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" test/engine/jigsaw/place_piece_test.dart test/engine/jigsaw/unplace_piece_test.dart test/features/jigsaw_play/jigsaw_play_test.dart integration_test/jigsaw_snap_test.dart || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the S3-07 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for sw_id in ENG-J-55 ENG-J-56 ENG-J-57 ENG-J-58 ENG-J-59; do
    if ! grep -q "$sw_id" test/engine/jigsaw/place_piece_test.dart; then
      echo "FAIL: $sw_id missing from place_piece_test.dart"
      exit 1
    fi
  done
  for sw_id in ENG-J-60 ENG-J-61 ENG-J-62 ENG-J-63; do
    if ! grep -q "$sw_id" test/engine/jigsaw/unplace_piece_test.dart; then
      echo "FAIL: $sw_id missing from unplace_piece_test.dart"
      exit 1
    fi
  done
  for sw_id in WID-JP-37 WID-JP-38 WID-JP-39 WID-JP-40 WID-JP-41; do
    if ! grep -q "$sw_id" test/features/jigsaw_play/jigsaw_play_test.dart; then
      echo "FAIL: $sw_id missing from jigsaw_play_test.dart"
      exit 1
    fi
  done
  for sw_id in IT-J-09 IT-J-10; do
    if ! grep -q "$sw_id" integration_test/jigsaw_snap_test.dart; then
      echo "FAIL: $sw_id missing from jigsaw_snap_test.dart"
      exit 1
    fi
  done
  if ! grep -q "swapped" lib/engine/jigsaw/commands.dart; then
    echo "FAIL: commands.dart carries no swap outcome"
    exit 1
  fi
  if ! grep -q "UnplacePiece" lib/engine/jigsaw/commands.dart; then
    echo "FAIL: commands.dart carries no UnplacePiece command"
    exit 1
  fi
  if grep -rn "rejectedOccupied" lib/; then
    echo "FAIL: rejectedOccupied still present in lib/"
    exit 1
  fi
  if grep -rn "occupantId" lib/; then
    echo "FAIL: occupantId still present in lib/"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-08 branch (contract S3-08 §9): the jigsaw piece
# silhouettes. Checks:
#   - every file of the step exists;
#   - no skipped tests in the step's three new test files;
#   - every UNIT-JS ID of the contract is declared in its
#     test file and every WID-JP ID in the new paint test;
#   - the seed derivation pins: piece_shape.dart carries
#     the FNV-1a offset basis and the xorshift step, and
#     contains neither "Random(" nor a ".hashCode" member
#     access (contract §9 — PieceShape's own hashCode is
#     declared via Object.hash and does not trip this);
#   - piece_path.dart declares the four pinned constants
#     and PiecePathCache;
#   - the painter clips to the silhouette, exposes the
#     §5.6 test window, uses kTrayShapeScale (never the
#     literal 1.4) and never uses saveLayer (§5.1);
#   - no hardcoded price in lib (standing S3 gate).
if [ "$STEP" = "S3-08" ]; then
  js_files="harness/contracts/S3-08.md lib/features/jigsaw_play/piece_shape.dart lib/features/jigsaw_play/piece_path.dart lib/features/jigsaw_play/jigsaw_board_painter.dart lib/features/jigsaw_play/jigsaw_play_screen.dart test/features/jigsaw_play/piece_shape_test.dart test/features/jigsaw_play/piece_path_test.dart test/features/jigsaw_play/jigsaw_shape_paint_test.dart"
  for js_f in $js_files; do
    if [ ! -f "$js_f" ]; then
      echo "FAIL: $js_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -nE "skip[[:space:]]*:" test/features/jigsaw_play/piece_shape_test.dart test/features/jigsaw_play/piece_path_test.dart test/features/jigsaw_play/jigsaw_shape_paint_test.dart | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" test/features/jigsaw_play/piece_shape_test.dart test/features/jigsaw_play/piece_path_test.dart test/features/jigsaw_play/jigsaw_shape_paint_test.dart || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the S3-08 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for js_id in UNIT-JS-01 UNIT-JS-02 UNIT-JS-03 UNIT-JS-04 UNIT-JS-05 UNIT-JS-06 UNIT-JS-13; do
    if ! grep -q "$js_id" test/features/jigsaw_play/piece_shape_test.dart; then
      echo "FAIL: $js_id missing from piece_shape_test.dart"
      exit 1
    fi
  done
  for js_id in UNIT-JS-07 UNIT-JS-08 UNIT-JS-09 UNIT-JS-10 UNIT-JS-11 UNIT-JS-12; do
    if ! grep -q "$js_id" test/features/jigsaw_play/piece_path_test.dart; then
      echo "FAIL: $js_id missing from piece_path_test.dart"
      exit 1
    fi
  done
  for js_id in WID-JP-42 WID-JP-43 WID-JP-44; do
    if ! grep -q "$js_id" test/features/jigsaw_play/jigsaw_shape_paint_test.dart; then
      echo "FAIL: $js_id missing from jigsaw_shape_paint_test.dart"
      exit 1
    fi
  done
  if ! grep -q "0x811C9DC5" lib/features/jigsaw_play/piece_shape.dart; then
    echo "FAIL: FNV-1a offset basis missing from piece_shape.dart"
    exit 1
  fi
  if ! grep -q "xorshift32" lib/features/jigsaw_play/piece_shape.dart; then
    echo "FAIL: xorshift32 missing from piece_shape.dart"
    exit 1
  fi
  if grep -q "Random(" lib/features/jigsaw_play/piece_shape.dart; then
    echo "FAIL: Random( used in piece_shape.dart (contract S3-08 §3.1)"
    exit 1
  fi
  if grep -q "\.hashCode" lib/features/jigsaw_play/piece_shape.dart; then
    echo "FAIL: .hashCode member access in piece_shape.dart (contract S3-08 §9)"
    exit 1
  fi
  for js_const in kTabDepth kTabHeadDiameter kTabNeckWidth kTrayShapeScale PiecePathCache; do
    if ! grep -q "$js_const" lib/features/jigsaw_play/piece_path.dart; then
      echo "FAIL: $js_const missing from piece_path.dart"
      exit 1
    fi
  done
  if ! grep -q "clipPath" lib/features/jigsaw_play/jigsaw_board_painter.dart; then
    echo "FAIL: painter does not clip to the silhouette"
    exit 1
  fi
  if ! grep -q "pieceShapes" lib/features/jigsaw_play/jigsaw_board_painter.dart; then
    echo "FAIL: painter window field pieceShapes missing (contract S3-08 §5.6)"
    exit 1
  fi
  if ! grep -q "shapeSeed" lib/features/jigsaw_play/jigsaw_board_painter.dart; then
    echo "FAIL: painter window field shapeSeed missing (contract S3-08 §5.6)"
    exit 1
  fi
  if ! grep -q "kTrayShapeScale" lib/features/jigsaw_play/jigsaw_board_painter.dart; then
    echo "FAIL: painter does not use kTrayShapeScale (contract S3-08 §9)"
    exit 1
  fi
  if grep -q "1\.4" lib/features/jigsaw_play/jigsaw_board_painter.dart; then
    echo "FAIL: literal 1.4 in the painter — use kTrayShapeScale (contract S3-08 §9)"
    exit 1
  fi
  if grep -q "saveLayer" lib/features/jigsaw_play/jigsaw_board_painter.dart; then
    echo "FAIL: saveLayer used in the painter (contract S3-08 §5.1)"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S3-09 branch (contract S3-09 §7): the shell
# navigation in-flight guard (S3-09b). Checks:
#   - the contract and the step's test file exist;
#   - every INT-NG ID of the contract is declared in
#     the test file;
#   - no skipped tests in the test file (the two-part
#     gate of verdict 7482653817 point 5a: "skip:"
#     allowing only "skip: false", plus "@Skip(" and
#     "markTestSkipped(");
#   - lib/app.dart carries the pinned _navInFlight
#     flag and the _PuzzleSelectSession class;
#   - harness/tests.lock carries the test file's line;
#   - no hardcoded price in lib (standing S3 gate).
if [ "$STEP" = "S3-09" ]; then
  ng_files="harness/contracts/S3-09.md test/features/app_shell/nav_guard_test.dart"
  for ng_f in $ng_files; do
    if [ ! -f "$ng_f" ]; then
      echo "FAIL: $ng_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -nE "skip[[:space:]]*:" test/features/app_shell/nav_guard_test.dart | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" test/features/app_shell/nav_guard_test.dart || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the S3-09 test file:"
    echo "$skip_hits"
    exit 1
  fi
  for ng_id in INT-NG-01 INT-NG-02 INT-NG-03 INT-NG-04 INT-NG-05 INT-NG-06; do
    if ! grep -q "$ng_id" test/features/app_shell/nav_guard_test.dart; then
      echo "FAIL: $ng_id missing from nav_guard_test.dart"
      exit 1
    fi
  done
  if ! grep -q "_navInFlight" lib/app.dart; then
    echo "FAIL: _navInFlight missing from lib/app.dart (contract S3-09 §3.1)"
    exit 1
  fi
  if ! grep -q "_PuzzleSelectSession" lib/app.dart; then
    echo "FAIL: _PuzzleSelectSession missing from lib/app.dart (contract S3-09 §3.2)"
    exit 1
  fi
  if ! grep -q "test/features/app_shell/nav_guard_test.dart" harness/tests.lock; then
    echo "FAIL: nav_guard_test.dart missing from harness/tests.lock"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S4-01 branch: SUPERSEDED by contract NO-ANALYTICS-1
# (Paul, 18/12/2026: the tracking layer is removed
# entirely). This branch asserts nothing about the
# removed feature; the live gate is the NO-ANALYTICS-1
# branch below, so there is never a second truth.
if [ "$STEP" = "S4-01" ]; then
  echo "check_e_step: S4-01 superseded by NO-ANALYTICS-1 (no asserts here; see that branch)"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S4-02 branch (contract S4-02 §10, SA-PP-8): the privacy
# documents plus the in-app bundled Privacy Policy.
# Checks:
#   - the 3 docs/privacy files, the privacy screen, the
#     theme select screen, app.dart, the bundled asset
#     copy and the step's test file all exist;
#   - no skipped tests under test/features/privacy;
#   - every WID-PP / GLD-PP ID in the contract is declared
#     in the step's test file;
#   - one source of truth: the bundled asset is
#     byte-identical to docs/privacy/privacy_policy.md,
#     pubspec.yaml declares the asset, and the screen
#     references the same asset path;
#   - the entry point: as amended by the MENU-1
#     erratum (§0.4(a)/§7.3), the policy URL string
#     stands exactly once in lib/ and onPrivacySelected
#     is gone from the theme select screen (the
#     bundled in-app screen itself is unchanged);
#   - data_safety.md (NO-ANALYTICS-1 section 2.3): the
#     2 Part B types, the deletion URL, Ads/Advertising
#     ID answers, the 3 removed permissions, and none
#     of the removed types/identifiers; the
#     MEASURED_SET_PENDING_CI marker FAILS the gate, so
#     an unmeasured permission table can never merge;
#   - privacy_policy.md carries the 14 Part A headings,
#     no [INSERT placeholder, no removed-SDK name;
#   - the iOS draft carries NSPrivacyTracking and
#     Purchase History and none of the removed types;
#   - no hardcoded price in lib (S3 done criteria, kept
#     for S4).
if [ "$STEP" = "S4-02" ]; then
  pp_files="docs/privacy/privacy_policy.md docs/privacy/data_safety.md docs/privacy/ios_privacy_manifest.md lib/features/privacy/privacy_policy_screen.dart lib/features/home/home_screen.dart lib/features/gallery_wall/gallery_wall_screen.dart lib/app.dart assets/privacy/privacy_policy.md test/features/privacy/privacy_policy_test.dart"
  for pp_f in $pp_files; do
    if [ ! -f "$pp_f" ]; then
      echo "FAIL: $pp_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/features/privacy | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/features/privacy || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found under test/features/privacy:"
    echo "$skip_hits"
    exit 1
  fi
  pp_test="test/features/privacy/privacy_policy_test.dart"
  pp_joined=$(mktemp)
  awk '
    {
      if (hold != "") { $0 = hold $0; hold = "" }
      if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
      print
    }
    END { if (hold != "") print hold }' "$pp_test" > "$pp_joined"
  pp_ids=$(grep -oE "(WID-PP|GLD-PP)-[0-9]+" "$contract" | sort -u)
  if [ -z "$pp_ids" ]; then
    echo "FAIL: no WID-PP/GLD-PP test IDs found in $contract"
    rm -f "$pp_joined"
    exit 1
  fi
  for pp_id in $pp_ids; do
    if ! grep -qE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${pp_id}([^0-9]|$)" "$pp_joined"; then
      echo "FAIL: contract test ID $pp_id has no test() declaration in $pp_test"
      rm -f "$pp_joined"
      exit 1
    fi
  done
  rm -f "$pp_joined"
  if ! cmp -s assets/privacy/privacy_policy.md docs/privacy/privacy_policy.md; then
    echo "FAIL: assets/privacy/privacy_policy.md must be byte-identical to docs/privacy/privacy_policy.md (SA-PP-1)"
    exit 1
  fi
  if ! grep -qF "assets/privacy/privacy_policy.md" pubspec.yaml; then
    echo "FAIL: pubspec.yaml must declare the assets/privacy/privacy_policy.md asset (SA-PP-1)"
    exit 1
  fi
  if ! grep -qF "assets/privacy/privacy_policy.md" lib/features/privacy/privacy_policy_screen.dart; then
    echo "FAIL: the privacy screen must load the bundled assets/privacy/privacy_policy.md asset (SA-PP-3)"
    exit 1
  fi
  # Erratum MENU-1 §0.4(a)/§7.3 (SA-PP-2/SA-PP-4
  # superseded for the entry point): the Menu's
  # Privacy row opens the official policy URL in
  # the browser — the in-app screen keeps its
  # bundled asset (SA-PP-1/3 above, unchanged) but
  # loses its home entry point. The gate now pins
  # the URL itself: the policy URL string stands
  # exactly once in lib/ (its single declaration,
  # in lib/services/external_link_service.dart).
  pp_url_n=$(grep -rF "https://paperfoxtail.com/privacy/" lib/ | wc -l)
  if [ "$pp_url_n" != "1" ]; then
    echo "FAIL: the Privacy Policy URL stands $pp_url_n times in lib/, expected exactly 1 (MENU-1 erratum to SA-PP-2/SA-PP-4)"
    exit 1
  fi
  for pp_home in lib/features/home/home_screen.dart lib/features/gallery_wall/gallery_wall_screen.dart; do
    if grep -q "onPrivacySelected" "$pp_home"; then
      echo "FAIL: onPrivacySelected still stands in $pp_home (MENU-1 erratum to SA-PP-2: the home Privacy entry point is gone; ALBUM-1 replaced ThemeSelectScreen with Home + the wall)"
      exit 1
    fi
  done
  pp_ds="docs/privacy/data_safety.md"
  if grep -qF "MEASURED_SET_PENDING_CI" "$pp_ds"; then
    echo "FAIL: data_safety.md permission table is still unmeasured (MEASURED_SET_PENDING_CI; NO-ANALYTICS-1 section 0.4)"
    exit 1
  fi
  # NO-ANALYTICS-1 section 2.3: exactly the 2 Part B
  # types, the deletion URL, and none of the removed
  # types/identifiers. RevenueCat still collects the
  # anonymous ID and purchase history.
  for pp_req in "Financial info" "Purchase history" "Device or other IDs" "Advertising ID" "https://paperfoxtail.com/privacy/" "13+"; do
    if ! grep -qF "$pp_req" "$pp_ds"; then
      echo "FAIL: data_safety.md must carry: $pp_req (NO-ANALYTICS-1 section 2.3)"
      exit 1
    fi
  done
  for pp_gone in "Firebase" "Approximate location" "App interactions" "App Instance ID" "Firebase Installation ID"; do
    if grep -qF "$pp_gone" "$pp_ds"; then
      echo "FAIL: data_safety.md must not carry: $pp_gone (NO-ANALYTICS-1 section 2.3)"
      exit 1
    fi
  done
  for pp_perm in com.google.android.gms.permission.AD_ID android.permission.ACCESS_ADSERVICES_AD_ID android.permission.ACCESS_ADSERVICES_ATTRIBUTION; do
    if ! grep -qF "$pp_perm" "$pp_ds"; then
      echo "FAIL: data_safety.md permission table must list the removed $pp_perm"
      exit 1
    fi
  done
  # Fable CHINH 7932731782 (C6): the S4-02 gate must
  # also pin the 5 permissions that REMAIN, not only
  # the 3 removed ones (NO-ANALYTICS-1 section 0.4
  # expected_perms set).
  for pp_perm in android.permission.INTERNET android.permission.ACCESS_NETWORK_STATE android.permission.VIBRATE com.android.vending.BILLING com.paperfox.game_puzzle.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION; do
    if ! grep -qF "$pp_perm" "$pp_ds"; then
      echo "FAIL: data_safety.md permission table must list the remaining $pp_perm (NO-ANALYTICS-1 section 0.4)"
      exit 1
    fi
  done
  pp_pol="docs/privacy/privacy_policy.md"
  for pp_sec in "## 1. Who we are" "## 2. The information we collect and hold" "## 3. How we collect and hold information" "## 4. Why we collect, use and disclose information" "## 5. Who processes information on our behalf (third parties)" "## 6. Advertising" "## 7. Disclosure to overseas recipients" "## 8. Security" "## 9. Data retention and deletion" "## 10. Accessing and correcting your information" "## 11. Children" "## 12. Complaints" "## 13. Changes to this policy" "## 14. Contact us" "PaperFoxtail" "PaperFox Jigsaw Puzzles" "Auto Backup" "RevenueCat"; do
    if ! grep -qF "$pp_sec" "$pp_pol"; then
      echo "FAIL: privacy_policy.md is missing the pinned Part A content: $pp_sec"
      exit 1
    fi
  done
  if grep -qF "[INSERT" "$pp_pol"; then
    echo "FAIL: privacy_policy.md still carries an [INSERT placeholder (NO-ANALYTICS-1 section 8.1: the effective date is the real publication date, never guessed)"
    exit 1
  fi
  for pp_gone in "Firebase" "Google Analytics"; do
    if grep -qF "$pp_gone" "$pp_pol"; then
      echo "FAIL: privacy_policy.md must not name $pp_gone"
      exit 1
    fi
  done
  pp_ios="docs/privacy/ios_privacy_manifest.md"
  for pp_ios_key in "NSPrivacyTracking" "Purchase History"; do
    if ! grep -qF "$pp_ios_key" "$pp_ios"; then
      echo "FAIL: ios_privacy_manifest.md must carry $pp_ios_key"
      exit 1
    fi
  done
  for pp_gone in "Coarse Location" "Product Interaction" "PurposeAnalytics" "Firebase"; do
    if grep -qF "$pp_gone" "$pp_ios"; then
      echo "FAIL: ios_privacy_manifest.md must not carry: $pp_gone (NO-ANALYTICS-1 section 2.3)"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# NO-ANALYTICS-1 branch (contract NO-ANALYTICS-1 section 7):
# static absence gate for the full tracking removal, plus
# the non-tracking gates that lived in S4-01. Source
# absence does NOT prove the release bundle is clean;
# tool/check_release_aab.sh decides that (section 6.1).
if [ "$STEP" = "NO-ANALYTICS-1" ]; then
  if grep -qiE "firebase|flutterfire" pubspec.yaml pubspec.lock; then
    echo "FAIL: pubspec.yaml/pubspec.lock still name firebase"
    exit 1
  fi
  if grep -rqiE "firebase|analytics" lib/; then
    echo "FAIL: lib/ still names firebase/analytics:"
    grep -rniE "firebase|analytics" lib/ | head -20
    exit 1
  fi
  for na_gone in lib/services/analytics_events.dart lib/services/analytics_service.dart lib/services/analytics_store_decorator.dart lib/services/firebase_analytics_service.dart test/features/app_shell/analytics_flow_test.dart test/services/analytics_service_test.dart test/helpers/fake_analytics.dart; do
    if [ -e "$na_gone" ]; then
      echo "FAIL: $na_gone must be deleted"
      exit 1
    fi
  done
  na_manifest="android/app/src/main/AndroidManifest.xml"
  for na_perm in com.google.android.gms.permission.AD_ID android.permission.ACCESS_ADSERVICES_AD_ID android.permission.ACCESS_ADSERVICES_ATTRIBUTION; do
    na_n=$(grep -cE "uses-permission[^>]*${na_perm}[^>]*tools:node=\"remove\"" "$na_manifest" || true)
    if [ "$na_n" != "1" ]; then
      echo "FAIL: manifest must remove $na_perm exactly once (found $na_n)"
      exit 1
    fi
  done
  for na_meta in google_analytics_adid_collection_enabled google_analytics_default_allow_ad_personalization_signals firebase_analytics_collection_enabled; do
    if grep -qF "$na_meta" "$na_manifest"; then
      echo "FAIL: manifest still carries meta-data $na_meta"
      exit 1
    fi
  done
  if ! grep -qF "android.permission.VIBRATE" "$na_manifest"; then
    echo "FAIL: manifest must keep VIBRATE"
    exit 1
  fi
  if ! grep -qE "minSdk = 24" android/app/build.gradle.kts; then
    echo "FAIL: minSdk must stay 24"
    exit 1
  fi
  if grep -rn "google-services" android/ --include="*.kts" --include="*.gradle" --include="*.json"; then
    echo "FAIL: google-services reference in the Android build files"
    exit 1
  fi
  na_url_n=$(grep -rF "https://paperfoxtail.com/privacy/" lib/ | wc -l)
  if [ "$na_url_n" != "1" ]; then
    echo "FAIL: the privacy URL stands $na_url_n times in lib/, expected exactly 1"
    exit 1
  fi
  if grep -rqF "web.app" lib/ docs/privacy/; then
    echo "FAIL: the old web.app URL still stands in lib/ or docs/privacy/"
    exit 1
  fi
  if grep -rn "setUserId\|setUserProperty" lib/; then
    echo "FAIL: setUserId/setUserProperty found in lib/"
    exit 1
  fi
  if grep -rnE "\blogIn[[:space:]]*\(" lib/; then
    echo "FAIL: logIn( found in lib/ (the purchases ID stays anonymous)"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  # Erratum registrant (contract section 1.2): none
  # tracked; a locally generated copy, if present
  # after flutter pub get, must be firebase-free.
  if git rev-parse --git-dir >/dev/null 2>&1; then
    if [ -n "$(git ls-files | grep GeneratedPluginRegistrant || true)" ]; then
      echo "FAIL: a GeneratedPluginRegistrant is tracked (erratum section 1.2)"
      exit 1
    fi
  fi
  for na_reg in android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java ios/Runner/GeneratedPluginRegistrant.m ios/Runner/GeneratedPluginRegistrant.h; do
    if [ -f "$na_reg" ] && grep -qi firebase "$na_reg"; then
      echo "FAIL: locally generated $na_reg still names firebase"
      exit 1
    fi
  done
  na_test="test/no_analytics/no_analytics_test.dart"
  if [ ! -f "$na_test" ]; then
    echo "FAIL: $na_test does not exist"
    exit 1
  fi
  for na_id in NA1-T1-01 NA1-T1-02 NA1-T1-03 NA1-T1-04 NA1-T1-05 NA1-T1-06 NA1-T1-07; do
    # Count only a real test( declaration carrying the ID: a bare
    # grep also matches the ID left behind in a comment after the
    # test itself was deleted (audit 22/12/2026, goi 5A). The
    # pattern is anchored to line start (leading whitespace
    # allowed) so a commented-out test( does not count either
    # (Fable 7961809459 item 4).
    na_n=$(grep -cE "^[[:space:]]*test\([[:space:]]*'$na_id" "$na_test" || true)
    if [ "$na_n" != "1" ]; then
      echo "FAIL: $na_id stands $na_n times as a test( in $na_test, expected exactly 1"
      exit 1
    fi
  done
  skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/no_analytics test/services test/features/app_shell test/helpers test/features/app_shell/unlock_flow_test.dart test/features/theme_select/shelf_folio_test.dart test/app_shell/menu_shell_test.dart test/app_shell/theme_mode_startup_test.dart test/features/menu/menu_screen_test.dart | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -rnE "@Skip\(|markTestSkipped\(" test/no_analytics test/services test/features/app_shell test/helpers test/features/theme_select/shelf_folio_test.dart test/app_shell/menu_shell_test.dart test/app_shell/theme_mode_startup_test.dart test/features/menu/menu_screen_test.dart || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests in the NO-ANALYTICS-1 test surface:"
    echo "$skip_hits"
    exit 1
  fi
  if grep -qF "PENDING_EXACT_PERMS" tool/check_release_aab.sh; then
    echo "FAIL: check_release_aab.sh still checks a permission SUBSET (PENDING_EXACT_PERMS; pin the measured set exact, section 0.4/7)"
    exit 1
  fi
  if git rev-parse --git-dir >/dev/null 2>&1; then
    if [ -n "$(git ls-files | grep -iE 'google-services\.json|GoogleService-Info\.plist' || true)" ]; then
      echo "FAIL: a Firebase config file is tracked (by name, not content)"
      exit 1
    fi
    na_plat=$(git ls-files ios android | xargs grep -il firebase 2>/dev/null || true)
    if [ -n "$na_plat" ]; then
      echo "FAIL: tracked platform files name firebase: $na_plat"
      exit 1
    fi
  fi
  if ! cmp -s assets/privacy/privacy_policy.md docs/privacy/privacy_policy.md; then
    echo "FAIL: bundled policy must be byte-identical to docs/privacy/privacy_policy.md"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S4-03 branch (contract S4-03 §11, SA-RL-10): the release
# signing wiring and repo hygiene. The .aab content checks
# themselves live in tool/check_release_aab.sh and run on
# CI (job release-aab); this branch gates the static side:
#   - build.gradle.kts reads key.properties, has the
#     taskGraph release guard, and no longer signs the
#     release build type with the debug key;
#   - root .gitignore covers *.keystore, android/.gitignore
#     covers key.properties;
#   - no secret or signing file is tracked (git ls-files);
#   - allowBackup stays at the Android default (SA-RL-4):
#     the manifest must not set it to false and the
#     published policy still describes Auto Backup;
#   - tool/check_release_aab.sh exists and parses, and
#     docs/release/build_release.md exists;
#   - no hardcoded price in lib (S3 done criteria,
#     kept for S4).
if [ "$STEP" = "S4-03" ]; then
  rl_gradle="android/app/build.gradle.kts"
  if ! grep -q "key.properties" "$rl_gradle"; then
    echo "FAIL: $rl_gradle must read android/key.properties for release signing (SA-RL-2)"
    exit 1
  fi
  if ! grep -q "taskGraph" "$rl_gradle" || ! grep -q "bundleRelease" "$rl_gradle"; then
    echo "FAIL: $rl_gradle must guard release tasks (taskGraph + bundleRelease) when key.properties is missing (SA-RL-2)"
    exit 1
  fi
  if grep -q 'getByName("debug")' "$rl_gradle"; then
    echo "FAIL: $rl_gradle must not sign any build type with the debug key (SA-RL-2)"
    exit 1
  fi
  if ! grep -qF "*.keystore" .gitignore; then
    echo "FAIL: root .gitignore must cover *.keystore (SA-RL-3)"
    exit 1
  fi
  if ! grep -qF "key.properties" android/.gitignore; then
    echo "FAIL: android/.gitignore must cover key.properties (SA-RL-3)"
    exit 1
  fi
  rl_tracked=$(git ls-files | grep -E "(^|/)key\.properties$|\.jks$|\.keystore$|\.p12$|(^|/)google-services\.json$" || true)
  if [ -n "$rl_tracked" ]; then
    echo "FAIL: secret/signing files must not be tracked by git (SA-RL-3):"
    echo "$rl_tracked"
    exit 1
  fi
  if grep -q 'allowBackup="false"' android/app/src/main/AndroidManifest.xml; then
    echo "FAIL: the manifest must not set allowBackup to false (SA-RL-4 keeps the Android default)"
    exit 1
  fi
  if ! grep -qF "Auto Backup" docs/privacy/privacy_policy.md; then
    echo "FAIL: docs/privacy/privacy_policy.md must still describe Auto Backup (SA-RL-4)"
    exit 1
  fi
  if [ ! -f tool/check_release_aab.sh ]; then
    echo "FAIL: tool/check_release_aab.sh does not exist (SA-RL-1)"
    exit 1
  fi
  if ! bash -n tool/check_release_aab.sh; then
    echo "FAIL: tool/check_release_aab.sh has a bash syntax error"
    exit 1
  fi
  if [ ! -f docs/release/build_release.md ]; then
    echo "FAIL: docs/release/build_release.md does not exist (SA-RL-9)"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# S4-05 branch (contract S4-05 §9): the completion
# story + the mode-select hook. Checks:
#   - the step's lib files and the three new test
#     files exist;
#   - no skipped tests in the three test files (the
#     two-part gate: "skip:" allowing only
#     "skip: false", plus "@Skip(" and
#     "markTestSkipped(");
#   - every ENG-H / WID-CP / WID-MS test ID of the
#     contract is declared in its test file;
#   - story_hook.dart stays pure Dart (no Flutter
#     or dart:ui import — the engine law);
#   - harness/tests.lock carries all three test
#     files;
#   - no hardcoded price in lib (standing S3 gate).
if [ "$STEP" = "S4-05" ]; then
  sh_files="lib/engine/content_mode/story_hook.dart lib/features/completion/completion_screen.dart lib/features/mode_select/mode_select_screen.dart test/engine/content_mode/story_hook_test.dart test/features/completion/completion_story_test.dart test/features/mode_select/mode_select_hook_test.dart"
  for sh_f in $sh_files; do
    if [ ! -f "$sh_f" ]; then
      echo "FAIL: $sh_f does not exist"
      exit 1
    fi
  done
  skip_hits=$( { grep -nE "skip[[:space:]]*:" test/engine/content_mode/story_hook_test.dart test/features/completion/completion_story_test.dart test/features/mode_select/mode_select_hook_test.dart | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" test/engine/content_mode/story_hook_test.dart test/features/completion/completion_story_test.dart test/features/mode_select/mode_select_hook_test.dart || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the S4-05 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for sh_id in ENG-H-01 ENG-H-02 ENG-H-03 ENG-H-04 ENG-H-05 ENG-H-06 ENG-H-07 ENG-H-08; do
    if ! grep -q "$sh_id" test/engine/content_mode/story_hook_test.dart; then
      echo "FAIL: $sh_id missing from story_hook_test.dart"
      exit 1
    fi
  done
  for sh_id in WID-CP-08 WID-CP-09 WID-CP-10 WID-CP-11; do
    if ! grep -q "$sh_id" test/features/completion/completion_story_test.dart; then
      echo "FAIL: $sh_id missing from completion_story_test.dart"
      exit 1
    fi
  done
  for sh_id in WID-MS-01 WID-MS-02 WID-MS-03 WID-MS-04; do
    if ! grep -q "$sh_id" test/features/mode_select/mode_select_hook_test.dart; then
      echo "FAIL: $sh_id missing from mode_select_hook_test.dart"
      exit 1
    fi
  done
  if grep -nE "import[[:space:]]+'(package:flutter|dart:ui)" lib/engine/content_mode/story_hook.dart; then
    echo "FAIL: story_hook.dart imports Flutter or dart:ui (engine purity, contract S4-05 §5)"
    exit 1
  fi
  for sh_f in test/engine/content_mode/story_hook_test.dart test/features/completion/completion_story_test.dart test/features/mode_select/mode_select_hook_test.dart; do
    if ! grep -q "$sh_f" harness/tests.lock; then
      echo "FAIL: $sh_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# Raw-colour gate with named exceptions (contract SPLASH §2), shared by
# the UI-1, UI-3.1, UI-5 and SPLASH branches:
#   1. the UI-1 grep gate, unchanged: no Color(0x...) or Colors. anywhere
#      under lib/features/ (comments included);
#   2. no Color.from( / Color.fromARGB( / Color.fromRGBO( / Color(<digit>
#      or Color( at the end of a line (its argument on the next line) under
#      lib/features/ either, except the two named alpha-mask lines below,
#      matched on file and exact text (nothing else is let through);
#   3. each named line appears at most once in its file.
splash_mask_file="lib/features/splash/paperfox_splash.dart"
splash_mask_white="    const white = Color.fromARGB(255, 255, 255, 255); // alpha mask only"
splash_mask_clear="    const clear = Color.fromARGB(0, 255, 255, 255); // alpha mask only"
features_raw_colour_gate() {
  if grep -rnE "Color\(0x|Colors\." lib/features/; then
    echo "FAIL: raw colour literal under lib/features/ (contract UI-1 §2 D2: tokens only)"
    return 1
  fi
  rc_bad=$(grep -rnE "(^|[^A-Za-z0-9_])Color(\.from(ARGB|RGBO)?\(|\([[:space:]]*([0-9]|$))" lib/features/ | while IFS= read -r rc_line; do
    rc_file=${rc_line%%:*}
    rc_rest=${rc_line#*:}
    rc_text=${rc_rest#*:}
    if [ "$rc_file" = "$splash_mask_file" ] && { [ "$rc_text" = "$splash_mask_white" ] || [ "$rc_text" = "$splash_mask_clear" ]; }; then
      continue
    fi
    echo "$rc_line"
  done)
  if [ -n "$rc_bad" ]; then
    echo "$rc_bad"
    echo "FAIL: raw colour constructor under lib/features/ outside the two named alpha-mask lines (contract SPLASH §2)"
    return 1
  fi
  for rc_named in "$splash_mask_white" "$splash_mask_clear"; do
    rc_n=$(grep -cFx -- "$rc_named" "$splash_mask_file" 2>/dev/null || true)
    if [ "${rc_n:-0}" -gt 1 ]; then
      echo "FAIL: named alpha-mask line appears $rc_n times in $splash_mask_file (contract SPLASH §2: at most once)"
      return 1
    fi
  done
  return 0
}
# UI-1 branch (contract UI-1 §5/§6): tokens +
# light theme + fonts, appearance only. Checks:
#   - the step's lib files, font files and the
#     three new test files exist;
#   - no skipped tests in the three test files
#     (the standing two-part gate);
#   - every UI1-T1 / UI1-LIC / UI1-OVF test ID of
#     the contract is declared in its test file;
#   - T2 grep gate: no raw colour literals
#     (Color(0x...) or Colors.) anywhere under
#     lib/features/ — comments included; colours
#     come from lib/theme/ tokens only;
#   - harness/tests.lock carries all three test
#     files;
#   - no hardcoded price in lib (standing S3 gate).
if [ "$STEP" = "UI-1" ]; then
  ui_files="lib/theme/paper_fox_tokens.dart lib/theme/paper_fox_theme.dart lib/theme/font_licenses.dart assets/fonts/Fraunces-400.ttf assets/fonts/Fraunces-600.ttf assets/fonts/Fraunces-900.ttf assets/fonts/AtkinsonHyperlegible-Regular.ttf assets/fonts/AtkinsonHyperlegible-Bold.ttf assets/fonts/OFL-Fraunces.txt assets/fonts/OFL-AtkinsonHyperlegible.txt test/theme/paper_fox_tokens_test.dart test/theme/font_license_test.dart test/theme/ui1_overflow_test.dart"
  for ui_f in $ui_files; do
    if [ ! -f "$ui_f" ]; then
      echo "FAIL: $ui_f does not exist"
      exit 1
    fi
  done
  ui_tests="test/theme/paper_fox_tokens_test.dart test/theme/font_license_test.dart test/theme/ui1_overflow_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $ui_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $ui_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the UI-1 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for ui_id in UI1-T1-01 UI1-T1-02 UI1-T1-03 UI1-T1-04 UI1-T1-05 UI1-T1-06 UI1-T1-07 UI1-T1-08 UI1-T1-09 UI1-T1-10 UI1-T1-11 UI1-T1-12 UI1-T1-13 UI1-T1-14 UI1-T1-15 UI1-T1-16 UI1-T1-17 UI1-T1-18 UI1-T1-19 UI1-T1-20 UI1-T1-21 UI1-T1-22 UI1-T1-23; do
    if ! grep -q "$ui_id" test/theme/paper_fox_tokens_test.dart; then
      echo "FAIL: $ui_id missing from paper_fox_tokens_test.dart"
      exit 1
    fi
  done
  if ! grep -q "UI1-LIC-01" test/theme/font_license_test.dart; then
    echo "FAIL: UI1-LIC-01 missing from font_license_test.dart"
    exit 1
  fi
  for ui_id in UI1-OVF-01 UI1-OVF-02 UI1-OVF-03 UI1-OVF-04 UI1-OVF-05 UI1-OVF-06; do
    if ! grep -q "$ui_id" test/theme/ui1_overflow_test.dart; then
      echo "FAIL: $ui_id missing from ui1_overflow_test.dart"
      exit 1
    fi
  done
  if ! features_raw_colour_gate; then
    exit 1
  fi
  for ui_f in $ui_tests; do
    if ! grep -q "$ui_f" harness/tests.lock; then
      echo "FAIL: $ui_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# UI-3 branch (contract UI-3 §7): completion ritual
# (reversed F2, no "Best", three-layer ritual + seal)
# and PERF-04. Checks, exactly as the contract
# defines them:
#   - the step's files exist (lib, the new test file,
#     the PERF-04 file, both completion goldens);
#   - no skipped tests in the new test file and
#     perf_ritual_test.dart;
#   - every UI3-T1-01..12 ID is declared in the new
#     test file; PERF-04 is declared in
#     perf_ritual_test.dart;
#   - no BackdropFilter / ImageFilter /
#     MaskFilter.blur / ShaderMask / FragmentShader
#     under lib/features/completion/ (C4);
#   - no raw colour literals under lib/features/
#     (the UI-1 grep gate);
#   - harness/tests.lock carries the new test file,
#     perf_ritual_test.dart and completion_light.png;
#   - no hardcoded price in lib (standing gate).
if [ "$STEP" = "UI-3" ]; then
  ui3_files="lib/features/completion/completion_screen.dart lib/app.dart test/features/completion/completion_ritual_test.dart integration_test/perf_ritual_test.dart test/goldens/completion_dark.png test/goldens/completion_light.png"
  for ui3_f in $ui3_files; do
    if [ ! -f "$ui3_f" ]; then
      echo "FAIL: $ui3_f does not exist"
      exit 1
    fi
  done
  ui3_tests="test/features/completion/completion_ritual_test.dart integration_test/perf_ritual_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $ui3_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $ui3_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the UI-3 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for ui3_id in UI3-T1-01 UI3-T1-02 UI3-T1-03 UI3-T1-04 UI3-T1-05 UI3-T1-06 UI3-T1-07 UI3-T1-08 UI3-T1-09 UI3-T1-10 UI3-T1-11 UI3-T1-12; do
    if ! grep -q "$ui3_id" test/features/completion/completion_ritual_test.dart; then
      echo "FAIL: $ui3_id missing from completion_ritual_test.dart"
      exit 1
    fi
  done
  if ! grep -q "PERF-04" integration_test/perf_ritual_test.dart; then
    echo "FAIL: PERF-04 missing from perf_ritual_test.dart"
    exit 1
  fi
  if grep -rnE "BackdropFilter|ImageFilter|MaskFilter\.blur|ShaderMask|FragmentShader" lib/features/completion/; then
    echo "FAIL: forbidden filter/shader under lib/features/completion/ (contract UI-3 §2.3, C4)"
    exit 1
  fi
  if grep -rnE "Color\(0x|Colors\." lib/features/; then
    echo "FAIL: raw colour literal under lib/features/ (contract UI-1 §2 D2: tokens only)"
    exit 1
  fi
  for ui3_f in test/features/completion/completion_ritual_test.dart integration_test/perf_ritual_test.dart test/goldens/completion_light.png; do
    if ! grep -q "$ui3_f" harness/tests.lock; then
      echo "FAIL: $ui3_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# WORDS-1 branch (contract WORDS-1 §8): artwork-first
# Words screen (pinned frame, full-screen zoom,
# two-column wide layout). Checks, exactly as the
# contract defines them:
#   - the step's files exist (screen, app.dart, the
#     new test file, all four goldens);
#   - no skipped tests in the new test file;
#   - every WAF-T1-01..11 ID is declared in the new
#     test file;
#   - no BoxFit.cover under lib/features/word_play/
#     (the root defect of this step);
#   - no BackdropFilter / ImageFilter /
#     MaskFilter.blur / ShaderMask / FragmentShader
#     under lib/features/word_play/ (UI-3 C4 rule);
#   - no raw colour literals under lib/features/
#     (the UI-1 grep gate);
#   - no pushReplacement in the Words screen file
#     (contract §2.2 invariant);
#   - harness/tests.lock carries the new test file
#     and each named golden;
#   - no hardcoded price in lib (standing gate).
if [ "$STEP" = "WORDS-1" ]; then
  w1_files="lib/features/word_play/word_play_screen.dart lib/app.dart test/features/word_play/word_play_artwork_test.dart test/goldens/word_play.png test/goldens/word_play_dark.png test/goldens/word_zoom.png test/goldens/word_play_wide.png"
  for w1_f in $w1_files; do
    if [ ! -f "$w1_f" ]; then
      echo "FAIL: $w1_f does not exist"
      exit 1
    fi
  done
  w1_tests="test/features/word_play/word_play_artwork_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $w1_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $w1_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the WORDS-1 test file:"
    echo "$skip_hits"
    exit 1
  fi
  for w1_id in WAF-T1-01 WAF-T1-02 WAF-T1-03 WAF-T1-04 WAF-T1-05 WAF-T1-06 WAF-T1-07 WAF-T1-08 WAF-T1-09 WAF-T1-10 WAF-T1-11; do
    if ! grep -q "$w1_id" test/features/word_play/word_play_artwork_test.dart; then
      echo "FAIL: $w1_id missing from word_play_artwork_test.dart"
      exit 1
    fi
  done
  if grep -rn "BoxFit.cover" lib/features/word_play/; then
    echo "FAIL: BoxFit.cover under lib/features/word_play/ (contract WORDS-1 §8: the root defect)"
    exit 1
  fi
  if grep -rnE "BackdropFilter|ImageFilter|MaskFilter\.blur|ShaderMask|FragmentShader" lib/features/word_play/; then
    echo "FAIL: forbidden filter/shader under lib/features/word_play/ (contract WORDS-1 §8, UI-3 C4 rule)"
    exit 1
  fi
  if grep -rnE "Color\(0x|Colors\." lib/features/; then
    echo "FAIL: raw colour literal under lib/features/ (contract UI-1 §2 D2: tokens only)"
    exit 1
  fi
  if grep -n "pushReplacement" lib/features/word_play/word_play_screen.dart; then
    echo "FAIL: pushReplacement in the Words screen (contract WORDS-1 §2.2 invariant)"
    exit 1
  fi
  for w1_f in test/features/word_play/word_play_artwork_test.dart test/goldens/word_play.png test/goldens/word_play_dark.png test/goldens/word_zoom.png test/goldens/word_play_wide.png; do
    if ! grep -q "$w1_f" harness/tests.lock; then
      echo "FAIL: $w1_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# LAND-1 branch (contract LAND-1 §8): landscape
# jigsaw layout (board + side tray column, option
# B). Checks, exactly as the contract defines them:
#   - the step's files exist (screen, painter, the
#     new layout file, the new test file, both
#     landscape goldens);
#   - no skipped tests in the new test file;
#   - every LAN-T1-01..LAN-T1-10 ID is declared in
#     the new test file;
#   - no scroll-view widget wrapping the play area
#     under lib/features/jigsaw_play/ (invariant I2:
#     board and tray are always co-visible);
#   - no BackdropFilter / ImageFilter /
#     MaskFilter.blur / ShaderMask / FragmentShader
#     under lib/features/jigsaw_play/ (UI-3 C4 rule);
#   - no raw colour literals under lib/features/
#     (the UI-1 grep gate);
#   - no second copy of the geometry formulas under
#     lib/features/jigsaw_play/: the strings
#     "size.width - 32", "_screenWidth" and
#     "MediaQuery.sizeOf" are forbidden there
#     (invariant I4 + §2.5: ONE source of geometry,
#     read from the LayoutBuilder constraints);
#   - harness/tests.lock carries the new test file
#     and each named golden;
#   - no hardcoded price in lib (standing gate).
if [ "$STEP" = "LAND-1" ]; then
  l1_files="lib/features/jigsaw_play/jigsaw_play_screen.dart lib/features/jigsaw_play/jigsaw_board_painter.dart lib/features/jigsaw_play/jigsaw_layout.dart test/features/jigsaw_play/jigsaw_landscape_test.dart test/goldens/jigsaw_play_landscape.png test/goldens/jigsaw_play_landscape_tablet.png"
  for l1_f in $l1_files; do
    if [ ! -f "$l1_f" ]; then
      echo "FAIL: $l1_f does not exist"
      exit 1
    fi
  done
  l1_tests="test/features/jigsaw_play/jigsaw_landscape_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $l1_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $l1_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the LAND-1 test file:"
    echo "$skip_hits"
    exit 1
  fi
  for l1_id in LAN-T1-01 LAN-T1-02 LAN-T1-03 LAN-T1-04 LAN-T1-05 LAN-T1-06 LAN-T1-07 LAN-T1-08 LAN-T1-09 LAN-T1-10; do
    if ! grep -q "$l1_id" test/features/jigsaw_play/jigsaw_landscape_test.dart; then
      echo "FAIL: $l1_id missing from jigsaw_landscape_test.dart"
      exit 1
    fi
  done
  if grep -rnE "SingleChildScrollView|ListView|CustomScrollView|NestedScrollView" lib/features/jigsaw_play/; then
    echo "FAIL: scroll-view widget under lib/features/jigsaw_play/ (contract LAND-1 §8, invariant I2)"
    exit 1
  fi
  if grep -rnE "BackdropFilter|ImageFilter|MaskFilter\.blur|ShaderMask|FragmentShader" lib/features/jigsaw_play/; then
    echo "FAIL: forbidden filter/shader under lib/features/jigsaw_play/ (contract LAND-1 §8, UI-3 C4 rule)"
    exit 1
  fi
  if grep -rnE "Color\(0x|Colors\." lib/features/; then
    echo "FAIL: raw colour literal under lib/features/ (contract UI-1 §2 D2: tokens only)"
    exit 1
  fi
  if grep -rnF "size.width - 32" lib/features/jigsaw_play/ || grep -rn "_screenWidth" lib/features/jigsaw_play/ || grep -rn "MediaQuery.sizeOf" lib/features/jigsaw_play/; then
    echo "FAIL: duplicate geometry formula under lib/features/jigsaw_play/ (contract LAND-1 §8, invariant I4)"
    exit 1
  fi
  for l1_f in test/features/jigsaw_play/jigsaw_landscape_test.dart test/goldens/jigsaw_play_landscape.png test/goldens/jigsaw_play_landscape_tablet.png; do
    if ! grep -q "$l1_f" harness/tests.lock; then
      echo "FAIL: $l1_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# SAVE-1 branch (contract SAVE-1 §8): in-progress
# jigsaw save/restore (table + DAO, play-screen save
# points, mode-select Continue popup). Checks,
# exactly as the contract defines them:
#   - the step's files exist (database, DAO, the
#     three new test files, both §5.1 goldens);
#   - no skipped tests in the new test files;
#   - every SAV1-T1-01..13 ID is declared exactly
#     once, in the §4 file the contract pins it to
#     (01/05/06/07/11 in the DAO file, the rest in
#     the restore file);
#   - schemaVersion is 2, with MigrationStrategy,
#     onUpgrade and createTable in app_database.dart;
#     no deleteTable / DROP TABLE there;
#   - harness/tests.lock carries every new test
#     file and golden;
#   - the branch diff touches none of lib/engine/,
#     content/, config/, .maestro/, CODEOWNERS,
#     harness/ux_rubric.md, harness/thresholds.yaml;
#   - no raw colour literals under lib/features/
#     (the UI-1 grep gate);
#   - no filter/shader under the new surface
#     directory lib/features/mode_select/ (UI-3 C4
#     rule);
#   - no hardcoded price in lib (standing gate).
if [ "$STEP" = "SAVE-1" ]; then
  sv_files="lib/data/app_database.dart lib/data/progress_dao.dart test/data/in_progress_dao_test.dart test/features/jigsaw_play/jigsaw_restore_test.dart test/features/mode_select/mode_select_continue_golden_test.dart test/goldens/mode_select_continue.png test/goldens/mode_select_continue_dark.png"
  for sv_f in $sv_files; do
    if [ ! -f "$sv_f" ]; then
      echo "FAIL: $sv_f does not exist"
      exit 1
    fi
  done
  sv_tests="test/data/in_progress_dao_test.dart test/features/jigsaw_play/jigsaw_restore_test.dart test/features/mode_select/mode_select_continue_golden_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $sv_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $sv_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the SAVE-1 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for sv_id in 01 05 06 07 11; do
    sv_n=$(grep -cE "(test|testWidgets)\('SAV1-T1-$sv_id" test/data/in_progress_dao_test.dart || true)
    if [ "$sv_n" != "1" ]; then
      echo "FAIL: SAV1-T1-$sv_id declared $sv_n times in in_progress_dao_test.dart (contract SAVE-1 §8: exactly once, in this file)"
      exit 1
    fi
    sv_n=$(grep -cE "(test|testWidgets)\('SAV1-T1-$sv_id" test/features/jigsaw_play/jigsaw_restore_test.dart || true)
    if [ "$sv_n" != "0" ]; then
      echo "FAIL: SAV1-T1-$sv_id also declared in jigsaw_restore_test.dart (contract SAVE-1 §4 pins it to the DAO file)"
      exit 1
    fi
  done
  for sv_id in 02 03 04 08 09 10 12 13; do
    sv_n=$(grep -cE "(test|testWidgets)\('SAV1-T1-$sv_id" test/features/jigsaw_play/jigsaw_restore_test.dart || true)
    if [ "$sv_n" != "1" ]; then
      echo "FAIL: SAV1-T1-$sv_id declared $sv_n times in jigsaw_restore_test.dart (contract SAVE-1 §8: exactly once, in this file)"
      exit 1
    fi
    sv_n=$(grep -cE "(test|testWidgets)\('SAV1-T1-$sv_id" test/data/in_progress_dao_test.dart || true)
    if [ "$sv_n" != "0" ]; then
      echo "FAIL: SAV1-T1-$sv_id also declared in in_progress_dao_test.dart (contract SAVE-1 §4 pins it to the restore file)"
      exit 1
    fi
  done
  if ! grep -qE "schemaVersion => 2" lib/data/app_database.dart; then
    echo "FAIL: schemaVersion is not 2 in app_database.dart (contract SAVE-1 §8)"
    exit 1
  fi
  for sv_sign in MigrationStrategy onUpgrade createTable; do
    if ! grep -q "$sv_sign" lib/data/app_database.dart; then
      echo "FAIL: $sv_sign missing from app_database.dart (contract SAVE-1 §8)"
      exit 1
    fi
  done
  if grep -nE "deleteTable|DROP TABLE" lib/data/app_database.dart; then
    echo "FAIL: deleteTable / DROP TABLE in app_database.dart (contract SAVE-1 §8: the migration only adds the new table)"
    exit 1
  fi
  for sv_f in test/data/in_progress_dao_test.dart test/features/jigsaw_play/jigsaw_restore_test.dart test/features/mode_select/mode_select_continue_golden_test.dart test/goldens/mode_select_continue.png test/goldens/mode_select_continue_dark.png; do
    if ! grep -q "$sv_f" harness/tests.lock; then
      echo "FAIL: $sv_f missing from harness/tests.lock"
      exit 1
    fi
  done
  sv_diff=$(git diff --name-only origin/main...HEAD 2>/dev/null || true)
  if [ -n "$sv_diff" ]; then
    # Erratum (MENU-1 §4.3 item 9, Opus ruling P1):
    # .maestro/store_fake_purchase.yaml alone is
    # allowed through — the fake-store purchase
    # flow the MENU-1 store work drives; every
    # other .maestro/ path stays forbidden.
    # Erratum (CROP-1 §6): content/manifest.json
    # alone is allowed through — the data PR that
    # writes jigsaw_framing/focal for the 71
    # focal_crop paintings from the locked table;
    # every other content/ path stays forbidden.
    sv_bad=$(printf '%s\n' "$sv_diff" | grep -E "^(lib/engine/|content/|config/|\.maestro/|\.github/CODEOWNERS|harness/ux_rubric\.md|harness/thresholds\.yaml)" | grep -vE "^(\.maestro/store_fake_purchase\.yaml|content/manifest\.json)$" || true)
    if [ -n "$sv_bad" ]; then
      echo "FAIL: branch diff touches a path contract SAVE-1 §8 forbids:"
      echo "$sv_bad"
      exit 1
    fi
  fi
  if grep -rnE "Color\(0x|Colors\." lib/features/; then
    echo "FAIL: raw colour literal under lib/features/ (contract UI-1 §2 D2: tokens only)"
    exit 1
  fi
  if grep -rnE "BackdropFilter|ImageFilter|MaskFilter\.blur|ShaderMask|FragmentShader" lib/features/mode_select/; then
    echo "FAIL: forbidden filter/shader under lib/features/mode_select/ (contract SAVE-1 §8, UI-3 C4 rule)"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# UI-4 branch (contract UI-4 §8): Shelf skin +
# Continue card (folio theme cards + D4 step, the
# one-tap Continue card, the brightening route on
# puzzle select, the solvedAts() DAO read).
# Checks, exactly as the contract defines them:
#   - the step's files exist (the two theme_select
#     files, the two puzzle_select files, the two
#     new test files, every §5.1 golden);
#   - no skipped tests in the two new test files;
#   - every UI4-T1-01..12 ID is declared in
#     shelf_continue_test.dart and UI4-T1-13 in
#     solved_at_dao_test.dart, counted by test
#     declaration as in the SAVE-1 branch. Three
#     IDs carry the two halves §4 itself defines
#     (06: unit + widget; 08: halves (a) + (b);
#     10: unit + widget) and are declared twice;
#     every other ID exactly once. No UI4-T1-*
#     declaration appears in the other new file or
#     in any other file under test/;
#   - no raw colour literals under lib/features/
#     (the UI-1 grep gate);
#   - no BackdropFilter / ImageFilter /
#     MaskFilter.blur / ShaderMask / FragmentShader
#     under lib/features/theme_select/ or
#     lib/features/puzzle_select/ (the UI-3 C4
#     rule, opened to both touched directories);
#   - harness/tests.lock carries the two new test
#     files and each §5.1 golden;
#   - no hardcoded price in lib (standing gate).
if [ "$STEP" = "UI-4" ]; then
  # ALBUM-1 (PR #212) verdict 8120412121 item 20:
  # the Shelf is gone; Continue lives on Home.
  # The shelf golden set and the Shelf-surface
  # cases (UI4-T1-05/07/08/09/11/12) are retired
  # with it (classification in
  # harness/ALBUM-1-test-case-classification.md).
  # What stays pinned: the Continue UNIT cases
  # (01/02/06/10, restored in home_continue_test
  # .dart), the adapted Home cases (03/04),
  # UI4-T1-13 in the DAO file, the raw-colour
  # gate, and the filter/shader ban — the ban
  # now also covers home/ and gallery_wall/.
  u4_files="lib/features/home/home_screen.dart lib/features/theme_select/theme_progress.dart lib/features/puzzle_select/puzzle_progress.dart test/features/home/home_continue_test.dart test/data/solved_at_dao_test.dart"
  for u4_f in $u4_files; do
    if [ ! -f "$u4_f" ]; then
      echo "FAIL: $u4_f does not exist"
      exit 1
    fi
  done
  u4_tests="test/features/home/home_continue_test.dart test/data/solved_at_dao_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $u4_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $u4_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the UI-4 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for u4_id in 01 02 03 04 06 10; do
    u4_n=$(grep -cE "(test|testWidgets)\('UI4-T1-$u4_id" test/features/home/home_continue_test.dart || true)
    if [ "$u4_n" != "1" ]; then
      echo "FAIL: UI4-T1-$u4_id declared $u4_n times in home_continue_test.dart (ALBUM-1 classification: exactly once, in this file)"
      exit 1
    fi
  done
  u4_n=$(grep -cE "(test|testWidgets)\('UI4-T1-13" test/data/solved_at_dao_test.dart || true)
  if [ "$u4_n" != "1" ]; then
    echo "FAIL: UI4-T1-13 declared $u4_n times in solved_at_dao_test.dart (contract UI-4 §8: exactly once, in this file)"
    exit 1
  fi
  u4_n=$(grep -cE "(test|testWidgets)\('UI4-T1-13" test/features/home/home_continue_test.dart || true)
  if [ "$u4_n" != "0" ]; then
    echo "FAIL: UI4-T1-13 also declared in home_continue_test.dart (contract UI-4 §4 pins it to the DAO file)"
    exit 1
  fi
  u4_others=$(grep -rlE "(test|testWidgets)\('UI4-T1-" test/ | grep -v "test/features/home/home_continue_test.dart" | grep -v "test/data/solved_at_dao_test.dart" || true)
  if [ -n "$u4_others" ]; then
    echo "FAIL: UI4-T1-* declared outside the two pinned files:"
    echo "$u4_others"
    exit 1
  fi
  if grep -rnE "Color\(0x|Colors\." lib/features/; then
    echo "FAIL: raw colour literal under lib/features/ (contract UI-1 §2 D2: tokens only)"
    exit 1
  fi
  if grep -rnE "BackdropFilter|ImageFilter|MaskFilter\.blur|ShaderMask|FragmentShader" lib/features/theme_select/ lib/features/puzzle_select/ lib/features/home/ lib/features/gallery_wall/; then
    echo "FAIL: forbidden filter/shader under theme_select/, puzzle_select/, home/ or gallery_wall/ (contract UI-4 §8, UI-3 C4 rule, extended by ALBUM-1)"
    exit 1
  fi
  for u4_f in test/features/home/home_continue_test.dart test/data/solved_at_dao_test.dart; do
    if ! grep -q "$u4_f" harness/tests.lock; then
      echo "FAIL: $u4_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi

# WORDS-2 branch (contract WORDS-2 §7): the final
# Level 1 word sentences locked into the pipeline
# (45 replaced sentences + the a1p10 Met fix + Q3
# checks V1-V4 in the validator). Checks, exactly as
# the contract defines them:
#   - the step's files exist (contract, the new Dart
#     test file, the pinned reference file);
#   - every W2-T1-01..04 ID is declared in the Dart
#     test file; every W2-T2-01..05 def is declared
#     in the pipeline test file;
#   - no skipped tests in the new test files;
#   - the validator passes on the real manifest
#     (0 errors, V4 reference lock included);
#   - the pipeline pytest suite is green;
#   - harness/tests.lock carries the new Dart test
#     file.
if [ "$STEP" = "WORDS-2" ]; then
  w2_files="harness/contracts/WORDS-2.md test/data/words_final_content_test.dart content_pipeline/words_final_125.json"
  for w2_f in $w2_files; do
    if [ ! -f "$w2_f" ]; then
      echo "FAIL: $w2_f does not exist"
      exit 1
    fi
  done
  for w2_id in W2-T1-01 W2-T1-02 W2-T1-03 W2-T1-04; do
    if ! grep -q "$w2_id" test/data/words_final_content_test.dart; then
      echo "FAIL: $w2_id missing from words_final_content_test.dart"
      exit 1
    fi
  done
  for w2_def in test_w2_t2_01 test_w2_t2_02 test_w2_t2_03 test_w2_t2_04 test_w2_t2_05; do
    if ! grep -q "def $w2_def" content_pipeline/tests/test_validate_manifest.py; then
      echo "FAIL: $w2_def missing from test_validate_manifest.py"
      exit 1
    fi
  done
  w2_tests="test/data/words_final_content_test.dart content_pipeline/tests/test_validate_manifest.py"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $w2_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(|skipTest\(" $w2_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the WORDS-2 test files:"
    echo "$skip_hits"
    exit 1
  fi
  ci_val=$(python3 content_pipeline/validate_manifest.py content/manifest.json 2>&1) || {
    echo "FAIL: validator does not pass on content/manifest.json:"
    echo "$ci_val"
    exit 1
  }
  if ! (cd content_pipeline && python3 -m pytest tests -q); then
    echo "FAIL: content pipeline pytest suite is not green"
    exit 1
  fi
  if ! grep -q "test/data/words_final_content_test.dart" harness/tests.lock; then
    echo "FAIL: test/data/words_final_content_test.dart missing from harness/tests.lock"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# UI-3.1 branch (contract UI-3.1 §7): the 50%
# artwork box, the 36dp seal on the rendered rect,
# and the gold masterpiece treatment (token,
# double-ring seals, the 2,800ms masterpiece
# ritual under its own 3,000ms cap). Checks,
# exactly as the contract defines them:
#   - the step's lib files, the three new test
#     files, the PERF-05 file and the six §4.3
#     goldens exist;
#   - no skipped tests in the new test files;
#   - every UI31-T1-01..16 test ID is declared
#     exactly once, in its pinned file, and
#     nowhere else under test/;
#   - PERF-05 is declared in the masterpiece perf
#     file;
#   - both CompletionScreen call sites in
#     lib/app.dart pass the asset's own masterpiece
#     flag, and no isMasterpiece literal exists
#     anywhere under lib/ (contract §7(a));
#   - masterpieceGold never styles text in the two
#     feature folders (§7(a): the gold monogram
#     goes through the text theme);
#   - no raw colour literals under lib/features/
#     and no filter/shader under
#     lib/features/completion/ (§7(b));
#   - harness/thresholds.yaml carries the
#     masterpiece ritual cap key;
#   - harness/tests.lock carries the step's test
#     files and goldens;
#   - no hardcoded price in lib (standing gate).
# Erratum of 2026-12-14 (contract §4.4) extends
# this branch: the landscape test file and its two
# goldens join the existence and tests.lock lists,
# UI31-T1-17..20 are declared exactly once in that
# file, and the file joins the pinned set of the
# nowhere-else check. No earlier check is loosened
# or changed.
# Erratum-2 of 2026-12-14 (contract §4.5) extends
# this branch again: UI31-T1-21..23 join the
# exactly-once list of the landscape file,
# UI31-T1-24 is declared exactly once in its own
# file (which joins the existence and tests.lock
# lists and the pinned set of the nowhere-else
# check), and the landscape branch must call the
# pure completionLandscapeBoxSize (its declaration
# plus the call: at least two occurrences of the
# call shape in completion_screen.dart). No
# earlier check is loosened or changed.
if [ "$STEP" = "UI-3.1" ]; then
  # ALBUM-1 (PR #212): masterpiece_gold_test.dart
  # (UI31-T1-05/06/07, the gold treatment on the
  # deleted puzzle-select card) and the two
  # puzzle_select_masterpiece goldens are gone;
  # the gold treatment on the wall is ALB-T1-05/06
  # (verdict 8120412121 item 20).
  u31_files="harness/contracts/UI-3.1.md lib/features/completion/completion_screen.dart lib/theme/paper_fox_tokens.dart test/features/completion/completion_layout_test.dart test/features/completion/completion_masterpiece_test.dart integration_test/perf_masterpiece_test.dart test/goldens/completion_light.png test/goldens/completion_dark.png test/goldens/completion_masterpiece.png test/goldens/completion_masterpiece_dark.png test/features/completion/completion_landscape_test.dart test/goldens/completion_landscape.png test/goldens/completion_masterpiece_landscape.png test/ui/completion_landscape_box_size_test.dart test/features/gallery_wall/gallery_wall_test.dart"
  for u31_f in $u31_files; do
    if [ ! -f "$u31_f" ]; then
      echo "FAIL: $u31_f does not exist"
      exit 1
    fi
  done
  u31_tests="test/features/completion/completion_layout_test.dart test/features/completion/completion_masterpiece_test.dart integration_test/perf_masterpiece_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $u31_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(|skipTest\(" $u31_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the UI-3.1 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for u31_id in 01 02 03 04; do
    u31_n=$(grep -cE "(test|testWidgets)\('UI31-T1-$u31_id" test/features/completion/completion_layout_test.dart || true)
    if [ "$u31_n" != "1" ]; then
      echo "FAIL: UI31-T1-$u31_id declared $u31_n times in completion_layout_test.dart (contract UI-3.1 §4.3: exactly once, in this file)"
      exit 1
    fi
  done
  u31_joined=$(mktemp)
  for u31_jf in test/features/gallery_wall/gallery_wall_test.dart test/features/gallery_wall/gallery_wall_pixel_test.dart; do
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$u31_jf" >> "$u31_joined"
  done
  u31_declared=$(grep -ohE "(test|testWidgets)\([[:space:]]*['\"]ALB-T1-[0-9/]+" "$u31_joined" | sed -E "s/.*['\"]//" | awk -F/ '{ print $1; for (i = 2; i <= NF; i++) print "ALB-T1-" $i }' | sort -u)
  rm -f "$u31_joined"
  for u31_alb in ALB-T1-05 ALB-T1-06; do
    if ! printf '%s\n' "$u31_declared" | grep -qx "$u31_alb"; then
      echo "FAIL: $u31_alb (the ALBUM-1 replacement for UI31-T1-05/06/07) has no test() declaration in the gallery wall test files"
      exit 1
    fi
  done
  for u31_id in 08 09 10 11 12 13 14; do
    u31_n=$(grep -cE "(test|testWidgets)\('UI31-T1-$u31_id" test/features/completion/completion_masterpiece_test.dart || true)
    if [ "$u31_n" != "1" ]; then
      echo "FAIL: UI31-T1-$u31_id declared $u31_n times in completion_masterpiece_test.dart (contract UI-3.1 §4.3: exactly once, in this file)"
      exit 1
    fi
  done
  u31_n=$(grep -cE "(test|testWidgets)\('UI31-T1-15" test/theme/paper_fox_tokens_test.dart || true)
  if [ "$u31_n" != "1" ]; then
    echo "FAIL: UI31-T1-15 declared $u31_n times in paper_fox_tokens_test.dart (contract UI-3.1 §4.3: exactly once, in this file)"
    exit 1
  fi
  u31_n=$(grep -cE "(test|testWidgets)\('UI31-T1-16" test/theme/paper_fox_tokens_dark_test.dart || true)
  if [ "$u31_n" != "1" ]; then
    echo "FAIL: UI31-T1-16 declared $u31_n times in paper_fox_tokens_dark_test.dart (contract UI-3.1 §4.3: exactly once, in this file)"
    exit 1
  fi
  for u31_id in 17 18 19 20; do
    u31_n=$(grep -cE "(test|testWidgets)\('UI31-T1-$u31_id" test/features/completion/completion_landscape_test.dart || true)
    if [ "$u31_n" != "1" ]; then
      echo "FAIL: UI31-T1-$u31_id declared $u31_n times in completion_landscape_test.dart (contract UI-3.1 erratum §4.4: exactly once, in this file)"
      exit 1
    fi
  done
  for u31_id in 21 22 23; do
    u31_n=$(grep -cE "(test|testWidgets)\('UI31-T1-$u31_id" test/features/completion/completion_landscape_test.dart || true)
    if [ "$u31_n" != "1" ]; then
      echo "FAIL: UI31-T1-$u31_id declared $u31_n times in completion_landscape_test.dart (contract UI-3.1 erratum-2 §4.5: exactly once, in this file)"
      exit 1
    fi
  done
  u31_n=$(grep -cE "(test|testWidgets)\('UI31-T1-24" test/ui/completion_landscape_box_size_test.dart || true)
  if [ "$u31_n" != "1" ]; then
    echo "FAIL: UI31-T1-24 declared $u31_n times in completion_landscape_box_size_test.dart (contract UI-3.1 erratum-2 §4.5: exactly once, in this file)"
    exit 1
  fi
  u31_others=$(grep -rlE "(test|testWidgets)\('UI31-T1-" test/ | grep -v "test/features/completion/completion_layout_test.dart" | grep -v "test/features/completion/completion_masterpiece_test.dart" | grep -v "test/theme/paper_fox_tokens_test.dart" | grep -v "test/theme/paper_fox_tokens_dark_test.dart" | grep -v "test/features/completion/completion_landscape_test.dart" | grep -v "test/ui/completion_landscape_box_size_test.dart" || true)
  if [ -n "$u31_others" ]; then
    echo "FAIL: UI31-T1-* declared outside the seven pinned files:"
    echo "$u31_others"
    exit 1
  fi
  if ! grep -q "PERF-05" integration_test/perf_masterpiece_test.dart; then
    echo "FAIL: PERF-05 missing from integration_test/perf_masterpiece_test.dart"
    exit 1
  fi
  u31_calls=$(awk '
    /CompletionScreen\(/ { inblock=1; passed=0 }
    inblock && /\.masterpiece/ { passed=1 }
    inblock && /onPlayAgain/ { if (passed) n++; inblock=0 }
    END { print n+0 }
  ' lib/app.dart)
  if [ "$u31_calls" != "2" ]; then
    echo "FAIL: $u31_calls CompletionScreen call sites pass the asset masterpiece flag in lib/app.dart (contract UI-3.1 §7(a): exactly 2)"
    exit 1
  fi
  if grep -rnE "isMasterpiece:[[:space:]]*(true|false)" lib/; then
    echo "FAIL: hardcoded isMasterpiece literal under lib/ (contract UI-3.1 §7(a): the flag comes from the asset)"
    exit 1
  fi
  if grep -rn "masterpieceGold" lib/features/completion/ lib/features/puzzle_select/ | grep "TextStyle"; then
    echo "FAIL: masterpieceGold used in a TextStyle in the completion/puzzle_select features (contract UI-3.1 §7(a): gold text goes through the text theme)"
    exit 1
  fi
  u31_fn=$(grep -c "completionLandscapeBoxSize(" lib/features/completion/completion_screen.dart || true)
  if [ "$u31_fn" -lt 2 ]; then
    echo "FAIL: completionLandscapeBoxSize( found $u31_fn times in completion_screen.dart (contract UI-3.1 erratum-2 §4.5-B: the declaration plus the landscape branch's call, at least 2)"
    exit 1
  fi
  if ! features_raw_colour_gate; then
    exit 1
  fi
  if grep -rnE "BackdropFilter|ImageFilter|MaskFilter\.blur|ShaderMask|FragmentShader" lib/features/completion/; then
    echo "FAIL: forbidden filter/shader under lib/features/completion/ (contract UI-3.1 §7(b))"
    exit 1
  fi
  if ! grep -qE "^[[:space:]]*ritual_masterpiece_max_ms:" harness/thresholds.yaml; then
    echo "FAIL: ritual_masterpiece_max_ms missing from harness/thresholds.yaml (contract UI-3.1 §0.5)"
    exit 1
  fi
  for u31_f in test/features/completion/completion_layout_test.dart test/features/completion/completion_masterpiece_test.dart integration_test/perf_masterpiece_test.dart test/theme/paper_fox_tokens_test.dart test/theme/paper_fox_tokens_dark_test.dart test/goldens/completion_light.png test/goldens/completion_dark.png test/goldens/completion_masterpiece.png test/goldens/completion_masterpiece_dark.png test/features/completion/completion_landscape_test.dart test/goldens/completion_landscape.png test/goldens/completion_masterpiece_landscape.png test/ui/completion_landscape_box_size_test.dart; do
    if ! grep -q "$u31_f" harness/tests.lock; then
      echo "FAIL: $u31_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# RAMP-1 branch (contract RAMP-1 §7): the mode
# select opens at the grid size of the puzzle's
# position band. Checks, exactly as the contract
# defines them:
#   - the step's three lib files and three new
#     test files exist;
#   - no skipped tests in the three new files;
#   - every RAMP-T1-01..14 ID is declared exactly
#     once, in its pinned §4.1 file (declarations
#     wrap onto the next line in these files, so
#     the count runs on a joined view, the same
#     trick as the engine branch below);
#   - positionInLevel is defined exactly once in
#     lib/, in puzzle_progress.dart;
#   - the computePuzzleCards body calls
#     positionInLevel, no longer counts
#     length + 1 itself, and assigns the card
#     position from that call (body extraction:
#     from the declaration line to the first
#     line that is exactly "}" — the contract's
#     ^} recipe read as a whole line, because
#     the multi-line signature itself contains
#     a line starting with "}" (`}) async {`),
#     which would end the extraction inside the
#     signature; the feat PR records this);
#   - rampDefaultGridSize and RAMP_LEVELS appear
#     in puzzle_progress.dart;
#   - defaultGridSize appears in
#     mode_select_screen.dart and none of the
#     three ramp identifiers do;
#   - harness/tests.lock carries the three new
#     test files.
if [ "$STEP" = "RAMP-1" ]; then
  r1_files="lib/features/puzzle_select/puzzle_progress.dart lib/app.dart lib/features/mode_select/mode_select_screen.dart test/features/puzzle_select/ramp_position_test.dart test/features/mode_select/ramp_mode_select_test.dart test/features/app_shell/ramp_shell_test.dart"
  for r1_f in $r1_files; do
    if [ ! -f "$r1_f" ]; then
      echo "FAIL: $r1_f does not exist"
      exit 1
    fi
  done
  r1_tests="test/features/puzzle_select/ramp_position_test.dart test/features/mode_select/ramp_mode_select_test.dart test/features/app_shell/ramp_shell_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $r1_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $r1_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the RAMP-1 test files:"
    echo "$skip_hits"
    exit 1
  fi
  r1_count() {
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$2" | grep -cE "(test|testWidgets)\([[:space:]]*'RAMP-T1-$1" || true
  }
  for r1_id in 01 02 03 04 07 08 09 12 14; do
    r1_n=$(r1_count "$r1_id" test/features/puzzle_select/ramp_position_test.dart)
    if [ "$r1_n" != "1" ]; then
      echo "FAIL: RAMP-T1-$r1_id declared $r1_n times in ramp_position_test.dart (contract RAMP-1 §4.1: exactly once, in this file)"
      exit 1
    fi
  done
  for r1_id in 05 06 10; do
    r1_n=$(r1_count "$r1_id" test/features/mode_select/ramp_mode_select_test.dart)
    if [ "$r1_n" != "1" ]; then
      echo "FAIL: RAMP-T1-$r1_id declared $r1_n times in ramp_mode_select_test.dart (contract RAMP-1 §4.1: exactly once, in this file)"
      exit 1
    fi
  done
  for r1_id in 11 13; do
    r1_n=$(r1_count "$r1_id" test/features/app_shell/ramp_shell_test.dart)
    if [ "$r1_n" != "1" ]; then
      echo "FAIL: RAMP-T1-$r1_id declared $r1_n times in ramp_shell_test.dart (contract RAMP-1 §4.1: exactly once, in this file)"
      exit 1
    fi
  done
  r1_defs=$(grep -rnE "^[[:space:]]*([A-Za-z_][A-Za-z0-9_<>?,]*[[:space:]]+)+positionInLevel[[:space:]]*\(" lib/ | grep -vE "(^|[^A-Za-z0-9_])(return|await|yield)[[:space:]]+positionInLevel" || true)
  r1_nd=$(printf '%s\n' "$r1_defs" | grep -c "positionInLevel" || true)
  if [ "$r1_nd" != "1" ] || ! printf '%s' "$r1_defs" | grep -q "lib/features/puzzle_select/puzzle_progress.dart"; then
    echo "FAIL: positionInLevel must be defined exactly once in lib/, in puzzle_progress.dart (contract RAMP-1 §7); found:"
    echo "$r1_defs"
    exit 1
  fi
  r1_body=$(awk '/computePuzzleCards\(/ {inbody=1} inbody {print} inbody && /^}$/ {exit}' lib/features/puzzle_select/puzzle_progress.dart)
  if ! printf '%s' "$r1_body" | grep -q "positionInLevel("; then
    echo "FAIL: computePuzzleCards does not call positionInLevel (contract RAMP-1 §7)"
    exit 1
  fi
  if printf '%s' "$r1_body" | grep -qE "length[[:space:]]*\+[[:space:]]*1"; then
    echo "FAIL: computePuzzleCards still counts length + 1 itself (contract RAMP-1 §7)"
    exit 1
  fi
  r1_assign=0
  if printf '%s' "$r1_body" | grep -qE "position:[[:space:]]*positionInLevel\("; then
    r1_assign=1
  else
    r1_var=$(printf '%s' "$r1_body" | grep -oE "[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=[[:space:]]*positionInLevel\(" | head -1 | sed -E 's/[[:space:]]*=.*$//')
    if [ -n "$r1_var" ] && printf '%s' "$r1_body" | grep -qE "position:[[:space:]]*$r1_var([^A-Za-z0-9_]|$)"; then
      r1_assign=1
    fi
  fi
  if [ "$r1_assign" != "1" ]; then
    echo "FAIL: the card position field is not assigned from the positionInLevel call in computePuzzleCards (contract RAMP-1 §7)"
    exit 1
  fi
  if ! grep -q "rampDefaultGridSize" lib/features/puzzle_select/puzzle_progress.dart; then
    echo "FAIL: rampDefaultGridSize missing from puzzle_progress.dart (contract RAMP-1 §7)"
    exit 1
  fi
  if ! grep -q "RAMP_LEVELS" lib/features/puzzle_select/puzzle_progress.dart; then
    echo "FAIL: RAMP_LEVELS missing from puzzle_progress.dart (contract RAMP-1 §7)"
    exit 1
  fi
  if ! grep -q "defaultGridSize" lib/features/mode_select/mode_select_screen.dart; then
    echo "FAIL: defaultGridSize missing from mode_select_screen.dart (contract RAMP-1 §7)"
    exit 1
  fi
  if grep -qE "positionInLevel|rampDefaultGridSize|RAMP_LEVELS" lib/features/mode_select/mode_select_screen.dart; then
    echo "FAIL: a ramp identifier appears in mode_select_screen.dart (contract RAMP-1 §7: the screen never knows the ramp)"
    exit 1
  fi
  for r1_f in test/features/puzzle_select/ramp_position_test.dart test/features/mode_select/ramp_mode_select_test.dart test/features/app_shell/ramp_shell_test.dart; do
    if ! grep -q "$r1_f" harness/tests.lock; then
      echo "FAIL: $r1_f missing from harness/tests.lock"
      exit 1
    fi
  done
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# UI-5 branch (contract UI-5 §7, as remapped by
# ALBUM-1 — API review round 2, verdict
# 8132397490 item 12): the Desk & Folios shelf is
# gone; Home + the gallery wall stand in its
# place. The mapping, assert by assert:
#   - the step's lib files are now home_screen,
#     gallery_wall_screen, wall_layout and
#     wall_glow; theme_progress is kept;
#   - UI5-T1-01..11 (Desk): the Continue half
#     stands as UI4-T1-01/02/03/04/06/10 in
#     home_continue_test.dart and ALB-T1-18 in
#     gallery_wall_test.dart; the Suggested half
#     is dropped (the surface is gone — the
#     reason stands in the classification doc);
#   - UI5-T1-12..24 (folio): the folio/drawer
#     half is dropped; the behaviour that lives
#     on stands as ALB-T1-10/13/16/17/18;
#   - UI5-T1-25 -> ALB-T1-14/19; UI5-T1-27 ->
#     ALB-T1-15; UI5-T1-26 must be classified in
#     the classification doc (it was missed);
#   - UI5-T1-28 is pinned by its shelfDecodeWidth
#     case in gallery_wall_test.dart; UI5-T1-29/30
#     are dropped with reasons, their goldens
#     replaced by the four new wall/Home goldens;
#   - UI5-T1-31, UI5-T2-01/02 and the skip/xfail
#     bans stand unchanged; a UI5-T1 ID may be
#     declared only in its pinned file
#     (focal_asset_test.dart for 31,
#     gallery_wall_test.dart for 28);
#   - PuzzleSelectScreen stays banned in lib/;
#     the completionUsesTwoColumns call is NOT
#     required of the wall/Home (no two-column
#     layout there; completion is UI-3.1's);
#   - the `height < 480` ban and the filter/
#     shader ban stand in theme_select/ and are
#     extended to home/ and gallery_wall/;
#   - the hardcoded 125/25 ban points at the
#     four new lib files and theme_progress;
#   - the raw-colour gate, the price ban, the
#     manifest validator and the pytest suite
#     stand, with the new file lists;
#   - harness/tests.lock carries the new test
#     files and the four new goldens.
if [ "$STEP" = "UI-5" ]; then
  u5_files="lib/features/home/home_screen.dart lib/features/gallery_wall/gallery_wall_screen.dart lib/features/gallery_wall/wall_layout.dart lib/features/gallery_wall/wall_glow.dart lib/features/theme_select/theme_progress.dart test/features/home/home_continue_test.dart test/features/gallery_wall/gallery_wall_test.dart test/services/focal_asset_test.dart test/goldens/gallery_wall_owned_dark.png test/goldens/gallery_wall_unowned_dark.png test/goldens/gallery_wall_masterpiece_dark.png test/goldens/home_dark.png"
  for u5_f in $u5_files; do
    if [ ! -f "$u5_f" ]; then
      echo "FAIL: $u5_f does not exist"
      exit 1
    fi
  done
  u5_tests="test/features/home/home_continue_test.dart test/features/gallery_wall/gallery_wall_test.dart test/services/focal_asset_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $u5_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $u5_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the UI-5 test files:"
    echo "$skip_hits"
    exit 1
  fi
  if grep -nE "pytest\.mark\.skip|pytest\.skip\(|xfail" content_pipeline/tests/test_validate_manifest.py; then
    echo "FAIL: skip/xfail found in the pipeline test file (contract UI-5 §7)"
    exit 1
  fi
  u5_count() {
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$2" | grep -cE "(test|testWidgets)\([[:space:]]*'$1" || true
  }
  # The Desk Continue half: UI4-T1-01/02/03/04/
  # 06/10, exactly once each, in
  # home_continue_test.dart.
  for u5_id in 01 02 03 04 06 10; do
    u5_n=$(u5_count "UI4-T1-$u5_id" test/features/home/home_continue_test.dart)
    if [ "$u5_n" != "1" ]; then
      echo "FAIL: UI4-T1-$u5_id declared $u5_n times in home_continue_test.dart (the UI5-T1-01..11 Continue mapping: exactly once, in this file)"
      exit 1
    fi
  done
  # The behaviour that lives on, on the wall:
  # ALB-T1-10/13/14/15/16/17/18/19, each declared
  # at least once across the wall test files and
  # the shell test (ALB-T1-18 stands in
  # vintage_shell_test.dart).
  u5_wall_joined=$(mktemp)
  for u5_jf in test/features/gallery_wall/gallery_wall_test.dart test/features/gallery_wall/gallery_wall_pixel_test.dart test/features/vintage_play/vintage_shell_test.dart; do
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$u5_jf" >> "$u5_wall_joined"
  done
  u5_declared=$(grep -ohE "(test|testWidgets)\([[:space:]]*['\"]ALB-T1-[0-9/]+" "$u5_wall_joined" | sed -E "s/.*['\"]//" | awk -F/ '{ print $1; for (i = 2; i <= NF; i++) print "ALB-T1-" $i }' | sort -u)
  rm -f "$u5_wall_joined"
  for u5_alb in ALB-T1-10 ALB-T1-13 ALB-T1-14 ALB-T1-15 ALB-T1-16 ALB-T1-17 ALB-T1-18 ALB-T1-19; do
    if ! printf '%s\n' "$u5_declared" | grep -qx "$u5_alb"; then
      echo "FAIL: $u5_alb (the UI-5 folio/surface mapping) has no test() declaration in the wall test files"
      exit 1
    fi
  done
  # UI5-T1-28: pinned by its shelfDecodeWidth
  # case, exactly once, in gallery_wall_test.dart.
  u5_n=$(u5_count "UI5-T1-28" test/features/gallery_wall/gallery_wall_test.dart)
  if [ "$u5_n" != "1" ]; then
    echo "FAIL: UI5-T1-28 declared $u5_n times in gallery_wall_test.dart (expected exactly once, pinning shelfDecodeWidth)"
    exit 1
  fi
  if ! grep -q "shelfDecodeWidth" test/features/gallery_wall/gallery_wall_test.dart; then
    echo "FAIL: shelfDecodeWidth is not exercised in gallery_wall_test.dart (UI5-T1-28)"
    exit 1
  fi
  # UI5-T1-31 stands unchanged in
  # focal_asset_test.dart.
  u5_n=$(u5_count "UI5-T1-31" test/services/focal_asset_test.dart)
  if [ "$u5_n" != "1" ]; then
    echo "FAIL: UI5-T1-31 declared $u5_n times in focal_asset_test.dart (contract UI-5 §4.1: exactly once, in this file)"
    exit 1
  fi
  u5_stray=$(grep -rl "UI5-T1-" test/ | grep -vE "^test/features/gallery_wall/gallery_wall_test\.dart$" | grep -vE "^test/services/focal_asset_test\.dart$" || true)
  if [ -n "$u5_stray" ]; then
    echo "FAIL: a UI5-T1-* ID appears outside its pinned files:"
    echo "$u5_stray"
    exit 1
  fi
  # UI5-T1-26 (and UI5-T1-16) must be CLASSIFIED:
  # round 1's table missed both.
  for u5_cls in UI5-T1-16 UI5-T1-26; do
    if ! grep -q "$u5_cls" harness/ALBUM-1-test-case-classification.md; then
      echo "FAIL: $u5_cls is not classified in harness/ALBUM-1-test-case-classification.md (verdict 8132397490 item 12)"
      exit 1
    fi
  done
  for u5_t2 in UI5-T2-01 UI5-T2-02; do
    if ! grep -q "$u5_t2" content_pipeline/tests/test_validate_manifest.py; then
      echo "FAIL: $u5_t2 missing from test_validate_manifest.py (contract UI-5 §4.1)"
      exit 1
    fi
  done
  if grep -rn "PuzzleSelectScreen" lib/; then
    echo "FAIL: PuzzleSelectScreen still appears in lib/ (contract UI-5 §7: the replacement is total)"
    exit 1
  fi
  if grep -rn "height < 480" lib/features/theme_select/ lib/features/home/ lib/features/gallery_wall/; then
    echo "FAIL: the literal condition 'height < 480' appears in theme_select/, home/ or gallery_wall/ (contract UI-5 §7: never copy the predicate)"
    exit 1
  fi
  if ! features_raw_colour_gate; then
    exit 1
  fi
  if grep -rnE "BackdropFilter|ImageFilter|MaskFilter\.blur|ShaderMask|FragmentShader" lib/features/theme_select/ lib/features/home/ lib/features/gallery_wall/; then
    echo "FAIL: filter/shader token under theme_select/, home/ or gallery_wall/ (contract UI-5 §2.1, extended by ALBUM-1)"
    exit 1
  fi
  u5_hard=$( { grep -nE "\b(125|25)\b" lib/features/home/home_screen.dart lib/features/gallery_wall/gallery_wall_screen.dart lib/features/gallery_wall/wall_layout.dart lib/features/gallery_wall/wall_glow.dart lib/features/theme_select/theme_progress.dart || true; } | grep -vE ":[[:space:]]*//" || true)
  if [ -n "$u5_hard" ]; then
    echo "FAIL: hardcoded 125/25 in the UI-5 lib files outside comment lines (contract UI-5 §7/X3):"
    echo "$u5_hard"
    exit 1
  fi
  for u5_f in test/features/home/home_continue_test.dart test/features/gallery_wall/gallery_wall_test.dart test/services/focal_asset_test.dart test/goldens/gallery_wall_owned_dark.png test/goldens/gallery_wall_unowned_dark.png test/goldens/gallery_wall_masterpiece_dark.png test/goldens/home_dark.png; do
    if ! grep -q "$u5_f" harness/tests.lock; then
      echo "FAIL: $u5_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  u5_val=$(python3 content_pipeline/validate_manifest.py content/manifest.json 2>&1) || {
    echo "FAIL: validator does not pass on content/manifest.json:"
    echo "$u5_val"
    exit 1
  }
  if ! (cd content_pipeline && python3 -m pytest tests -q); then
    echo "FAIL: content pipeline pytest suite is not green"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# UI-2 branch (contract UI-2 §6): dark token set +
# theme switch + Settings screen. Checks:
#   - the step's lib files and the five new test
#     files exist;
#   - no skipped tests in the five test files;
#   - every UI2-T1..T5 test ID of the contract is
#     declared in its test file;
#   - no raw colour literals under lib/features/
#     (the UI-1 grep gate, settings included);
#   - no SystemChrome under lib/features/
#     (contract UI-2 §2 D4: bars follow the theme,
#     never imperative calls from a feature);
#   - both entry points call loadInitialThemeMode
#     before runApp (contract UI-2 §2 D2);
#   - harness/tests.lock carries all five files;
#   - no hardcoded price in lib (standing gate).
if [ "$STEP" = "UI-2" ]; then
  ui2_files="lib/theme/paper_fox_tokens.dart lib/theme/paper_fox_theme.dart lib/theme/theme_mode_store.dart lib/features/settings/settings_screen.dart lib/features/home/home_screen.dart lib/features/gallery_wall/gallery_wall_screen.dart lib/features/jigsaw_play/jigsaw_board_painter.dart lib/app.dart lib/main.dart lib/main_fake_store.dart test/theme/paper_fox_tokens_dark_test.dart test/theme/theme_invariance_test.dart test/features/settings/settings_screen_test.dart test/app_shell/theme_mode_startup_test.dart test/theme/ui2_dark_goldens_test.dart"
  for ui2_f in $ui2_files; do
    if [ ! -f "$ui2_f" ]; then
      echo "FAIL: $ui2_f does not exist"
      exit 1
    fi
  done
  ui2_tests="test/theme/paper_fox_tokens_dark_test.dart test/theme/theme_invariance_test.dart test/features/settings/settings_screen_test.dart test/app_shell/theme_mode_startup_test.dart test/theme/ui2_dark_goldens_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $ui2_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $ui2_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the UI-2 test files:"
    echo "$skip_hits"
    exit 1
  fi
  for ui2_id in UI2-T1-01 UI2-T1-02 UI2-T1-03 UI2-T1-04 UI2-T1-05 UI2-T1-06 UI2-T1-07 UI2-T1-08 UI2-T1-09 UI2-T1-10 UI2-T1-11 UI2-T1-12 UI2-T1-13 UI2-T1-14 UI2-T1-15 UI2-T1-16 UI2-T1-17 UI2-T1-18 UI2-T1-19 UI2-T1-20 UI2-T1-21 UI2-T1-22 UI2-T1-23 UI2-T1-24 UI2-T1-25 UI2-T1-26 UI2-T1-27; do
    if ! grep -q "$ui2_id" test/theme/paper_fox_tokens_dark_test.dart; then
      echo "FAIL: $ui2_id missing from paper_fox_tokens_dark_test.dart"
      exit 1
    fi
  done
  for ui2_id in UI2-T2-01 UI2-T2-02 UI2-T2-03 UI2-T2-04 UI2-T2-05 UI2-T2-06 UI2-T2-07 UI2-T2-08 UI2-T2-09 UI2-T2-10 UI2-T2-11 UI2-T2-12; do
    if ! grep -q "$ui2_id" test/theme/theme_invariance_test.dart; then
      echo "FAIL: $ui2_id missing from theme_invariance_test.dart"
      exit 1
    fi
  done
  for ui2_id in UI2-T3-01 UI2-T3-02 UI2-T3-03 UI2-T3-04 UI2-T3-05 UI2-T3-06 UI2-T3-07 UI2-T3-08 UI2-T3-09; do
    if ! grep -q "$ui2_id" test/features/settings/settings_screen_test.dart; then
      echo "FAIL: $ui2_id missing from settings_screen_test.dart"
      exit 1
    fi
  done
  for ui2_id in UI2-T4-01 UI2-T4-02 UI2-T4-03 UI2-T4-04 UI2-T4-05 UI2-T4-06 UI2-T4-07 UI2-T4-08 UI2-T4-09 UI2-T4-10 UI2-T4-11 UI2-T4-12; do
    if ! grep -q "$ui2_id" test/app_shell/theme_mode_startup_test.dart; then
      echo "FAIL: $ui2_id missing from theme_mode_startup_test.dart"
      exit 1
    fi
  done
  for ui2_id in UI2-T5-01 UI2-T5-02 UI2-T5-03 UI2-T5-04 UI2-T5-05 UI2-T5-06 UI2-T5-07 UI2-T5-08 UI2-T5-09 UI2-T5-10 UI2-T5-11 UI2-T5-12 UI2-T5-13; do
    if ! grep -q "$ui2_id" test/theme/ui2_dark_goldens_test.dart; then
      echo "FAIL: $ui2_id missing from ui2_dark_goldens_test.dart"
      exit 1
    fi
  done
  if grep -rnE "Color\(0x|Colors\." lib/features/; then
    echo "FAIL: raw colour literal under lib/features/ (contract UI-1 §2 D2: tokens only)"
    exit 1
  fi
  if grep -rn "SystemChrome" lib/features/; then
    echo "FAIL: SystemChrome under lib/features/ (contract UI-2 §2 D4)"
    exit 1
  fi
  for main_f in lib/main.dart lib/main_fake_store.dart; do
    load_line=$(grep -n "loadInitialThemeMode(" "$main_f" | head -1 | cut -d: -f1)
    run_line=$(grep -n "runApp(" "$main_f" | head -1 | cut -d: -f1)
    if [ -z "$load_line" ] || [ -z "$run_line" ] || [ "$load_line" -ge "$run_line" ]; then
      echo "FAIL: $main_f must call loadInitialThemeMode before runApp (contract UI-2 §2 D2)"
      exit 1
    fi
  done
  for ui2_f in $ui2_tests; do
    if ! grep -q "$ui2_f" harness/tests.lock; then
      echo "FAIL: $ui2_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# SOUND-1 branch (contract SOUND-1 §7.3): the
# sound layer. Checks, exactly as the contract
# defines them:
#   1. the 13 release assets exist at their
#      pinned §2.7.2 paths;
#   2. pubspec.yaml carries the exact pin line
#      `audioplayers: 6.8.1` and both asset
#      directory declarations;
#   3. harness/thresholds.yaml carries
#      `audio_assets_max_mb: 35`;
#   4. the total bytes of assets/audio/
#      (lufs_report.txt excluded) stay at or
#      under 35 MB;
#   5. lufs_report.txt: exactly 10 `music` lines
#      with integrated LUFS in [-21, -19] and
#      exactly 3 `sfx` lines with durations in
#      the §2.7.3 ranges;
#   6. exactly one playPlace() call in
#      jigsaw_play_screen.dart, exactly one
#      playCompletion( call in
#      completion_screen.dart, and no
#      package:audioplayers import anywhere
#      outside lib/services/;
#   7. every SOUND-T1-01..36 ID is declared
#      exactly once, in its pinned §4.1 file
#      (the joined-line count, as the RAMP-1
#      branch).
if [ "$STEP" = "SOUND-1" ]; then
  s1_assets="assets/audio/music/bach-goldberg-aria.ogg assets/audio/music/bach-prelude-bwv846.ogg assets/audio/music/beethoven-pathetique-2.ogg assets/audio/music/chopin-nocturne-em-op72.ogg assets/audio/music/chopin-op37-no1.ogg assets/audio/music/chopin-op55-no1.ogg assets/audio/music/chopin-op9-no2.ogg assets/audio/music/liszt-consolation-3.ogg assets/audio/music/satie-gymnopedie-1.ogg assets/audio/music/schumann-traumerei.ogg assets/audio/sfx/p1_place.ogg assets/audio/sfx/c2_complete.ogg assets/audio/sfx/m1_masterpiece.ogg"
  for s1_f in $s1_assets; do
    if [ ! -f "$s1_f" ]; then
      echo "FAIL: $s1_f does not exist (contract SOUND-1 §7.3 item 1)"
      exit 1
    fi
  done
  if ! grep -qE "^  audioplayers: 6\.8\.1$" pubspec.yaml; then
    echo "FAIL: pubspec.yaml does not carry the exact line 'audioplayers: 6.8.1' (contract SOUND-1 §7.3 item 2)"
    exit 1
  fi
  for s1_dir in "assets/audio/music/" "assets/audio/sfx/"; do
    if ! grep -qF -- "- $s1_dir" pubspec.yaml; then
      echo "FAIL: pubspec.yaml does not declare $s1_dir (contract SOUND-1 §7.3 item 2)"
      exit 1
    fi
  done
  if ! grep -qE "^audio_assets_max_mb: 35([[:space:]]|$)" harness/thresholds.yaml; then
    echo "FAIL: harness/thresholds.yaml does not carry 'audio_assets_max_mb: 35' (contract SOUND-1 §7.3 item 3)"
    exit 1
  fi
  s1_total=$(find assets/audio -type f ! -name lufs_report.txt -exec stat -c %s {} + | awk '{s += $1} END {print s}')
  if [ "$s1_total" -gt 35000000 ]; then
    echo "FAIL: assets/audio totals $s1_total bytes, over the 35 MB cap (contract SOUND-1 §7.3 item 4)"
    exit 1
  fi
  s1_report="assets/audio/lufs_report.txt"
  if [ ! -f "$s1_report" ]; then
    echo "FAIL: $s1_report does not exist (contract SOUND-1 §7.3 item 5)"
    exit 1
  fi
  s1_music_lines=$(grep -cE "^music [a-z0-9-]+\.ogg lufs -?[0-9]+\.[0-9][0-9]$" "$s1_report" || true)
  if [ "$s1_music_lines" != "10" ]; then
    echo "FAIL: $s1_report has $s1_music_lines well-formed music lines, expected 10 (contract SOUND-1 §7.3 item 5)"
    exit 1
  fi
  while IFS= read -r s1_line; do
    s1_v=$(printf '%s' "$s1_line" | awk '{print $4}')
    s1_ok=$(awk -v v="$s1_v" 'BEGIN { print (v >= -21 && v <= -19) ? 1 : 0 }')
    if [ "$s1_ok" != "1" ]; then
      echo "FAIL: $s1_report line '$s1_line' has LUFS outside [-21, -19] (contract SOUND-1 §7.3 item 5)"
      exit 1
    fi
  done <<EOFS1
$(grep -E "^music " "$s1_report")
EOFS1
  s1_sfx_lines=$(grep -cE "^sfx [a-z0-9_]+\.ogg duration [0-9]+\.[0-9][0-9][0-9]$" "$s1_report" || true)
  if [ "$s1_sfx_lines" != "3" ]; then
    echo "FAIL: $s1_report has $s1_sfx_lines well-formed sfx lines, expected 3 (contract SOUND-1 §7.3 item 5)"
    exit 1
  fi
  s1_dur() {
    grep -E "^sfx $1 duration " "$s1_report" | awk '{print $4}'
  }
  s1_p1=$(s1_dur "p1_place.ogg")
  s1_c2=$(s1_dur "c2_complete.ogg")
  s1_m1=$(s1_dur "m1_masterpiece.ogg")
  s1_p1_ok=$(awk -v v="$s1_p1" 'BEGIN { print (v >= 0.228 && v <= 0.328) ? 1 : 0 }')
  s1_c2_ok=$(awk -v v="$s1_c2" 'BEGIN { print (v >= 3.735 && v <= 3.835) ? 1 : 0 }')
  s1_m1_ok=$(awk -v v="$s1_m1" 'BEGIN { print (v >= 3.735 && v <= 3.835) ? 1 : 0 }')
  if [ "$s1_p1_ok" != "1" ] || [ "$s1_c2_ok" != "1" ] || [ "$s1_m1_ok" != "1" ]; then
    echo "FAIL: $s1_report sfx durations out of range (p1=$s1_p1 c2=$s1_c2 m1=$s1_m1; contract SOUND-1 §7.3 item 5)"
    exit 1
  fi
  s1_pp=$(grep -c "playPlace()" lib/features/jigsaw_play/jigsaw_play_screen.dart || true)
  if [ "$s1_pp" != "1" ]; then
    echo "FAIL: playPlace() appears $s1_pp times in jigsaw_play_screen.dart, expected exactly 1 (contract SOUND-1 §7.3 item 6)"
    exit 1
  fi
  s1_pc=$(grep -c "playCompletion(" lib/features/completion/completion_screen.dart || true)
  if [ "$s1_pc" != "1" ]; then
    echo "FAIL: playCompletion( appears $s1_pc times in completion_screen.dart, expected exactly 1 (contract SOUND-1 §7.3 item 6)"
    exit 1
  fi
  s1_imports=$(grep -rl "import 'package:audioplayers" lib/ | grep -v "^lib/services/" || true)
  if [ -n "$s1_imports" ]; then
    echo "FAIL: package:audioplayers imported outside lib/services/:"
    echo "$s1_imports"
    exit 1
  fi
  s1_count() {
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$2" | grep -cE "(test|testWidgets)\([[:space:]]*'SOUND-T1-$1" || true
  }
  s1_check_ids() {
    s1_file="$1"; shift
    for s1_id in "$@"; do
      s1_n=$(s1_count "$s1_id" "$s1_file")
      if [ "$s1_n" != "1" ]; then
        echo "FAIL: SOUND-T1-$s1_id declared $s1_n times in $s1_file (contract SOUND-1 §7.3 item 7: exactly once, in this file)"
        exit 1
      fi
    done
  }
  s1_check_ids test/services/sound_service_test.dart 25 26 27 28 29 30 31 32 34 35 36
  s1_check_ids test/services/sound_settings_store_test.dart 22 33
  s1_check_ids test/features/jigsaw_play/sound_hook_test.dart 01 02 03 04 05 06 07
  s1_check_ids test/features/word_play/sound_hook_test.dart 08 09
  s1_check_ids test/features/completion/sound_chime_test.dart 10 11 12 13 14 15 16
  s1_check_ids test/features/settings/sound_toggles_test.dart 17
  s1_check_ids test/app_shell/sound_startup_test.dart 18 19 20 21 23 24
  for s1_f in test/services/sound_service_test.dart test/services/sound_settings_store_test.dart test/features/jigsaw_play/sound_hook_test.dart test/features/word_play/sound_hook_test.dart test/features/completion/sound_chime_test.dart test/features/settings/sound_toggles_test.dart test/app_shell/sound_startup_test.dart; do
    if ! grep -q "$s1_f" harness/tests.lock; then
      echo "FAIL: $s1_f missing from harness/tests.lock"
      exit 1
    fi
  done
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# SPLASH branch (contract SPLASH §2/§5): the PaperFoxtail intro.
# Checks:
#   - the files of contract §1 (splash lib, shell and entry points, sting asset, splash data, the two §4 test files) and the contract exist;
#   - the raw-colour gate with its two named alpha-mask exceptions
#     (features_raw_colour_gate above);
#   - both named alpha-mask lines are present, exactly once each, in
#     lib/features/splash/paperfox_splash.dart;
#   - no package:audioplayers import under lib/features/ (the splash
#     sound goes through lib/services/splash_sound.dart);
#   - no hardcoded price in lib (standing S3 gate).
if [ "$STEP" = "SPLASH" ]; then
  sp_files="lib/features/splash/paperfox_splash.dart lib/features/splash/splash_gate.dart lib/services/splash_sound.dart lib/services/splash_settings_store.dart assets/audio/sfx/splash_sting_a.ogg assets/splash/splash_v11.json lib/app.dart lib/main.dart lib/main_fake_store.dart test/features/splash/splash_gate_test.dart test/app_shell/splash_shell_test.dart"
  for sp_f in $sp_files; do
    if [ ! -f "$sp_f" ]; then
      echo "FAIL: $sp_f does not exist (contract SPLASH §1)"
      exit 1
    fi
  done
  # Each SPLASH-T1 ID is declared exactly once, in its §4 file.
  sp_check_ids() {
    sp_file="$1"; shift
    for sp_id in "$@"; do
      sp_n=$(grep -c "'SPLASH-T1-$sp_id " "$sp_file" || true)
      if [ "$sp_n" != "1" ]; then
        echo "FAIL: SPLASH-T1-$sp_id declared $sp_n times in $sp_file (contract SPLASH §4: exactly once, in this file)"
        exit 1
      fi
    done
  }
  sp_check_ids test/features/splash/splash_gate_test.dart 02 03 04 05
  sp_check_ids test/app_shell/splash_shell_test.dart 01 06 07
  if ! features_raw_colour_gate; then
    exit 1
  fi
  for sp_named in "$splash_mask_white" "$splash_mask_clear"; do
    sp_n=$(grep -cFx -- "$sp_named" "$splash_mask_file" || true)
    if [ "${sp_n:-0}" -ne 1 ]; then
      echo "FAIL: named alpha-mask line found $sp_n times in $splash_mask_file (contract SPLASH §2: exactly once):"
      echo "$sp_named"
      exit 1
    fi
  done
  if grep -rn "package:audioplayers" lib/features/; then
    echo "FAIL: package:audioplayers imported under lib/features/ (contract SPLASH §2: sound goes through lib/services/)"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# MENU-1 branch (contract MENU-1 §7.3): the home
# Menu (hamburger + Menu page: Store / Sound /
# Setting / Privacy), the Sound surface with the
# Piece Snap Feedback control, the Menu store,
# and the platform seams (haptics, wakelock,
# external links, app info). Checks, exactly the
# nine items of §7.3:
#   1. the new files of §7.3 exist (the contract
#      itself is checked at the head of this
#      script);
#   2. pubspec.yaml carries the exact line
#      'url_launcher: 6.3.3' (mark (a));
#   3. theme_select_screen.dart: the three old
#      callbacks and Icons.settings are gone;
#      onMenuSelected and the "Menu" semantics
#      label stand;
#   4. settings_screen.dart: the music/sound
#      toggle keys are gone (Q2); sound_screen.dart
#      carries each key exactly once;
#   5. sound_screen.dart: the three pinned strings
#      of §2.4.4/§2.4.5 stand exactly once each;
#   6. only lib/services/ imports url_launcher
#      (mark (a));
#   7. menu_settings_store.dart declares the
#      snap_feedback and keep_screen_on keys
#      exactly once each; no new MENU-1 file
#      re-declares splash_seen (§0.4(b): one key,
#      owned by SPLASH);
#   8. every MENU-T1-01..52 ID is declared
#      exactly once, in its §4.1 file;
#   9. playPlace() still appears exactly once in
#      jigsaw_play_screen.dart (the SOUND-1 call
#      point is unchanged).
if [ "$STEP" = "MENU-1" ]; then
  mn_files="lib/features/menu/menu_screen.dart lib/features/menu/sound_screen.dart lib/features/menu/menu_store_screen.dart lib/features/menu/menu_disc_button.dart lib/services/menu_settings_store.dart lib/services/haptics_service.dart lib/services/wakelock_service.dart lib/services/external_link_service.dart lib/services/app_info_service.dart"
  for mn_f in $mn_files; do
    if [ ! -f "$mn_f" ]; then
      echo "FAIL: $mn_f does not exist (contract MENU-1 §7.3 item 1)"
      exit 1
    fi
  done
  if ! grep -qE "^  url_launcher: 6\.3\.3$" pubspec.yaml; then
    echo "FAIL: pubspec.yaml does not carry the exact line 'url_launcher: 6.3.3' (contract MENU-1 §7.3 item 2)"
    exit 1
  fi
  # ALBUM-1 (PR #212): the home surface is
  # HomeScreen now, and the wall carries a Menu
  # of its own; both are checked for item 3.
  mn_ts="lib/features/home/home_screen.dart"
  mn_wall="lib/features/gallery_wall/gallery_wall_screen.dart"
  for mn_gone in onStoreSelected onPrivacySelected onSettingsSelected Icons.settings; do
    if grep -q "$mn_gone" "$mn_ts"; then
      echo "FAIL: $mn_gone still stands in $mn_ts (contract MENU-1 §7.3 item 3)"
      exit 1
    fi
    if grep -q "$mn_gone" "$mn_wall"; then
      echo "FAIL: $mn_gone still stands in $mn_wall (contract MENU-1 §7.3 item 3, extended to the wall by verdict 8132397490 item 13)"
      exit 1
    fi
  done
  if ! grep -q "onMenuSelected" "$mn_ts"; then
    echo "FAIL: onMenuSelected missing from $mn_ts (contract MENU-1 §7.3 item 3)"
    exit 1
  fi
  if ! grep -q "'Menu'" "$mn_ts"; then
    echo "FAIL: the 'Menu' semantics label is missing from $mn_ts (contract MENU-1 §7.3 item 3)"
    exit 1
  fi
  if ! grep -q "onMenuSelected" "$mn_wall"; then
    echo "FAIL: onMenuSelected missing from $mn_wall (ALBUM-1: the wall header carries the Menu)"
    exit 1
  fi
  if ! grep -q "'Menu'" "$mn_wall"; then
    echo "FAIL: the 'Menu' semantics label is missing from $mn_wall (ALBUM-1: the wall header carries the Menu)"
    exit 1
  fi
  mn_ss="lib/features/settings/settings_screen.dart"
  mn_snd="lib/features/menu/sound_screen.dart"
  for mn_key in settings-music-toggle settings-sound-toggle; do
    if grep -q "$mn_key" "$mn_ss"; then
      echo "FAIL: $mn_key still stands in $mn_ss (contract MENU-1 §7.3 item 4, Q2)"
      exit 1
    fi
    mn_n=$(grep -c "$mn_key" "$mn_snd" || true)
    if [ "$mn_n" != "1" ]; then
      echo "FAIL: $mn_key appears $mn_n times in $mn_snd, expected exactly 1 (contract MENU-1 §7.3 item 4)"
      exit 1
    fi
  done
  for mn_str in "Piece Snap Feedback" "Sound effects are currently muted" "This device has no vibration motor"; do
    mn_n=$(grep -cF "$mn_str" "$mn_snd" || true)
    if [ "$mn_n" != "1" ]; then
      echo "FAIL: '$mn_str' appears $mn_n times in $mn_snd, expected exactly 1 (contract MENU-1 §7.3 item 5)"
      exit 1
    fi
  done
  mn_imports=$(grep -rl "package:url_launcher" lib/ | grep -v "^lib/services/" || true)
  if [ -n "$mn_imports" ]; then
    echo "FAIL: package:url_launcher imported outside lib/services/ (contract MENU-1 §7.3 item 6):"
    echo "$mn_imports"
    exit 1
  fi
  mn_store="lib/services/menu_settings_store.dart"
  for mn_decl in "snapFeedbackSettingKey = 'snap_feedback'" "keepScreenOnSettingKey = 'keep_screen_on'"; do
    mn_n=$(grep -cF "$mn_decl" "$mn_store" || true)
    if [ "$mn_n" != "1" ]; then
      echo "FAIL: declaration '$mn_decl' appears $mn_n times in $mn_store, expected exactly 1 (contract MENU-1 §7.3 item 7)"
      exit 1
    fi
  done
  if grep -rn "splash_seen" $mn_files; then
    echo "FAIL: a new MENU-1 file re-declares splash_seen (contract MENU-1 §7.3 item 7: the key stays SPLASH's alone)"
    exit 1
  fi
  mn_count() {
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$2" | grep -cE "(test|testWidgets)\([[:space:]]*'MENU-T1-$1" || true
  }
  mn_check_ids() {
    mn_file="$1"; shift
    for mn_id in "$@"; do
      mn_n=$(mn_count "$mn_id" "$mn_file")
      if [ "$mn_n" != "1" ]; then
        echo "FAIL: MENU-T1-$mn_id declared $mn_n times in $mn_file (contract MENU-1 §7.3 item 8: exactly once, in this file)"
        exit 1
      fi
    done
  }
  mn_check_ids test/features/menu/menu_home_test.dart 01 02 03 04 05 06
  mn_check_ids test/features/menu/menu_screen_test.dart 07 08 09 10 11 12 46 47 48 51
  mn_check_ids test/features/menu/sound_screen_test.dart 13 14 15 16 17 18 19 20
  mn_check_ids test/features/menu/menu_store_test.dart 21 22 23 24 25
  mn_check_ids test/features/menu/settings_menu_test.dart 26 27 28 29 30 31
  mn_check_ids test/app_shell/menu_shell_test.dart 32 33 34 35 36 37 38 39 40 49 50 52
  mn_check_ids test/features/jigsaw_play/snap_feedback_test.dart 41 42 43 44 45
  mn_pp=$(grep -c "playPlace()" lib/features/jigsaw_play/jigsaw_play_screen.dart || true)
  if [ "$mn_pp" != "1" ]; then
    echo "FAIL: playPlace() appears $mn_pp times in jigsaw_play_screen.dart, expected exactly 1 (contract MENU-1 §7.3 item 9)"
    exit 1
  fi
  for mn_f in test/features/menu/menu_home_test.dart test/features/menu/menu_screen_test.dart test/features/menu/sound_screen_test.dart test/features/menu/menu_store_test.dart test/features/menu/settings_menu_test.dart test/app_shell/menu_shell_test.dart test/features/jigsaw_play/snap_feedback_test.dart test/goldens/menu.png test/goldens/menu_dark.png test/goldens/menu_store.png test/goldens/menu_store_dark.png test/goldens/sound.png test/goldens/sound_dark.png; do
    if ! grep -q "$mn_f" harness/tests.lock; then
      echo "FAIL: $mn_f missing from harness/tests.lock"
      exit 1
    fi
  done
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# SNAP-1 branch (contract SNAP-1 §7): the native snap
# haptic + repeatable P1 erratum. Fake tests cannot
# prove a motor or a speaker; §6.2 on the A23 decides
# the result. This gate pins the mechanism's shape.
if [ "$STEP" = "SNAP-1" ]; then
  sn_fail() { echo "FAIL: $1 (contract SNAP-1 §7)"; exit 1; }
  sn_manifest="android/app/src/main/AndroidManifest.xml"
  sn_n=$(grep -c 'android.permission.VIBRATE' "$sn_manifest" || true)
  [ "$sn_n" = "1" ] || sn_fail "VIBRATE stands $sn_n times in $sn_manifest, expected exactly 1"
  grep -q '"android.permission.VIBRATE"' tool/check_release_aab.sh || sn_fail "check_release_aab.sh expected_perms must carry android.permission.VIBRATE"
  grep -q "exactly 5" tool/check_release_aab.sh || sn_fail "check_release_aab.sh must say exactly 5 permissions (contract NO-ANALYTICS-1 section 0.4, Paul section 0 on PR #181 head 4d4eb513)"
  if grep -q "exactly 7" tool/check_release_aab.sh; then sn_fail "check_release_aab.sh still says exactly 7"; fi
  if grep -q "exactly 6" tool/check_release_aab.sh; then sn_fail "check_release_aab.sh still says exactly 6"; fi
  sn_kt="android/app/src/main/kotlin/com/paperfox/game_puzzle/MainActivity.kt"
  grep -q "snapHaptic" lib/services/haptics_service.dart || sn_fail "snapHaptic missing from haptics_service.dart"
  grep -q "snapHaptic" "$sn_kt" || sn_fail "snapHaptic missing from MainActivity.kt"
  # Opus test verdict recommendation (issue #2
  # 7816394635): no second road to the channel.
  sn_files=$(grep -rl "snapHaptic" lib/ | sort)
  [ "$sn_files" = "lib/services/haptics_service.dart" ] || sn_fail "snapHaptic in lib/ must stand only in lib/services/haptics_service.dart, found: $sn_files"
  grep -q "VibrationAttributes.USAGE_TOUCH" "$sn_kt" || sn_fail "MainActivity.kt must use VibrationAttributes.USAGE_TOUCH (API 33+)"
  grep -q "USAGE_ASSISTANCE_SONIFICATION" "$sn_kt" || sn_fail "MainActivity.kt must use USAGE_ASSISTANCE_SONIFICATION (API 24-32)"
  if grep -rn "HapticFeedback.lightImpact" lib/ > /dev/null; then sn_fail "HapticFeedback.lightImpact still stands in lib/"; fi
  grep -qF "setReleaseMode(ReleaseMode.stop)" lib/services/audioplayers_sound_service.dart || sn_fail "P1 must be setReleaseMode(ReleaseMode.stop) at preload"
  sn_joined=$(mktemp)
  awk '
    {
      if (hold != "") { $0 = hold $0; hold = "" }
      if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
      print
    }
    END { if (hold != "") print hold }' test/services/snap1_feedback_test.dart > "$sn_joined"
  for sn_id in 01 02 03 04 05 06 07; do
    sn_c=$(grep -cE "(test|testWidgets)\([[:space:]]*'SNAP-T1-$sn_id" "$sn_joined" || true)
    [ "$sn_c" = "1" ] || { rm -f "$sn_joined"; sn_fail "SNAP-T1-$sn_id declared $sn_c times, expected exactly 1"; }
  done
  rm -f "$sn_joined"
  sn_pp=$(grep -c "playPlace()" lib/features/jigsaw_play/jigsaw_play_screen.dart || true)
  [ "$sn_pp" = "1" ] || sn_fail "playPlace() appears $sn_pp times in jigsaw_play_screen.dart, expected exactly 1"
  grep -q "test/services/snap1_feedback_test.dart" harness/tests.lock || sn_fail "snap1_feedback_test.dart missing from harness/tests.lock"
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# SHELF-VIS-1 branch (contract SHELF-VIS-1 §7.2): the
# 13 SHV ids declared exactly once across the two test
# files, both locked, stub constants present. Pixel
# behaviour is the tests' job, not this gate's.
if [ "$STEP" = "SHELF-VIS-1" ]; then
  # ALBUM-1 (PR #212) verdict 8120412121 item 20:
  # the Shelf surface is gone, so the SHV cases
  # map onto the wall (contract ALBUM-1 §3):
  # SHV-T1-01..07/09..12 are superseded by
  # ALB-T1-01..07/14 on the wall; SHV-T1-08
  # (navigation) still stands in its file;
  # SHV-T1-13 (platform hygiene) is restored in
  # gallery_wall_test.dart. The dim constants,
  # the no-skip rule and the test lock stay.
  shv_fail() { echo "FAIL: $1 (contract SHELF-VIS-1, ALBUM-1 mapping)"; exit 1; }
  shv_nav="test/features/app_shell/shelf_vis_navigation_test.dart"
  shv_wall="test/features/gallery_wall/gallery_wall_test.dart"
  shv_pixel="test/features/gallery_wall/gallery_wall_pixel_test.dart"
  for shv_f in "$shv_nav" "$shv_wall" "$shv_pixel"; do
    [ -f "$shv_f" ] || shv_fail "$shv_f does not exist"
  done
  shv_c=$(grep -cE "(test|testWidgets)\([[:space:]]*'SHV-T1-08" "$shv_nav" || true)
  [ "$shv_c" = "1" ] || shv_fail "SHV-T1-08 declared $shv_c times in $shv_nav, expected exactly 1"
  shv_c=$(grep -cE "(test|testWidgets)\([[:space:]]*'SHV-T1-13" "$shv_wall" || true)
  [ "$shv_c" = "1" ] || shv_fail "SHV-T1-13 declared $shv_c times in $shv_wall, expected exactly 1 (restored by ALBUM-1)"
  shv_dead=$(grep -rlE "(test|testWidgets)\([[:space:]]*'SHV-T1-(01|02|03|04|05|06|07|09|10|11|12)" test/ || true)
  [ -z "$shv_dead" ] || shv_fail "retired SHV cases still declared: $shv_dead"
  shv_joined=$(mktemp)
  for shv_jf in "$shv_wall" "$shv_pixel" test/features/vintage_play/vintage_shell_test.dart; do
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$shv_jf" >> "$shv_joined"
  done
  shv_declared=$(grep -ohE "(test|testWidgets)\([[:space:]]*['\"]ALB-T1-[0-9/]+" "$shv_joined" | sed -E "s/.*['\"]//" | awk -F/ '{ print $1; for (i = 2; i <= NF; i++) print "ALB-T1-" $i }' | sort -u)
  rm -f "$shv_joined"
  for shv_alb in ALB-T1-01 ALB-T1-02 ALB-T1-03 ALB-T1-04 ALB-T1-05 ALB-T1-06 ALB-T1-07 ALB-T1-09 ALB-T1-10 ALB-T1-13 ALB-T1-14 ALB-T1-18 ALB-T1-19; do
    if ! printf '%s\n' "$shv_declared" | grep -qx "$shv_alb"; then
      shv_fail "$shv_alb (the wall replacement for the SHV dim cases) has no test() declaration in the gallery wall test files"
    fi
  done
  if grep -nE "skip:[[:space:]]*[^f[:space:]]" "$shv_nav" "$shv_wall" "$shv_pixel"; then shv_fail "skip in the SHV/wall tests"; fi
  grep -q "gallery_wall_test.dart" harness/tests.lock || shv_fail "gallery_wall_test.dart not locked"
  grep -q "gallery_wall_pixel_test.dart" harness/tests.lock || shv_fail "gallery_wall_pixel_test.dart not locked"
  grep -q "shelf_vis_navigation_test.dart" harness/tests.lock || shv_fail "shelf_vis_navigation_test.dart not locked"
  grep -q "vintage_shell_test.dart" harness/tests.lock || shv_fail "vintage_shell_test.dart not locked (ALB-T1-18 stands there)"
  grep -q "shelfLockedDimAlpha" lib/theme/paper_fox_tokens.dart || shv_fail "dim constant missing"
  grep -q "wallUnsolvedDimAlpha" lib/theme/paper_fox_tokens.dart || shv_fail "wall dim constant missing"
  grep -q "wallLockedExtraDimAlpha" lib/theme/paper_fox_tokens.dart || shv_fail "wall locked-extra dim constant missing"
  echo "check_e_step: OK for $STEP"
  exit 0
fi

# INSET-1 branch (contract INSET-1 §7): one SafeArea
# wrapping each body, Completion + ModeSelect. This
# text gate only keeps the mechanism from drifting;
# the result is decided by the §4 tests and the §6.2
# real-device gate.
if [ "$STEP" = "INSET-1" ]; then
  in_fail() { echo "FAIL: $1 (contract INSET-1 §7)"; exit 1; }
  for in_f in lib/features/completion/completion_screen.dart lib/features/mode_select/mode_select_screen.dart; do
    in_n=$(grep -c 'body: SafeArea(' "$in_f" || true)
    [ "$in_n" = "1" ] || in_fail "'body: SafeArea(' stands $in_n times in $in_f, expected exactly 1"
    in_n=$(grep -o 'SafeArea(' "$in_f" | wc -l)
    [ "$in_n" = "1" ] || in_fail "'SafeArea(' stands $in_n times in $in_f, expected exactly 1"
    # No argument besides child: — from 'body: SafeArea('
    # to the first 'child:' only whitespace may stand,
    # one-line or multi-line formatter shapes alike.
    # Blocks minimum:/top:/left:/right:/bottom:/
    # maintainBottomViewPadding:.
    in_between=$(awk '
      /body: SafeArea\(/ { on=1; sub(/.*body: SafeArea\(/, "") }
      on {
        if ($0 ~ /child:/) { sub(/child:.*/, ""); printf "%s", $0; exit }
        printf "%s", $0
      }' "$in_f")
    in_trim=$(printf '%s' "$in_between" | tr -d ' \t\r\n')
    [ -z "$in_trim" ] || in_fail "SafeArea in $in_f carries an argument besides child: '$in_trim'"
    for in_s in 'minimum:' 'maintainBottomViewPadding'; do
      in_n=$(grep -c "$in_s" "$in_f" || true)
      [ "$in_n" = "0" ] || in_fail "'$in_s' stands $in_n times in $in_f, expected 0 (baseline main: 0)"
    done
  done
  # SystemChrome: baseline main edb3eda stands 0 times in
  # lib/ (measured 19/12/2026) and this step's diff touches
  # only the two target files, so "no new SystemChrome in
  # lib/" for INSET-1 = 0 in those two files. Not a
  # lib/-wide absolute 0: this gate runs in CI on every
  # later PR, and PLAY-1 owns orientation locking (§3).
  for in_f in lib/features/completion/completion_screen.dart lib/features/mode_select/mode_select_screen.dart; do
    if grep -q 'SystemChrome' "$in_f"; then in_fail "SystemChrome stands in $in_f (baseline: 0)"; fi
  done
  in_tests="test/features/completion/completion_inset_test.dart test/features/mode_select/mode_select_inset_test.dart"
  for in_id in 01 02 03 04 05 06 07 08 09 10 11 12 13; do
    # shellcheck disable=SC2086
    grep -hqE "testWidgets\([[:space:]]*'INSET-T1-$in_id" $in_tests || in_fail "INSET-T1-$in_id in no testWidgets name"
  done
  # No ID outside 01..13 in a testWidgets name.
  # shellcheck disable=SC2086
  in_bad=$(grep -hoE "testWidgets\([[:space:]]*'INSET-T1-[0-9]+" $in_tests | grep -oE '[0-9]+$' | sort -u | grep -vE '^(01|02|03|04|05|06|07|08|09|10|11|12|13)$' || true)
  [ -z "$in_bad" ] || in_fail "INSET-T1 ID outside 01..13: $in_bad"
  for in_f in $in_tests; do
    grep -q "$in_f" harness/tests.lock || in_fail "$in_f missing from harness/tests.lock"
  done
  echo "check_e_step: OK for $STEP"
  exit 0
fi
# ALBUM-1 branch (contract ALBUM-1, PR #212):
# Home + the gallery wall replace ThemeSelect and
# PuzzleSelect. Checks:
#   - the step's lib files exist;
#   - every ALB-T1-01..28 ID is declared in one of
#     the pinned test files (the wall/shell three
#     the step began with, plus the Home files the
#     contract's ALB-T1-20..26 cases live in, plus
#     home_hero_test.dart for ALB-T1-27 and
#     gallery_theme_bar_test.dart for ALB-T1-28 —
#     declarations joined across wrapped lines,
#     as elsewhere);
#   - no skipped tests in those files;
#   - harness/tests.lock carries all twelve pinned
#     test files;
#   - no filter/shader under home/ or
#     gallery_wall/ (the UI-3 C4 rule);
#   - no raw colour literals under lib/features/
#     (the UI-1 gate);
#   - ThemeSelectScreen is referenced nowhere in
#     lib/ (the replacement is total);
#   - no hardcoded price in lib (standing gate).
if [ "$STEP" = "ALBUM-1" ]; then
  alb_files="lib/features/home/home_screen.dart lib/features/gallery_wall/gallery_wall_screen.dart lib/features/gallery_wall/wall_layout.dart lib/features/gallery_wall/wall_glow.dart"
  for alb_f in $alb_files; do
    if [ ! -f "$alb_f" ]; then
      echo "FAIL: $alb_f does not exist"
      exit 1
    fi
  done
  alb_tests="test/features/gallery_wall/gallery_wall_test.dart test/features/gallery_wall/gallery_wall_pixel_test.dart test/features/vintage_play/vintage_shell_test.dart test/features/gallery_wall/gallery_wall_real_render_test.dart test/features/home/home_featured_test.dart test/features/home/home_intro_test.dart test/features/home/home_flight_test.dart test/features/home/home_landscape_geometry_test.dart test/features/home/home_plaque_test.dart test/features/home/home_title_fit_test.dart test/features/home/home_hero_test.dart test/features/gallery_wall/gallery_theme_bar_test.dart"
  skip_hits=$( { grep -nE "skip[[:space:]]*:" $alb_tests | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
                 grep -nE "@Skip\(|markTestSkipped\(" $alb_tests || true; } )
  if [ -n "$skip_hits" ]; then
    echo "FAIL: skipped tests found in the ALBUM-1 test files:"
    echo "$skip_hits"
    exit 1
  fi
  alb_joined=$(mktemp)
  for alb_f in $alb_tests; do
    awk '
      {
        if (hold != "") { $0 = hold $0; hold = "" }
        if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
        print
      }
      END { if (hold != "") print hold }' "$alb_f" >> "$alb_joined"
  done
  # A declaration may carry a cluster of IDs
  # ('ALB-T1-01/05/07 ...'): the cluster counts
  # for each of its IDs.
  alb_declared=$(grep -oE "(test|testWidgets)\([[:space:]]*['\"]ALB-T1-[0-9/]+" "$alb_joined" | sed -E "s/.*['\"]//" | awk -F/ '{ print $1; for (i = 2; i <= NF; i++) print "ALB-T1-" $i }' | sort -u)
  for alb_n in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28; do
    if ! printf '%s\n' "$alb_declared" | grep -qx "ALB-T1-$alb_n"; then
      echo "FAIL: ALB-T1-$alb_n has no test() declaration in the ALBUM-1 test files"
      rm -f "$alb_joined"
      exit 1
    fi
  done
  rm -f "$alb_joined"
  for alb_f in $alb_tests; do
    if ! grep -q "$alb_f" harness/tests.lock; then
      echo "FAIL: $alb_f missing from harness/tests.lock"
      exit 1
    fi
  done
  if grep -rnE "BackdropFilter|ImageFilter|MaskFilter\.blur|ShaderMask|FragmentShader" lib/features/home/ lib/features/gallery_wall/; then
    echo "FAIL: forbidden filter/shader under lib/features/home/ or lib/features/gallery_wall/ (UI-3 C4 rule)"
    exit 1
  fi
  if ! features_raw_colour_gate; then
    exit 1
  fi
  if grep -rn "ThemeSelectScreen" lib/; then
    echo "FAIL: ThemeSelectScreen still referenced under lib/ (ALBUM-1: the replacement is total)"
    exit 1
  fi
  if grep -rn '\$[0-9]' lib/; then
    echo "FAIL: hardcoded price pattern found in lib/"
    exit 1
  fi
  echo "check_e_step: OK for $STEP"
  exit 0
fi
subdir=""
case "$STEP" in
  E1) subdir="jigsaw" ;;
  E2) subdir="jigsaw" ;;
  E3) subdir="jigsaw" ;;
  E4) subdir="word" ;;
  E5) subdir="progress" ;;
  E6) subdir="content_mode" ;;
  *)
    echo "FAIL: no engine package mapping for step $STEP (add it to check_e_step.sh before running this step)"
    exit 1 ;;
esac
if [ ! -d "lib/engine/$subdir" ]; then
  echo "FAIL: lib/engine/$subdir does not exist"
  exit 1
fi
if [ ! -d test/engine ]; then
  echo "FAIL: test/engine does not exist"
  exit 1
fi
# Skipped tests, in any spelling: skip <spaces>: <anything but false>,
# @Skip(...), markTestSkipped(...).
skip_hits=$( { grep -rnE "skip[[:space:]]*:" test/engine | grep -vE "skip[[:space:]]*:[[:space:]]*false([^A-Za-z0-9_]|$)" || true
               grep -rnE "@Skip\(|markTestSkipped\(" test/engine || true; } )
if [ -n "$skip_hits" ]; then
  echo "FAIL: skipped tests found under test/engine:"
  echo "$skip_hits"
  exit 1
fi
# Mirror the test files with comments stripped and triple-quoted
# string contents blanked (single-line strings kept — the test ID
# lives inside one), then join a line that ends with test( or
# testWidgets( onto the next line so a wrapped declaration still counts.
mirror=$(mktemp -d)
trap 'rm -rf "$mirror"' EXIT
while IFS= read -r f; do
  rel=${f#test/engine/}
  mkdir -p "$mirror/$(dirname "$rel")"
  awk -v blank_triple=1 -f tool/strip_comments.awk "$f" | awk '
    {
      if (hold != "") { $0 = hold $0; hold = "" }
      if ($0 ~ /(^|[^A-Za-z0-9_])(test|testWidgets)\([[:space:]]*$/) { hold = $0; next }
      print
    }
    END { if (hold != "") print hold }' > "$mirror/$rel"
done <<EOFM
$(find test/engine -name '*_test.dart' -type f)
EOFM
ids=$(grep -oE "[A-Z]+-[A-Z]-[0-9]+" "$contract" | sort -u)
for id in $ids; do
  if ! grep -rqE "^[[:space:]]*(test|testWidgets)\([[:space:]]*['\"]${id}([^0-9]|$)" --include='*_test.dart' "$mirror"; then
    echo "FAIL: contract test ID $id has no test() declaration in a *_test.dart under test/engine"
    exit 1
  fi
done
echo "check_e_step: OK for $STEP"
