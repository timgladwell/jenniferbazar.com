#!/usr/bin/env bash
# Writes the GitHub settings docs/current-state/github.md describes into
# github-export/. Read-only; needs `gh` signed in with access to the repo.
set -euo pipefail
cd "$(dirname "$0")"
repo=timgladwell/jenniferbazar.com
out=github-export
rm -rf "$out" && mkdir "$out"
gh api "repos/$repo" --jq '{visibility, allow_forking, allow_squash_merge, allow_rebase_merge, allow_merge_commit, delete_branch_on_merge, squash_merge_commit_title, squash_merge_commit_message, default_branch}' > "$out/repo.json"
gh api "repos/$repo/collaborators" --jq '[.[] | {login, role_name}]' > "$out/collaborators.json"
for id in $(gh api "repos/$repo/rulesets" --jq '.[].id'); do
  gh api "repos/$repo/rulesets/$id" --jq '{name, target, enforcement, conditions, bypass_actors, rules}' > "$out/ruleset-$id.json"
done
