#!/usr/bin/env bash
set -euo pipefail

test_root="$(mktemp -d)"
trap 'rm -rf "$test_root"' EXIT
export PATH="$test_root:$PATH" TAG=v3.5.2 GITHUB_REPOSITORY=example/action GITHUB_SHA=abc123
export calls="$test_root/calls"
cat > "$test_root/gh" <<'STUB'
#!/usr/bin/env bash
set -eu
echo "$*" >> "$calls"
case "$1 $2" in
  "release view") [[ "$EXISTING" == true ]] ;;
  "release create") exit 0 ;;
  "release verify") [[ "$VERIFIED_SHA" != unavailable ]] && echo "$VERIFIED_SHA" ;;
  "api --method") exit 0 ;;
  *) exit 1 ;;
esac
STUB
chmod +x "$test_root/gh"

for digest in unavailable wrong ""; do
  : > "$calls"
  if EXISTING=true VERIFIED_SHA="$digest" bash scripts/publish-release.sh > "$test_root/failure.log"; then
    echo "Expected verification to fail" >&2
    exit 1
  fi
  [[ "$(grep -c '^release verify ' "$calls")" == 1 ]]
  if grep -qE '^(api |release create )' "$calls"; then
    echo "Unexpected release or tag change" >&2
    exit 1
  fi
done

: > "$calls"
EXISTING=false VERIFIED_SHA="$GITHUB_SHA" bash scripts/publish-release.sh
grep -q "^release create $TAG .*--target $GITHUB_SHA$" "$calls"
grep -q "^api --method PATCH repos/$GITHUB_REPOSITORY/git/refs/tags/v3 -f sha=$GITHUB_SHA " "$calls"
echo "Release verification tests passed"
