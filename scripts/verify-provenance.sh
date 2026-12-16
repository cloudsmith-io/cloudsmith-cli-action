#!/usr/bin/env bash
# Copyright 2026 Cloudsmith Ltd
set -euo pipefail

# The local reusable signer and the source must both come from this revision.
for file in action.yml scripts/setup.sh scripts/setup.ps1 installer/install.sh installer/install.ps1 installer/VERSION installer/SHA256SUMS; do
  test -s "$file"
  digest="$(shasum -a 256 "$file" | cut -d' ' -f1)"
  subjects="$(gh attestation verify "$file" --bundle proof/attestation.json \
    --repo "$GITHUB_REPOSITORY" --deny-self-hosted-runners \
    --signer-workflow "$GITHUB_REPOSITORY/.github/workflows/provenance.yml" \
    --signer-digest "$GITHUB_SHA" --source-digest "$GITHUB_SHA" --source-ref "$GITHUB_REF" \
    --format json --jq '.[].verificationResult.statement.subject[] | .digest.sha256 + "  " + .name')"
  # The bundle signs every runtime file, so the digest must match this file name.
  grep -Fxq "$digest  ${file##*/}" <<<"$subjects"
done
