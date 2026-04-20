#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
REMOVE="$TESTS_DIR/../git-remove"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

make_worktree "$TMPDIR/main" "$TMPDIR/wt"

# Worktree directory should exist before removal
assert_path_exists "$TMPDIR/wt"

assert_exit_0 "$REMOVE" "$TMPDIR/wt"

# Worktree directory should be gone
assert_path_gone "$TMPDIR/wt"

# Main repo should still be intact
assert_path_exists "$TMPDIR/main"
assert_path_exists "$TMPDIR/main/.git"

# The worktree branch should still exist in the main repo
git -C "$TMPDIR/main" rev-parse --verify wt-branch >/dev/null

echo "PASS: $(basename "$0")"
