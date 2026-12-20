# Provision Cloudflare Pages

Provisioning. For creating the Cloudflare Pages project that serves
jenniferbazar.com. Cloudflare watches this repo: `release` is production, and
other branches, `main` included, get preview deployments.

## Pre-checks

- **The GitHub repo uses SHA-1.** Cloudflare's Git integration
  [can't clone a SHA-256 repo](https://developers.cloudflare.com/pages/platform/known-issues/).
  In a fresh clone, `git rev-parse --show-object-format` prints `sha1`.
- jenniferbazar.com is an active zone in the same Cloudflare account.
- The `release` branch exists, and holds what production should show:
  connecting the project deploys it.

## Steps

1. In the Cloudflare dashboard, create a Pages project connected to this Git
   repository. Choose Pages, not Workers.
2. Set the production branch to `release`, leave the framework preset and build
   command empty, and set the build output directory to `public`.
3. In the project, under **Custom domains**, add `jenniferbazar.com`.
   Cloudflare creates the DNS record.
4. In the jenniferbazar.com zone, check that Cloudflare isn't blocking AI
   crawlers or managing `robots.txt`. The site is meant to be read by LLMs.

## Post-checks

- `curl -sI https://jenniferbazar.com` returns `200`, and an unknown path
  returns `404`.
- `curl -s https://jenniferbazar.com/robots.txt` doesn't disallow any crawler.
- Every `pages.dev` address is closed to crawlers. Check production's and a
  preview's: the header is `noindex`, and `robots.txt` says `Disallow: /`.

  ```sh
  curl -sI https://jenniferbazar-com.pages.dev | grep -i x-robots-tag
  curl -s https://jenniferbazar-com.pages.dev/robots.txt
  ```
