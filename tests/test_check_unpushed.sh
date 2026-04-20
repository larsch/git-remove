#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
CHECK="$TESTS_DIR/../git-check-worktree"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

# Unpushed commits on a branch with a configured upstream
make_unpushed_repo "$TMPDIR/repo"
assert_exit_nonzero "$CHECK" "$TMPDIR/repo"
assert_output_contains "unpushed" "$CHECK" "$TMPDIR/repo"

# Branch with no upstream but local commits not reachable from remotes
make_no_upstream_repo "$TMPDIR/repo_no_upstream"
# Add a local commit so it's genuinely unreachable
git -C "$TMPDIR/repo_no_upstream" commit --allow-empty -m "local only" -q
assert_exit_nonzero "$CHECK" "$TMPDIR/repo_no_upstream"
assert_output_contains "not reachable from any remote" "$CHECK" "$TMPDIR/repo_no_upstream"

echo "PASS: $(basename "$0")"
