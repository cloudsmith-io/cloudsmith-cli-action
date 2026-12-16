#!/usr/bin/env bash
set -euo pipefail

# A rerun may already have published the immutable release.
if ! gh release view "$TAG" --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then
  gh release create "$TAG" proof/attestation.json --repo "$GITHUB_REPOSITORY" --title "Release $TAG" --target "$GITHUB_SHA"
fi

if ! sha=$(gh release verify "$TAG" --repo "$GITHUB_REPOSITORY" --format json \
  --jq '.verificationResult.statement.subject[] | .digest.sha1 // empty'); then
  echo "::error::Could not verify $TAG. If the attestation is still pending, rerun this job once it is available."
  exit 1
fi
if [[ -z "$sha" || "$sha" != "$GITHUB_SHA" ]]; then
  echo "::error::Release $TAG does not match the tested commit $GITHUB_SHA"
  exit 1
fi

major="${TAG%%.*}"
echo "Verified $TAG at $sha. Updating $major."
gh api --method PATCH "repos/$GITHUB_REPOSITORY/git/refs/tags/$major" \
  -f "sha=$sha" -F "force=true" \
  || gh api --method POST "repos/$GITHUB_REPOSITORY/git/refs" \
    -f "ref=refs/tags/$major" -f "sha=$sha"
