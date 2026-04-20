#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/assert.sh"
CHECK="$TESTS_DIR/../git-check-worktree"
REMOVE="$TESTS_DIR/../git-remove"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

plain_dir="$TMPDIR/notarepo"
mkdir -p "$plain_dir"

# git-check-worktree should error
assert_exit_nonzero "$CHECK" "$plain_dir"
assert_output_contains "not a git repository" "$CHECK" "$plain_dir"

# git-remove should error
assert_exit_nonzero "$REMOVE" "$plain_dir"
assert_output_contains "not a git repository" "$REMOVE" "$plain_dir"

# Directory must still exist
assert_path_exists "$plain_dir"

echo "PASS: $(basename "$0")"
