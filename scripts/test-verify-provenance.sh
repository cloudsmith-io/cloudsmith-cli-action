#!/usr/bin/env bash
set -euo pipefail

test_root="$(mktemp -d)"
trap 'rm -rf "$test_root"' EXIT
script="$PWD/scripts/verify-provenance.sh"
files=(action.yml scripts/setup.sh scripts/setup.ps1 installer/install.sh installer/install.ps1 installer/VERSION installer/SHA256SUMS)
mkdir -p "$test_root/bin" "$test_root/work/scripts" "$test_root/work/installer" "$test_root/work/proof"
cd "$test_root/work"
for file in "${files[@]}"; do echo "$file" > "$file"; done
: > proof/attestation.json
export PATH="$test_root/bin:$PATH" GITHUB_REPOSITORY=example/action GITHUB_SHA=abc123 GITHUB_REF=refs/heads/master
export SUBJECTS_FILE="$test_root/subjects"
cat > "$test_root/bin/gh" <<'STUB'
#!/usr/bin/env bash
set -eu
expected="--repo example/action --deny-self-hosted-runners --signer-workflow example/action/.github/workflows/provenance.yml --signer-digest abc123 --source-digest abc123 --source-ref refs/heads/master "
[[ "$*" == "attestation verify "*" --bundle proof/attestation.json $expected"* ]] || exit 2
cat "$SUBJECTS_FILE"
STUB
chmod +x "$test_root/bin/gh"

for file in "${files[@]}"; do
  printf '%s  %s\n' "$(shasum -a 256 "$file" | cut -d' ' -f1)" "${file##*/}"
done > "$SUBJECTS_FILE"
bash "$script"

cp installer/install.sh scripts/setup.sh
if bash "$script"; then
  echo "Expected a signed file under another name to fail" >&2
  exit 1
fi

echo scripts/setup.sh > scripts/setup.sh
printf '#!/usr/bin/env bash\nexit 1\n' > "$test_root/bin/gh"
if bash "$script"; then
  echo "Expected a failed attestation check to fail" >&2
  exit 1
fi
echo "Provenance verification tests passed"
