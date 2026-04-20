#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
CHECK="$TESTS_DIR/../git-check-worktree"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

make_untracked_repo "$TMPDIR/repo"
assert_exit_nonzero "$CHECK" "$TMPDIR/repo"
assert_output_contains "untracked" "$CHECK" "$TMPDIR/repo"

# Ignored files should NOT block removal
make_clean_repo "$TMPDIR/repo_ignored"
echo "build/" > "$TMPDIR/repo_ignored/.gitignore"
git -C "$TMPDIR/repo_ignored" add .gitignore
git -C "$TMPDIR/repo_ignored" commit -m "add gitignore" -q
git -C "$TMPDIR/repo_ignored" push -q
mkdir -p "$TMPDIR/repo_ignored/build"
echo "artifact" > "$TMPDIR/repo_ignored/build/out.o"
assert_exit_0 "$CHECK" "$TMPDIR/repo_ignored"

echo "PASS: $(basename "$0")"
