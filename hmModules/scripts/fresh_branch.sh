#!/usr/bin/env bash

# Creates a branch from origin/main or origin/master.
# Optionally deletes the previously checked-out local branch.

set -euo pipefail

old=$(git branch --show-current)

read -rp "New branch name: " name

if ! git check-ref-format --branch "$name" >/dev/null 2>&1; then
  echo "Error: invalid branch name: $name" >&2
  exit 1
fi

if git show-ref --verify --quiet "refs/heads/$name"; then
  echo "Error: local branch already exists: $name" >&2
  exit 1
fi

git fetch origin

has_main=false
has_master=false
if git show-ref --verify --quiet refs/remotes/origin/main; then
  has_main=true
fi
if git show-ref --verify --quiet refs/remotes/origin/master; then
  has_master=true
fi

if [[ "$has_main" == true && "$has_master" == true ]]; then
  default_branch=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD || true)
  if [[ -n "$default_branch" ]]; then
    echo "Remote default branch (cached): $default_branch"
  else
    echo "Remote default branch: unknown (origin/HEAD is not set locally)"
  fi
  read -rp "Base on main or master? [main/master] " base
  if [[ "$base" != main && "$base" != master ]]; then
    echo "Error: invalid choice: $base" >&2
    exit 1
  fi
elif [[ "$has_main" == true ]]; then
  base=main
elif [[ "$has_master" == true ]]; then
  base=master
else
  echo "Error: neither origin/main nor origin/master exists" >&2
  exit 1
fi

changes=$(git status --porcelain --untracked-files=no)
if [[ -n "$changes" ]]; then
  echo "Uncommitted changes to tracked files:"
  printf '%s\n' "$changes"
  read -rp "Changes may carry over to the new branch. Continue? [y/N] " ans
  if [[ ! "$ans" =~ ^[Yy]$ ]]; then
    echo "Cancelled; branch was not created"
    exit 0
  fi
fi

git switch --no-track -c "$name" "origin/$base"

if [[ -n "$old" && "$old" != main && "$old" != master ]]; then
  read -rp "Delete branch '$old'? [y/N] " ans
  if [[ "$ans" =~ ^[Yy]$ ]]; then
    if ! git branch -D "$old"; then
      echo "Error: new branch '$name' was created and is checked out; previous branch '$old' was not deleted" >&2
      exit 1
    fi
  fi
fi
