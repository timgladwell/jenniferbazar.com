# Provision Cloudflare Pages

Provisioning. For creating the Cloudflare Pages project that serves
jenniferbazar.com. Cloudflare watches this repo: `release` is production, and
other branches, `main` included, get preview deployments.

## Pre-checks

- **The GitHub repo uses SHA-1.** Cloudflare's Git integration
  [can't clone a SHA-256 repo](https://developers.cloudflare.com/pages/platform/known-issues/).
  In a fresh clone, `git rev-parse --show-object-format` prints `sha1`.
- jenniferbazar.com is an active zone in the same Cloudflare account.
- The `release` branch exists. To connect Cloudflare without publishing
  anything, start it at the repo's first commit, which has no `public/`. An
  empty orphan branch wouldn't work: it shares no history with `main`, so
  `release` could never fast-forward.

  ```sh
  git push origin "$(git rev-list --max-parents=0 origin/main):refs/heads/release"
  ```

## Steps

1. In the Cloudflare dashboard, create a Pages project connected to this Git
   repository. Choose Pages, not Workers.
2. Set the production branch to `release`, leave the framework preset and build
   command empty, and set the build output directory to `public`.
3. In the project, under **Custom domains**, add `jenniferbazar.com`.
   Cloudflare creates the DNS record.
4. [Release](release.md). Until then the production build has no `public/` to
   deploy, so expect it to fail.
5. In the jenniferbazar.com zone, check that Cloudflare isn't blocking AI
   crawlers or managing `robots.txt`. The site is meant to be read by LLMs.

## Post-checks

- `curl -sI https://jenniferbazar.com` returns `200`, and an unknown path
  returns `404`.
- `curl -s https://jenniferbazar.com/robots.txt` doesn't disallow any crawler.
