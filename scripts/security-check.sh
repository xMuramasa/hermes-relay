#!/usr/bin/env bash
# Security gate (#36): govulncheck and staticcheck in every Go module, and gitleaks over the history.
# Exits non-zero on any finding. Needs govulncheck, staticcheck and gitleaks on PATH, and network for the
# vulnerability database (govulncheck).
#
#   scripts/security-check.sh
set -euo pipefail
cd "$(dirname "$0")/.."
export GOTOOLCHAIN="${GOTOOLCHAIN:-auto}"   # go.mod pins the toolchain (go1.27.4)

fail=0
for tool in govulncheck staticcheck gitleaks; do
  command -v "$tool" >/dev/null || { echo "security-check: $tool not found on PATH" >&2; exit 2; }
done

for module in relay agents; do
  echo "== $module: govulncheck"
  (cd "$module" && govulncheck ./...) || fail=1
  echo "== $module: staticcheck"
  (cd "$module" && staticcheck ./...) || fail=1
done

echo "== gitleaks"
gitleaks git --no-banner . || fail=1

if [ "$fail" -ne 0 ]; then
  echo "security-check: findings above" >&2
  exit 1
fi
echo "security-check: clean"
