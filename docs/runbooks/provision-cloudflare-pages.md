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
   Cloudflare creates the DNS record. Don't add `www` here: a redirected
   hostname never passes Pages' verification, and stays "Verifying".
4. Redirect `www` to the apex:
   1. In DNS, add a proxied `A` record for `www` pointing at `192.0.2.1`. The
      address is reserved for documentation and answers nothing: the record
      only puts Cloudflare in the path so the rule below can answer. If the
      rule is ever lost, `www` fails loudly instead of serving a second copy
      of the site.
   2. Under **Rules → Redirect Rules**, create a rule from the "Redirect from
      WWW to root" template: hostname equals `www.jenniferbazar.com`, dynamic
      target `concat("https://jenniferbazar.com", http.request.uri.path)`,
      301, query string preserved.
5. Turn off every Cloudflare bot and AI-crawler control in the zone: Bot Fight
   Mode, AI bot blocking, AI Crawl Control's blocks, and the managed
   `robots.txt`. The site's own `robots.txt` decides who may crawl, and
   jenniferbazar.com is meant to be open to search engines and LLMs alike.

## Post-checks

- `curl -sI https://jenniferbazar.com` returns `200`, and an unknown path
  returns `404`.
- `curl -s https://jenniferbazar.com/robots.txt` is exactly
  `User-agent: *` and `Allow: /`. Anything more means a Cloudflare setting is
  adding to it.
- `curl -sI https://jenniferbazar.com | grep -i x-robots-tag` prints nothing.
- `curl -sI 'https://www.jenniferbazar.com/a?b=1' | grep -i '^location'` is
  `https://jenniferbazar.com/a?b=1`.
- Every `pages.dev` address is closed to crawlers. Check production's and a
  preview's: the header is `noindex`, and `robots.txt` says `Disallow: /`.

  ```sh
  curl -sI https://jenniferbazar-com.pages.dev | grep -i x-robots-tag
  curl -s https://jenniferbazar-com.pages.dev/robots.txt
  ```
