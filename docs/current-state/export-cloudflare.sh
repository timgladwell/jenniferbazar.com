#!/usr/bin/env bash
# Writes the Cloudflare settings docs/current-state/cloudflare.md describes into
# cloudflare-export/. Read-only.
#
# This repo is public and the account holds other projects, so only named
# fields of this site's own configuration are written: never the account, email
# addresses, other projects, or the values of environment variables.
#
# Needs jq, and a token from Cloudflare's "Read all resources" template. It is
# read from CLOUDFLARE_API_TOKEN, then 1Password, then a hidden prompt. Don't
# put it on the command line, where it lands in shell history.
set -euo pipefail
cd "$(dirname "$0")"
domain=jenniferbazar.com
project=jenniferbazar-com
api=https://api.cloudflare.com/client/v4

token=${CLOUDFLARE_API_TOKEN:-}
if [[ -z $token ]] && command -v op >/dev/null; then
  token=$(op read 'op://violet/Cloudflare Read All Token/credential')
fi
[[ -n $token ]] || read -rsp 'Cloudflare read-only API token (hidden): ' token

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

# get <path>: the endpoint's result. Any failure stops the export, so a partial
# one never replaces a good one. The token goes in by stdin, not as an argument
# that other processes could see.
get() {
  local body
  body=$(curl -s -m 30 -H @- "$api/$1" <<<"Authorization: Bearer $token")
  if ! jq -e '.success' <<<"$body" >/dev/null 2>&1; then
    echo "Error: $1: $(jq -r '[.errors[]?.message] | join("; ")' <<<"$body" 2>/dev/null)" >&2
    return 1
  fi
  jq '.result' <<<"$body"
}
# save <file> <path> <jq filter>
save() {
  local result
  result=$(get "$2")
  jq -S "$3" <<<"$result" >"$out/$1.json"
}

found=$(get "zones?name=$domain")
zone=$(jq -r '.[0].id // empty' <<<"$found")
account=$(jq -r '.[0].account.id // empty' <<<"$found")
[[ -n $zone ]] || { echo "Error: this token can't see $domain." >&2; exit 1; }
z=zones/$zone

save zone "$z" '{name, status, type, plan: .plan.name, name_servers, original_registrar}'
save dns "$z/dns_records?per_page=500" '[.[] | {type, name, content, proxied, ttl, priority, comment}] | sort_by(.type, .name, .content)'
save dnssec "$z/dnssec" '{status, ds}'
save bots "$z/bot_management" .
save url_normalization "$z/url_normalization" .
save managed_transforms "$z/managed_headers" 'map_values([.[] | select(.enabled) | .id])'
save page_rules "$z/pagerules" '[.[] | {targets, actions, priority, status}]'
save ip_access_rules "$z/firewall/access_rules/rules" '[.[] | {mode, configuration, notes}]'
save worker_routes "$z/workers/routes" '[.[] | {pattern, script}]'
save worker_domains "accounts/$account/workers/domains?zone_id=$zone" '[.[] | {hostname, service}]'
save email_routing "$z/email/routing" '{enabled, status}'
save certificates "$z/ssl/certificate_packs" '[.[] | {type, hosts, status, certificate_authority, validity_days}] | sort_by(.type)'
save web_analytics "accounts/$account/rum/site_info/list?per_page=50" \
  "[.[] | select(.ruleset.zone_name == \"$domain\") | {auto_install, rules}]"
save pages "accounts/$account/pages/projects/$project" '{
  name, subdomain, production_branch, domains,
  build: (.build_config | {build_command, destination_dir, root_dir}),
  source: (.source.config | {owner, repo_name, production_deployments_enabled, preview_deployment_setting, preview_branch_includes, preview_branch_excludes}),
  environments: (.deployment_configs | map_values({compatibility_date, compatibility_flags, env_var_names: ((.env_vars // {}) | keys)}))}'

# The bulk list omits these; each only answers on its own path.
settings=$(get "$z/settings")
for s in fonts ssl_automatic_mode rum speed_brain nel; do
  one=$(get "$z/settings/$s")
  settings=$(jq --argjson one "$one" '. + [$one]' <<<"$settings")
done
jq -S 'map({(.id): (if has("value") then .value else .enabled end)}) | add' <<<"$settings" >"$out/settings.json"

# The index has no rules in it, so each ruleset made for this zone is fetched.
index=$(get "$z/rulesets")
rulesets='[]'
for id in $(jq -r '.[] | select(.kind == "zone") | .id' <<<"$index"); do
  one=$(get "$z/rulesets/$id")
  rulesets=$(jq --argjson one "$one" '. + [$one]' <<<"$rulesets")
done
jq -S '[.[] | {phase, rules: [.rules[]? | {description, enabled, expression, action, action_parameters}]}] | sort_by(.phase)' <<<"$rulesets" >"$out/rulesets.json"

if grep -rnE '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]' "$out"; then
  echo "Error: the export has an email address in it, so nothing was written." >&2
  exit 1
fi
rm -rf cloudflare-export
mkdir cloudflare-export
cp "$out"/*.json cloudflare-export/
echo "Wrote cloudflare-export/. Review it with git diff."
