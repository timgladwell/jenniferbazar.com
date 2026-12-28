# Runbooks

Each runbook is a procedure for a specific outcome: pre-checks, steps and
post-checks. What belongs in one is in
[CONTRIBUTING.md](../CONTRIBUTING.md#runbooks).

## Operational

Running the system day to day, and responding when something happens.

| Runbook | For |
| --- | --- |
| [Deploy to staging](runbooks/deploy-to-staging.md) | Checking a change on staging.jenniferbazar.com before it is released |
| [Release to production](runbooks/release.md) | Publishing what is on `main` to jenniferbazar.com |

## Maintenance

Keeping the system healthy: upgrades, audits, sizing.

| Runbook | For |
| --- | --- |
| [Change a template-derived file](runbooks/change-a-template-derived-file.md) | Changing a file this repo copied from the template |

## Provisioning

Creating or recreating something.

| Runbook | For |
| --- | --- |
| [Provision Cloudflare Pages](runbooks/provision-cloudflare-pages.md) | Creating the Pages project, its production and staging domains, and the zone settings they need |

## Retired

| Runbook | What it did | Last version |
| --- | --- | --- |
