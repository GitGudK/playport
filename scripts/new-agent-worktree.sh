#!/bin/sh
set -eu

case ${1-} in
  ''|*[!abcdefghijklmnopqrstuvwxyz0123456789-]*|-*|*-|*--*)
    printf '%s\n' 'Usage: new-agent-worktree.sh <lowercase-task-slug>' >&2
    exit 2
    ;;
esac
if [ "$#" -ne 1 ]; then
  printf '%s\n' 'Usage: new-agent-worktree.sh <lowercase-task-slug>' >&2
  exit 2
fi

repo_root=$(git rev-parse --show-toplevel)
worktree_root=$(git -C "$repo_root" config --local --get playport.worktreeRoot || :)
case "$worktree_root" in
  /*) ;;
  *)
    printf '%s\n' 'Set playport.worktreeRoot to an absolute directory on your work drive.' >&2
    exit 1
    ;;
esac
if [ ! -d "$worktree_root" ]; then
  printf 'Worktree directory is unavailable: %s\n' "$worktree_root" >&2
  exit 1
fi

worktree_path=${worktree_root%/}/$1
git -C "$repo_root" worktree add --no-track -b "feature/$1" "$worktree_path" refs/heads/develop >&2
printf '%s\n' "$worktree_path"
