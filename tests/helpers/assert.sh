#!/usr/bin/env bash
# assert.sh — simple assertion helpers for plain-bash tests
# Sourced by test scripts; relies on set -euo pipefail in the caller.

_assert_fail() {
  echo "FAIL: $*" >&2
  exit 1
}

# assert_exit_0 <cmd> [args...]
# Fails if the command exits non-zero.
assert_exit_0() {
  if ! "$@"; then
    _assert_fail "expected exit 0: $*"
  fi
}

# assert_exit_nonzero <cmd> [args...]
# Fails if the command exits zero.
assert_exit_nonzero() {
  if "$@"; then
    _assert_fail "expected non-zero exit: $*"
  fi
}

# assert_output_contains <pattern> <cmd> [args...]
# Fails if combined stdout+stderr of the command does not contain pattern.
assert_output_contains() {
  local pattern="$1"; shift
  local output
  output=$("$@" 2>&1) || true
  if ! echo "$output" | grep -qF "$pattern"; then
    _assert_fail "output of '$*' did not contain '$pattern'"$'\n'"actual output:"$'\n'"$output"
  fi
}

# assert_output_not_contains <pattern> <cmd> [args...]
# Fails if combined stdout+stderr of the command contains pattern.
assert_output_not_contains() {
  local pattern="$1"; shift
  local output
  output=$("$@" 2>&1) || true
  if echo "$output" | grep -qF "$pattern"; then
    _assert_fail "output of '$*' unexpectedly contained '$pattern'"$'\n'"actual output:"$'\n'"$output"
  fi
}

# assert_path_exists <path>
assert_path_exists() {
  if [[ ! -e "$1" ]]; then
    _assert_fail "expected path to exist: $1"
  fi
}

# assert_path_gone <path>
assert_path_gone() {
  if [[ -e "$1" ]]; then
    _assert_fail "expected path to be gone: $1"
  fi
}
