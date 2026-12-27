#!/usr/bin/env bash
# Fetch NoMount, BakaSU and Baseband-guard at upstream HEAD.
# These directories are gitignored: the kernel tree keeps only the symlinks
# (fs/nomount, drivers/kernelsu, security/baseband-guard,
# security/selinux/include/bbg_tracing.h) plus the Kconfig/Makefile
# integration. No submodule sync needed.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

sync() { # <dir> <url> [branch]
  local dir="$1" url="$2" branch="${3:-}"
  if [ -e "$dir/.git" ]; then
    if [ -n "$branch" ]; then
      echo "==> $dir: update to origin/$branch"
      git -C "$dir" fetch origin "$branch"
    else
      echo "==> $dir: update to origin HEAD"
      git -C "$dir" fetch origin HEAD
    fi
    git -C "$dir" reset --hard FETCH_HEAD
  else
    echo "==> $dir: clone $url"
    # No --depth: BakaSU's Kbuild counts commits (git rev-list --count HEAD)
    # for its version code, and a shallow clone makes it unshallow at build.
    git clone --filter=blob:none "$url" "$dir"
    if [ -n "$branch" ]; then
      git -C "$dir" fetch origin "$branch"
      git -C "$dir" reset --hard FETCH_HEAD
    fi
  fi
}

ensure_link() { # <target> <link>
  local target="$1" link="$2"
  if [ -L "$link" ]; then
    rm "$link"
  elif [ -e "$link" ]; then
    echo "ERROR: $link is a real path, not a symlink; migrate it manually" >&2
    exit 1
  fi
  ln -s "$target" "$link"
}

# NoMount master (v2.1.x) keeps the pre-6.16 VFS API that this 4.19 tree uses;
# upstream dev moved to newer VFS renames.
sync NoMount        https://github.com/maxsteeel/nomount master
sync Baseband-guard https://github.com/vc-teahouse/Baseband-guard
sync BakaSU         https://github.com/RanggaWbp/BakaSU-MultiManager

# The external sources live at the repository root and are reached through
# tracked symlinks.
ensure_link ../NoMount/kernel/src fs/nomount
ensure_link ../BakaSU/kernel drivers/kernelsu
ensure_link ../Baseband-guard security/baseband-guard
ensure_link ../../../Baseband-guard/tracing/tracing.h security/selinux/include/bbg_tracing.h

test -d NoMount/kernel/src
test -d Baseband-guard/tracing
test -d BakaSU/kernel
