#!/usr/bin/env bash
# Publishes what is on `main` to jenniferbazar.com, in two runs with a merge on
# GitHub between them. The first opens the release PR. The second, once the PR
# is merged, tags it and publishes a GitHub Release.
# Procedure: docs/runbooks/release.md.
#
# Safe to rerun: it works out which step is next from what is on GitHub.
set -euo pipefail
cd "$(dirname "$0")"

git fetch -q --tags origin main release staging
main=$(git rev-parse origin/main)
release=$(git rev-parse origin/release)

# A merged release that isn't tagged yet is finished before another starts.
# Its second parent is the commit it shipped.
if shipped=$(git rev-parse -q --verify "$release^2") &&
  [[ -z "$(git tag --list 'v*' --points-at "$release")" ]]; then
  # Anything on release that isn't on main conflicts with a later release, or
  # quietly stays in production (timgladwell/violet#229).
  if ! git merge-base --is-ancestor "$shipped" "$main" ||
    ! git diff --quiet "$shipped" "$release"; then
    echo "Error: release has changes that aren't on main. See docs/runbooks/release.md." >&2
    exit 1
  fi
  day="v$(date -u +%Y.%m.%d)"
  version=$day
  n=2
  while git rev-parse -q --verify "refs/tags/$version" >/dev/null; do
    version="$day.$n"
    n=$((n + 1))
  done
  gh release create "$version" --target "$release" --title "$version" --generate-notes
  exit
fi

if git merge-base --is-ancestor "$main" "$release"; then
  echo "Nothing to release: production already has everything on main."
  exit
fi
if ! git diff --quiet origin/staging "$main" -- public functions; then
  echo "Error: staging isn't showing what is on main. Deploy main to staging and check it." >&2
  exit 1
fi

# The PR lists what it ships, as the release notes will. The dropped lines are a
# comment, and a link to a tag that doesn't exist yet.
notes=$(gh api -X POST 'repos/{owner}/{repo}/releases/generate-notes' \
  -f tag_name=next-release -f target_commitish="$main" --jq .body |
  grep -v -e '^<!--' -e '^\*\*Full Changelog')
url=$(gh pr list --base release --head main --json url --jq '.[].url')
if [[ -z $url ]]; then
  url=$(gh pr create --base release --head main --label release --title "Release $(date -u +%F)" --body "$notes")
else
  gh pr edit "$url" --body "$notes" >/dev/null
fi
echo "Merge $url on GitHub, then run this again to publish the release notes."
