# Release to production

Operational. For publishing what is on `main` to jenniferbazar.com. Cloudflare
Pages deploys production from `release`.

`release` only ever fast-forwards to a commit already on `main`, so the two
never diverge and every release is a fast-forward. GitHub's merge button can't
do that: squash, rebase and merge commits all create new commits. So a release
is a PR from `main` to `release`, merged by pushing its exact commits. GitHub
accepts that push because the PR exists, and marks the PR merged. The rules
that make it work are in [GitHub configuration](../current-state/github.md).

## Pre-checks

- The changes about to go live are the ones intended:

  ```sh
  git fetch origin && git log --oneline origin/release..origin/main
  ```

- This exact commit was [deployed to staging](deploy-to-staging.md) and looks
  right there.

## Steps

1. Open the release PR:

   ```sh
   gh pr create --base release --head main --title "Release $(date +%F)" --body ""
   ```

2. Merge it by fast-forwarding `release` to `main`. **Don't use the PR's merge
   button**: its rebase creates new commits, and `release` would no longer be
   an ancestor of `main`.

   ```sh
   git push origin origin/main:refs/heads/release
   ```

   If git rejects this as a non-fast-forward, `release` has a commit that
   `main` doesn't. Find out why; don't force it. If GitHub rejects it with
   "Changes must be made through a pull request", `main` moved after the PR
   was opened: refresh with `git fetch` and push again.

## Post-checks

- The PR shows as merged.
- The production deployment in Cloudflare Pages succeeded.
- https://jenniferbazar.com shows the change.
