#!/usr/bin/env bash
# git_setup.sh — repo state factory functions for tests.
# Sourced by test scripts. All functions take a directory path as first argument.
# Requires GIT_AUTHOR_* and GIT_COMMITTER_* env vars to be set so git does not
# prompt for identity. Call setup_git_identity first.

setup_git_identity() {
  export GIT_AUTHOR_NAME="Test User"
  export GIT_AUTHOR_EMAIL="test@example.com"
  export GIT_COMMITTER_NAME="Test User"
  export GIT_COMMITTER_EMAIL="test@example.com"
}

# _init_repo <dir>
# Creates a minimal git repo with one commit on 'main'.
_init_repo() {
  local dir="$1"
  mkdir -p "$dir"
  git -C "$dir" init -b main -q
  git -C "$dir" commit --allow-empty -m "initial" -q
}

# make_clean_repo <dir>
# A repo with one commit, a configured remote (bare clone), all pushed.
make_clean_repo() {
  local dir="$1"
  local remote="${dir}_remote"
  mkdir -p "$remote"
  git -C "$remote" init -b main --bare -q
  _init_repo "$dir"
  git -C "$dir" remote add origin "$remote"
  git -C "$dir" push -u origin main -q
}

# make_dirty_index_repo <dir>
# A repo with a tracked file that has uncommitted modifications.
make_dirty_index_repo() {
  local dir="$1"
  make_clean_repo "$dir"
  echo "dirty" > "$dir/file.txt"
  git -C "$dir" add file.txt
  git -C "$dir" commit -m "add file" -q
  echo "modified" > "$dir/file.txt"
}

# make_untracked_repo <dir>
# A clean repo with one untracked (non-ignored) file.
make_untracked_repo() {
  local dir="$1"
  make_clean_repo "$dir"
  echo "untracked" > "$dir/untracked.txt"
}

# make_stash_repo <dir>
# A repo with a stash entry.
make_stash_repo() {
  local dir="$1"
  make_clean_repo "$dir"
  echo "stashed" > "$dir/stash.txt"
  git -C "$dir" add stash.txt
  git -C "$dir" stash -q
}

# make_unpushed_repo <dir>
# A repo with a local commit not pushed to origin.
make_unpushed_repo() {
  local dir="$1"
  make_clean_repo "$dir"
  git -C "$dir" commit --allow-empty -m "unpushed commit" -q
}

# make_no_upstream_repo <dir>
# A repo with a local branch that has no upstream configured.
make_no_upstream_repo() {
  local dir="$1"
  local remote="${dir}_remote"
  mkdir -p "$remote"
  git -C "$remote" init -b main --bare -q
  _init_repo "$dir"
  git -C "$dir" remote add origin "$remote"
  # deliberately do NOT push — main has no upstream
}

# make_detached_clean_repo <dir>
# A repo in detached HEAD state where HEAD is reachable from a remote ref.
make_detached_clean_repo() {
  local dir="$1"
  make_clean_repo "$dir"
  local sha
  sha=$(git -C "$dir" rev-parse HEAD)
  git -C "$dir" checkout --detach "$sha" -q
}

# make_detached_unpushed_repo <dir>
# A repo in detached HEAD state with a commit not reachable from any remote.
make_detached_unpushed_repo() {
  local dir="$1"
  make_clean_repo "$dir"
  git -C "$dir" checkout --detach HEAD -q
  git -C "$dir" commit --allow-empty -m "detached unpushed" -q
}

# make_worktree <main_dir> <worktree_dir> [branch]
# Creates a linked worktree. main_dir must be an existing repo.
# Creates main_dir first as a clean repo if it doesn't exist.
make_worktree() {
  local main_dir="$1"
  local worktree_dir="$2"
  local branch="${3:-wt-branch}"
  make_clean_repo "$main_dir"
  git -C "$main_dir" worktree add -b "$branch" "$worktree_dir" -q
}

# make_bare_repo <dir>
# Creates a bare repo with no worktrees.
make_bare_repo() {
  local dir="$1"
  mkdir -p "$dir"
  git -C "$dir" init -b main --bare -q
  # Add an initial commit via a temp clone so the bare repo is non-empty
  local tmp
  tmp=$(mktemp -d)
  git clone --quiet "$dir" "$tmp"
  git -C "$tmp" commit --allow-empty -m "initial" -q
  git -C "$tmp" push -q origin main
  rm -rf "$tmp"
}

# make_bare_repo_with_worktree <bare_dir> <worktree_dir>
# Creates a bare repo and adds a linked worktree to it.
make_bare_repo_with_worktree() {
  local bare_dir="$1"
  local worktree_dir="$2"
  make_bare_repo "$bare_dir"
  git -C "$bare_dir" worktree add "$worktree_dir" -q
}

# make_repo_with_submodule <dir>
# Creates a repo that contains one clean submodule (fully pushed).
make_repo_with_submodule() {
  local dir="$1"
  local sub_remote="${dir}_sub_remote"
  # Create the submodule remote
  mkdir -p "$sub_remote"
  git -C "$sub_remote" init -b main --bare -q
  local sub_tmp
  sub_tmp=$(mktemp -d)
  _init_repo "$sub_tmp"
  git -C "$sub_tmp" remote add origin "$sub_remote"
  git -C "$sub_tmp" push -u origin main -q
  rm -rf "$sub_tmp"
  # Create main repo
  make_clean_repo "$dir"
  git -C "$dir" -c protocol.file.allow=always submodule add -q "$sub_remote" submod
  git -C "$dir" commit -m "add submodule" -q
  git -C "$dir" push -q origin main
}

# make_repo_with_dirty_submodule <dir>
# Repo with a submodule that has an uncommitted modification.
make_repo_with_dirty_submodule() {
  local dir="$1"
  make_repo_with_submodule "$dir"
  git -C "$dir" -c protocol.file.allow=always submodule update --init -q
  echo "dirty" > "$dir/submod/dirty.txt"
}

# make_repo_with_unpushed_submodule <dir>
# Repo with a submodule that has an unpushed commit.
make_repo_with_unpushed_submodule() {
  local dir="$1"
  make_repo_with_submodule "$dir"
  git -C "$dir" -c protocol.file.allow=always submodule update --init -q
  git -C "$dir/submod" commit --allow-empty -m "unpushed in submodule" -q
}

# make_repo_with_unpushed_tag <dir>
# A clean repo with a local tag that has not been pushed to the remote.
make_repo_with_unpushed_tag() {
  local dir="$1"
  make_clean_repo "$dir"
  git -C "$dir" tag v1.0
}

# make_repo_with_pushed_tag <dir>
# A clean repo with a local tag that has been pushed to the remote.
make_repo_with_pushed_tag() {
  local dir="$1"
  make_clean_repo "$dir"
  git -C "$dir" tag v1.0
  git -C "$dir" push origin v1.0 -q
}
