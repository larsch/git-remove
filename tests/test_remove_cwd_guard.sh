#!/usr/bin/env bash
set -euo pipefail
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$TESTS_DIR/helpers/git_setup.sh"
source "$TESTS_DIR/helpers/assert.sh"
REMOVE="$TESTS_DIR/../git-remove"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
setup_git_identity

make_clean_repo "$TMPDIR/repo"

# Run git-remove from inside the repo — the repo itself is CWD
output=$(cd "$TMPDIR/repo" && "$REMOVE" "$TMPDIR/repo" 2>&1) || true
if ! echo "$output" | grep -qF "cannot remove the current working directory"; then
  echo "FAIL: expected CWD guard message, got: $output" >&2
  exit 1
fi

# Repo must still exist
assert_path_exists "$TMPDIR/repo"

echo "PASS: $(basename "$0")"
