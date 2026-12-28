# CLAUDE.md

Guidance for Claude Code in this repository. It holds only what applies
repo-wide; anything tied to specific code is a comment on that code, so read
the file before changing it.

Where every kind of information lives, and how work moves through issues,
branches, PRs and commits:

@CONTRIBUTING.md

## Purpose

The website at jenniferbazar.com, for Dr. Jennifer Bazar, a historian of
psychology. It is a text-only landing page, kept deliberately small: a
placeholder that search engines and LLMs can read correctly.

## Boundaries

- **This repo is public, and the page is about a real person.** Never add a
  work address, email address, phone number or photo, to the page or anywhere
  else in the repo.
- **Every claim about Dr. Bazar has a public source that was read**, not a
  search snippet or an inference. The commit that adds a claim links its source.
- Cloudflare (DNS and Pages) is changed only by Tim.
- **`release` is production, and moves only when Tim asks for a release.**
  Merging to `main` is not a release. PRs into `release` come only from
  `main` ([runbook](docs/runbooks/release.md)).
- **`main` and `release` change only by merging a PR on GitHub**, never by a
  push, and take only signed commits. Rulesets enforce it, for everyone
  ([GitHub configuration](docs/current-state/github.md)).
- **`staging` only receives code.** It is overwritten by every deploy and may
  hold untidy experiments: never merge it, branch from it or open a PR from it.

## Principles

1. **Plain HTML and CSS while the site is one page.** No build step,
   framework, client-side JavaScript or dependencies. The one exception is
   Cloudflare Web Analytics, which Cloudflare adds as it serves the page.
2. **The page's facts appear in more than one place.** The visible text, the
   `<meta>` descriptions and the JSON-LD in `public/index.html` must agree, so
   change them together.

## Commands

```sh
python3 -m http.server -d public   # preview at http://localhost:8000
./deploy-staging.sh                # put this commit on staging.jenniferbazar.com
./release.sh                       # release main to production, only when Tim asks
```

## Architecture

`public/` is the site, served as is. Only jenniferbazar.com is meant to be
found: `public/_headers` and `functions/robots.txt.js`, a Cloudflare Pages
Function, keep staging and every `pages.dev` address out of search. They go by
hostname, so the same files are right on every branch.

Work merges to `main` early, in short-lived branches. Production is the
`release` branch, which `main` is merged into on purpose
([runbook](docs/runbooks/release.md)).

## When to read what

Open these only when the trigger applies. The fact each one is most often
needed for is inlined, so the common case needs no read.

| File | Open it when | Fact you usually want |
| --- | --- | --- |
| [`docs/adr/README.md`](docs/adr/README.md) | Writing or revising an ADR | The changelog goes directly after the header, newest row last |
| [`docs/runbooks.md`](docs/runbooks.md) | Before a change a runbook covers | Runbooks are listed by kind: operational, maintenance, provisioning |
| [`docs/current-state/github.md`](docs/current-state/github.md) | Changing repo settings or rulesets | Rerun `export-github.sh` and commit the diff |
| [`docs/current-state/cloudflare.md`](docs/current-state/cloudflare.md) | Something depends on DNS, redirects, caching or crawler access, or Tim changed a setting | Tim changes settings in the dashboard, then `export-cloudflare.sh` is rerun and the diff committed |
| [`docs/runbooks/change-a-template-derived-file.md`](docs/runbooks/change-a-template-derived-file.md) | Changing a file this repo copied from the template | The PR body gets a `## Template change` section: the gap, the change, and whether it might suit every repo |
