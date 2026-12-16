#!/usr/bin/env bash
set -euo pipefail

version="$(sed -n 's/^## \[\([0-9]*\.[0-9]*\.[0-9]*\)\].*/\1/p' CHANGELOG.md | head -n 1)"
test -n "$version"
tag="v$version"
echo "tag=$tag" >> "$GITHUB_OUTPUT"
status=0
git ls-remote --exit-code --tags origin "refs/tags/$tag" > /dev/null || status=$?
case "$status" in
  0) echo "$tag is already released"; echo "released=true" >> "$GITHUB_OUTPUT" ;;
  2) echo "$tag is not released yet"; echo "released=false" >> "$GITHUB_OUTPUT" ;;
  *) exit "$status" ;;
esac
