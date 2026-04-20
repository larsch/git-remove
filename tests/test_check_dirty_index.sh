#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
CHECK="$TESTS_DIR/../git-check-worktree"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

make_dirty_index_repo "$TMPDIR/repo"
assert_exit_nonzero "$CHECK" "$TMPDIR/repo"
assert_output_contains "uncommitted changes" "$CHECK" "$TMPDIR/repo"
echo "PASS: $(basename "$0")"
