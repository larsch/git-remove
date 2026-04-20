#!/usr/bin/env bash
# run_tests.sh — runs all test_*.sh scripts and reports results.
set -euo pipefail

TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
pass=0
fail=0
errors=()

for test_script in "$TESTS_DIR"/test_*.sh; do
  name=$(basename "$test_script")
  if bash "$test_script"; then
    echo "PASS: $name"
    (( pass++ )) || true
  else
    echo "FAIL: $name"
    (( fail++ )) || true
    errors+=("$name")
  fi
done

echo ""
echo "Results: $pass passed, $fail failed"

if [[ ${#errors[@]} -gt 0 ]]; then
  echo "Failed tests:"
  for e in "${errors[@]}"; do
    echo "  - $e"
  done
  exit 1
fi

exit 0
