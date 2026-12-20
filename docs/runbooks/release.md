# Release to production

Operational. For publishing what is on `main` to jenniferbazar.com. Cloudflare
Pages deploys production from `release`, which only ever fast-forwards to a
commit already on `main`.

## Pre-checks

- The changes about to go live are the ones intended (for the first release,
  when `release` doesn't exist yet, that is everything on `main`):

  ```sh
  git fetch origin && git log --oneline origin/release..origin/main
  ```

- The preview of `main` in the Cloudflare Pages project looks right.

## Steps

1. Move `release` up to `main`:

   ```sh
   git push origin origin/main:refs/heads/release
   ```

   If git rejects this as a non-fast-forward, `release` has a commit that
   `main` doesn't. Find out why; don't force it.

## Post-checks

- The production deployment in Cloudflare Pages succeeded.
- https://jenniferbazar.com shows the change.
