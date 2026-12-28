# Cloudflare configuration

The zone and Pages settings that jenniferbazar.com and
staging.jenniferbazar.com depend on. The facts are in
[`cloudflare-export/`](cloudflare-export/), written by
[`export-cloudflare.sh`](export-cloudflare.sh): rerun it after changing a
setting, and commit the diff. Creating it all from scratch is
[a runbook](../runbooks/provision-cloudflare-pages.md).

Only Tim changes Cloudflare. The zone is shared: `trip.jenniferbazar.com` is a
Worker that belongs to timgladwell/trip-tracker, and zone settings apply to it
too.

## What must stay as it is

- **Every bot and AI-crawler control is off** (`bots.json`). The site is meant
  to be open to search engines and LLMs, and its own `robots.txt` decides who
  may crawl.
- **Staging's DNS record points at `staging.jenniferbazar-com.pages.dev`**, and
  is proxied. Otherwise the hostname serves production.
- **`www` is a proxied record to `192.0.2.1`**, an address that answers
  nothing, so the redirect rule can answer. The rule matches `https://` only;
  Always Use HTTPS brings `http://` to it, in one more hop.
- **The domain sends and accepts no mail**: a null MX record, and SPF, DKIM and
  DMARC records that reject everything. Any mail service has to replace them.

## Why it is set this way

- **Encryption is Full (strict)**, so Cloudflare checks the certificate of the
  server behind it. Pages has a valid one.
- **The minimum TLS version is 1.2.** No current browser or crawler needs less.
- **Web Analytics is on, as an exception to "no client-side JavaScript"**
  (`CLAUDE.md`). Cloudflare adds its script to the page as it is served, on
  staging too, so it is not in `public/index.html`.

## What the export leaves out

- **Anything about the rest of the account.** This repo is public, so the
  script names the fields it writes, and refuses to write an email address.
- **The domain's registration.** The registrar is Spaceship, not Cloudflare.
  Whether it renews automatically is unknown.
