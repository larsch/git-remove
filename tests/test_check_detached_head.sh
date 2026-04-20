#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
CHECK="$TESTS_DIR/../git-check-worktree"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

# Detached HEAD that IS reachable from a remote — should pass
make_detached_clean_repo "$TMPDIR/repo_clean"
assert_exit_0 "$CHECK" "$TMPDIR/repo_clean"

# Detached HEAD with an unreachable commit — should fail
make_detached_unpushed_repo "$TMPDIR/repo_unpushed"
assert_exit_nonzero "$CHECK" "$TMPDIR/repo_unpushed"
assert_output_contains "detached HEAD" "$CHECK" "$TMPDIR/repo_unpushed"

echo "PASS: $(basename "$0")"
