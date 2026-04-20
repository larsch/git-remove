#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
CHECK="$TESTS_DIR/../git-check-worktree"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

# Pushed tag should pass
make_repo_with_pushed_tag "$TMPDIR/repo_pushed_tag"
assert_exit_0 "$CHECK" "$TMPDIR/repo_pushed_tag"

# Unpushed tag should fail
make_repo_with_unpushed_tag "$TMPDIR/repo_unpushed_tag"
assert_exit_nonzero "$CHECK" "$TMPDIR/repo_unpushed_tag"
assert_output_contains "unpushed local tag" "$CHECK" "$TMPDIR/repo_unpushed_tag"
assert_output_contains "v1.0" "$CHECK" "$TMPDIR/repo_unpushed_tag"

echo "PASS: $(basename "$0")"
