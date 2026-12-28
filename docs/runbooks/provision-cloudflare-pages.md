# Provision Cloudflare Pages

Provisioning. For creating the Cloudflare Pages project that serves
jenniferbazar.com and staging.jenniferbazar.com. Cloudflare watches this repo:
`release` is production, `staging` is staging, and only other branches named
`staging*` get a preview. Why the settings are what they are is in
[Cloudflare configuration](../current-state/cloudflare.md).

## Pre-checks

- **The GitHub repo uses SHA-1.** Cloudflare's Git integration
  [can't clone a SHA-256 repo](https://developers.cloudflare.com/pages/platform/known-issues/).
  In a fresh clone, `git rev-parse --show-object-format` prints `sha1`.
- jenniferbazar.com is an active zone in the same Cloudflare account.
- The `release` branch exists, and holds what production should show:
  connecting the project deploys it.
- The `staging` branch exists. [Deploying to staging](deploy-to-staging.md)
  creates it.

## Steps

1. In the Cloudflare dashboard, create a Pages project connected to this Git
   repository. Choose Pages, not Workers.
2. Set the production branch to `release`, leave the framework preset and build
   command empty, and set the build output directory to `public`. Set preview
   deployments to custom branches, including only `staging*`, so that work in
   progress has no public copy.
   Press Shift-Enter after typing `staging*`, then save and reload to check it
   stuck. The form can save an empty list, and then staging stops building
   with no error.
3. In the project, under **Custom domains**, add `jenniferbazar.com`.
   Cloudflare creates the DNS record. Don't add `www` here: a redirected
   hostname never passes Pages' verification, and stays "Verifying".
4. Once a deployment of `staging` has succeeded, add
   `staging.jenniferbazar.com` under **Custom domains** too. Then, in DNS,
   change the target of the `CNAME` it created from
   `jenniferbazar-com.pages.dev` to `staging.jenniferbazar-com.pages.dev`, and
   keep it proxied. Until the target is changed, or if the proxy is off, the
   hostname serves production.
5. Under **SSL/TLS**, for the whole zone, `trip.jenniferbazar.com` included:
   - **Overview:** set the encryption mode to **Full (strict)**.
   - **Edge Certificates:** turn on **Always Use HTTPS**, and set the
     **Minimum TLS Version** to 1.2.
6. Redirect `www` to the apex:
   1. In DNS, add a proxied `A` record for `www` pointing at `192.0.2.1`. The
      address is reserved for documentation and answers nothing: the record
      only puts Cloudflare in the path so the rule below can answer. If the
      rule is ever lost, `www` fails loudly instead of serving a second copy
      of the site.
   2. Under **Rules → Redirect Rules**, create a rule from the "Redirect from
      WWW to root" template, as it comes: `https://www.*` to `https://${1}`,
      301. The query string is part of what the wildcard matches, so it is
      kept with "preserve query string" off.
7. Turn off every Cloudflare bot and AI-crawler control in the zone: Bot Fight
   Mode, AI bot blocking, AI Crawl Control's blocks, and the managed
   `robots.txt`. The site's own `robots.txt` decides who may crawl, and
   jenniferbazar.com is meant to be open to search engines and LLMs alike.
8. Turn on **Web Analytics** for `jenniferbazar.com`, with automatic setup.

## Post-checks

- [`export-cloudflare.sh`](../current-state/export-cloudflare.sh) leaves no
  diff in `docs/current-state/cloudflare-export/`.
- `curl -sI https://jenniferbazar.com` returns `200`, and an unknown path
  returns `404`.
- `curl -s https://jenniferbazar.com/robots.txt` is exactly
  `User-agent: *`, `Allow: /` and the `Sitemap:` line. Anything more means a
  Cloudflare setting is adding to it.
- `curl -sI https://jenniferbazar.com | grep -i x-robots-tag` prints nothing.
- `curl -sI 'https://www.jenniferbazar.com/a?b=1' | grep -i '^location'` is
  `https://jenniferbazar.com/a?b=1`.
- `curl -sI http://www.jenniferbazar.com` is a `301` to an `https://` address.
- Staging passes [its own post-checks](deploy-to-staging.md#post-checks).
- `pages.dev` is kept out of search: the header is `noindex`, and `robots.txt`
  ends with `Disallow: /`.

  ```sh
  curl -sI https://jenniferbazar-com.pages.dev | grep -i x-robots-tag
  curl -s https://jenniferbazar-com.pages.dev/robots.txt
  ```
