# GitHub configuration

The repository settings and rulesets that `main`, `release` and the
[release process](../runbooks/release.md) depend on. The facts are in
[`github-export/`](github-export/), written by
[`export-github.sh`](export-github.sh): rerun it after changing a setting, and
commit the diff.

## Who can push

The repo is public, and only collaborators can push. Tim is the only one. Other
people can fork it and open PRs, but can't merge them.

## Merging

- **`main` is squash-merged.** Each PR becomes one commit, titled by the PR,
  with the branch's commit messages as its body.
- **Rebase merging is allowed only so that `release` can be fast-forwarded.**
  The `release` ruleset allows rebase and nothing else, and a fast-forward
  push of an open PR's commits counts as a rebase merge. With only merge
  commits allowed, GitHub rejects that push ("a merge commit must be used").
- Merge commits are off.
- Branches are deleted when their PR merges. `main` survives being the head of
  a release PR, because its ruleset forbids deleting it.

## Rulesets

Neither ruleset has a bypass actor, so they bind Tim too.

| Ruleset | Branch | Rules |
| --- | --- | --- |
| Protect `main` | `main` | PR required (squash only, no approvals), no deletion, no force-push |
| Protect `release` | `release` | PR required (rebase only, no approvals), no deletion, no force-push |

No approvals are required because Tim is the only collaborator, and GitHub
doesn't let an author approve their own PR.

These were tested on a throwaway branch (2026-12-20, PR #1): a fast-forward
push of a PR's head was accepted and closed the PR as merged, and a
fast-forward push of a commit in no PR was rejected with "Changes must be made
through a pull request".

Signed commits aren't required, on either branch.
