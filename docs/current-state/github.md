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

- **Only merge commits are allowed into `main` and `release`.** They keep each
  PR's own commits, with their signatures, and GitHub signs the merge commit.
  GitHub can't sign the copies a rebase makes. A squash would lose the
  individual commits, and on `release` it makes the next release conflict
  (timgladwell/violet#229).
- The repo-level settings also allow squash and rebase. The rulesets decide for
  `main` and `release`, and don't.
- Branches are deleted when their PR merges. `main` survives being the head of
  a release PR, because its ruleset forbids deleting it.

## Rulesets

Neither ruleset has a bypass actor, so they bind Tim too.

| Ruleset | Branch | Rules |
| --- | --- | --- |
| Protect `main` | `main` | PR required (merge commits only, no approvals, stale approvals dismissed), signed commits, no deletion, no force-push |
| Protect `release` | `release` | The same |

- **No approvals are required**, because Tim is the only collaborator and
  GitHub doesn't let an author approve their own PR. "Require approval of the
  most recent reviewable push" blocks every merge for the same reason, even
  with no approvals required.
- **Stale approvals are dismissed** for a side effect. While a PR is open,
  GitHub otherwise accepts a push of a hand-made merge commit for it, whatever
  files that commit has. With this on, the files have to match the PR's.

`staging` has no ruleset: each deploy force-pushes over the last.

The oldest commits, up to `ef0c3d8`, are unsigned. Both branches already
contain them.
