#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

if [[ "${SKIP_CODERABBIT_REVIEW:-}" == "1" || "${SKIP_CODERABBIT_REVIEW:-}" == "true" ]]; then
  echo "pre-push: skipping CodeRabbit CLI review because SKIP_CODERABBIT_REVIEW=${SKIP_CODERABBIT_REVIEW}"
  exit 0
fi

base="${CODERABBIT_BASE:-origin/main}"
type="${CODERABBIT_TYPE:-committed}"

echo "pre-push: running CodeRabbit CLI review against ${base} (${type})"
echo "pre-push: set SKIP_CODERABBIT_REVIEW=1 or use git push --no-verify to bypass intentionally"

CODERABBIT_BASE="$base" CODERABBIT_TYPE="$type" make coderabbit-severity-gate
