#!/usr/bin/env bash
# Write yesterday's (UTC) visits and top countries to
# site-build/visitors.json, once a day, from Cloudflare Web Analytics
# (the cookieless beacon, so real browsers, not crawlers). Does nothing
# without CLOUDFLARE_ANALYTICS_TOKEN; a failed query keeps the last file.
set -euo pipefail

: "${CLOUDFLARE_ANALYTICS_TOKEN:=}"
[ -n "$CLOUDFLARE_ANALYTICS_TOKEN" ] || exit 0
: "${CLOUDFLARE_ACCOUNT_ID:?}" "${CLOUDFLARE_WEB_ANALYTICS_SITE_TAG:?}"
mkdir -p site-build
out=site-build/visitors.json
day=$(date -u -d yesterday +%F)
[ -f "$out" ] && [ "$(jq -r .date "$out")" = "$day" ] && exit 0

query='query($a: string, $s: string, $from: Time, $to: Time) { viewer { accounts(filter: {accountTag: $a}) {
  total: rumPageloadEventsAdaptiveGroups(limit: 1, filter: {siteTag: $s, datetime_geq: $from, datetime_lt: $to}) { sum { visits } }
  countries: rumPageloadEventsAdaptiveGroups(limit: 5, orderBy: [sum_visits_DESC], filter: {siteTag: $s, datetime_geq: $from, datetime_lt: $to}) { sum { visits } dimensions { countryName } }
} } }'
body=$(jq -n --arg q "$query" --arg a "$CLOUDFLARE_ACCOUNT_ID" --arg s "$CLOUDFLARE_WEB_ANALYTICS_SITE_TAG" \
  --arg from "${day}T00:00:00Z" --arg to "$(date -u +%F)T00:00:00Z" \
  '{query: $q, variables: {a: $a, s: $s, from: $from, to: $to}}')
curl -fsS -m 20 -H "Authorization: Bearer $CLOUDFLARE_ANALYTICS_TOKEN" -H 'Content-Type: application/json' \
  -d "$body" https://api.cloudflare.com/client/v4/graphql \
  | jq -e --arg d "$day" '.data.viewer.accounts[0] | {
      date: $d,
      visitors: (.total[0].sum.visits // 0),
      countries: [.countries[] | [.dimensions.countryName, .sum.visits]]
    }' > "$out.tmp"
mv "$out.tmp" "$out"
