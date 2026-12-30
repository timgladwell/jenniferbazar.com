# Deploy to staging

Operational. Puts the current branch on https://staging.jenniferbazar.com, to
check a change before it is released.

Staging is served from inside the jenniferbazar.com zone, so it gets the same
Cloudflare settings as production. A `pages.dev` address is outside the zone
and gets none of them, so a change that depends on one can look right there
and do nothing in production.

Staging is public, and only kept out of search. Don't put anything on it that
can't be seen by someone with the link.

## Pre-checks

- Everything to deploy is committed.
- Nobody else is using staging: each deploy replaces the last.

## Steps

1. Deploy the current commit:

   ```sh
   ./deploy-staging.sh
   ```

## Post-checks

**Wait about a minute after the deployment succeeds.** Until then some requests
still get the old version, so a check can fail, or pass, for the wrong reason.

- The deployment of `staging` in Cloudflare Pages succeeded, for this commit.
- https://staging.jenniferbazar.com shows the change.
- It is still kept out of search: the first command prints
  `noindex, nofollow`, and the second ends with `Disallow: /`.

  ```sh
  curl -sI https://staging.jenniferbazar.com/ | grep -i x-robots-tag
  curl -s https://staging.jenniferbazar.com/robots.txt
  ```
