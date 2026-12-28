#!/usr/bin/env bash
# Puts the current commit on https://staging.jenniferbazar.com, replacing
# whatever was there. Cloudflare Pages builds the `staging` branch on push.
# Procedure: docs/runbooks/deploy-to-staging.md.
set -euo pipefail

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Error: uncommitted changes would not be deployed. Commit them first." >&2
  exit 1
fi

echo "Deploying $(git log -1 --format='%h %s') to staging"
# Forced because staging is a slot, not history: each deploy replaces the last.
git push --force origin HEAD:refs/heads/staging
