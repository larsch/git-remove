#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
CHECK="$TESTS_DIR/../git-check-worktree"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

# Repo with a clean submodule — should pass
make_repo_with_submodule "$TMPDIR/repo_clean_sub"
git -C "$TMPDIR/repo_clean_sub" -c protocol.file.allow=always submodule update --init -q
assert_exit_0 "$CHECK" "$TMPDIR/repo_clean_sub"

# Repo with a dirty submodule (untracked file inside submodule)
make_repo_with_dirty_submodule "$TMPDIR/repo_dirty_sub"
assert_exit_nonzero "$CHECK" "$TMPDIR/repo_dirty_sub"
assert_output_contains "submodule" "$CHECK" "$TMPDIR/repo_dirty_sub"

# Repo with an unpushed commit inside a submodule
make_repo_with_unpushed_submodule "$TMPDIR/repo_unpushed_sub"
assert_exit_nonzero "$CHECK" "$TMPDIR/repo_unpushed_sub"
assert_output_contains "submodule" "$CHECK" "$TMPDIR/repo_unpushed_sub"

echo "PASS: $(basename "$0")"
