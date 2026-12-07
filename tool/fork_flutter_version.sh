#!/usr/bin/env bash
# The Flutter version Tyne's builds use (tyne-chat/tyne#1164): upstream's pin in
# tool/fdroid/flutter_version.txt, or the fork's own tool/fork_flutter_version.txt when that one is
# newer. The fork's release workflows, the nightly gate and the builder image all ask this script,
# so a Flutter release upstream moves to needs no change here, and going ahead of upstream (a
# security release, say) is one line in tool/fork_flutter_version.txt. An override that upstream
# has caught up with changes nothing: the newer version wins, and this says to delete the file.
#
#   tool/fork_flutter_version.sh                       from the working tree
#   tool/fork_flutter_version.sh --repo DIR --ref REF  from a commit of the repository in DIR
#
# Prints N.N.N. Runs on macOS's bash 3.2 (the iOS build's Mac).
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ref=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --repo) repo="$2"; shift 2 ;;
    --ref) ref="$2"; shift 2 ;;
    *) echo "usage: $0 [--repo DIR] [--ref REF]" >&2; exit 2 ;;
  esac
done

UPSTREAM_FILE=tool/fdroid/flutter_version.txt
OVERRIDE_FILE=tool/fork_flutter_version.txt

# The file's version, without comment lines (# ...) or blanks; nothing if the file is not there.
read_version() {
  if [ -n "$ref" ]; then
    git -C "$repo" cat-file -e "$ref:$1" 2>/dev/null || return 0
    git -C "$repo" show "$ref:$1"
  else
    [ -f "$repo/$1" ] || return 0
    cat "$repo/$1"
  fi | { grep -v '^[[:space:]]*#' || true; } | tr -d '[:space:]'
}

valid() {
  [[ $1 =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
}

# Whether $1 is a later version than $2.
later() {
  local -a a b
  IFS=. read -r -a a <<< "$1"
  IFS=. read -r -a b <<< "$2"
  local i
  for i in 0 1 2; do
    if [ "$((10#${a[i]}))" -gt "$((10#${b[i]}))" ]; then return 0; fi
    if [ "$((10#${a[i]}))" -lt "$((10#${b[i]}))" ]; then return 1; fi
  done
  return 1
}

say() {
  if [ "${GITHUB_ACTIONS:-}" = true ]; then echo "::$1::$2" >&2; else echo "$2" >&2; fi
}

upstream="$(read_version "$UPSTREAM_FILE")"
if ! valid "$upstream"; then
  echo "$UPSTREAM_FILE does not hold a version N.N.N: '$upstream'" >&2
  exit 1
fi
override="$(read_version "$OVERRIDE_FILE")"
if [ -z "$override" ]; then
  echo "$upstream"
  exit 0
fi
if ! valid "$override"; then
  echo "$OVERRIDE_FILE does not hold a version N.N.N: '$override'" >&2
  exit 1
fi
if later "$override" "$upstream"; then
  say notice "Flutter $override from $OVERRIDE_FILE, ahead of upstream's $upstream"
  echo "$override"
else
  say warning "Upstream's Flutter $upstream has caught up with $OVERRIDE_FILE ($override): delete that file"
  echo "$upstream"
fi
