# Release to production

Operational. For publishing what is on `main` to jenniferbazar.com. Cloudflare
Pages deploys production from `release`.

A release is a PR from `main` to `release`, merged on GitHub with a merge
commit. That commit records which `main` commit it shipped, so the next release
holds only what is new. [`release.sh`](../../release.sh) does the steps around
the merge.

**PRs into `release` come only from `main`.** A fix or a revert goes to `main`
first and is then released. A change made only on `release` conflicts with a
later one, and GitHub can't restrict which branch a PR comes from.

What changed in production, and when, is the repo's
[Releases](https://github.com/timgladwell/jenniferbazar.com/releases). Each
lists the PRs it shipped, by title; why is in the PR.

## Pre-checks

- What is on `main` is on staging, and looks right there:

  ```sh
  git fetch origin && git push --force origin origin/main:refs/heads/staging
  ```

  [Deploy to staging](deploy-to-staging.md) says what to check.

## Steps

1. Open the release PR. Its description lists the PRs it ships, and running
   this again brings the list up to date:

   ```sh
   ./release.sh
   ```

2. Read what the PR will ship, and merge it on GitHub. If anything reached
   `main` after step 1, it is in the PR too: put it on staging and repeat step
   1 first.
3. Publish the release and its notes:

   ```sh
   ./release.sh
   ```

   If it says `release` has changes that aren't on `main`, production is
   already serving them. Find out what they are, and bring them to `main` or
   undo them there.

## Post-checks

**Wait about a minute after the deployment succeeds.** Until then some requests
still get the old version, so a check can fail, or pass, for the wrong reason.

- The release's notes say what changed.
- The production deployment in Cloudflare Pages succeeded.
- https://jenniferbazar.com shows the change.

## Rolling back

Cloudflare Pages can put an earlier production deployment back at once: in the
project, **Deployments →** the earlier one **→ Rollback**. Then revert the
change on `main` and release that, because the next release would otherwise
bring it back.
