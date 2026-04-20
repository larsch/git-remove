#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
REMOVE="$TESTS_DIR/../git-remove"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

# First repo: check it is deleted and gone
make_clean_repo "$TMPDIR/repo"
assert_exit_0 "$REMOVE" "$TMPDIR/repo"
assert_path_gone "$TMPDIR/repo"

# Second repo: check the output contains "Removed"
make_clean_repo "$TMPDIR/repo2"
output=$("$REMOVE" "$TMPDIR/repo2" 2>&1)
if ! echo "$output" | grep -qF "Removed"; then
  echo "FAIL: expected 'Removed' in output, got: $output" >&2
  exit 1
fi
assert_path_gone "$TMPDIR/repo2"

echo "PASS: $(basename "$0")"
