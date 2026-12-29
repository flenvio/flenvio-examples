#!/usr/bin/env bash
# Lists the social accounts your API key can publish to. Reads only.
# Needs: curl, jq. Usage: FLENVIO_API_KEY=... ./list-accounts.sh
set -euo pipefail
API="${FLENVIO_API_URL:-https://api.flenvio.com}"
: "${FLENVIO_API_KEY:?Set FLENVIO_API_KEY to an API key from Settings > Developer}"

curl -sS --fail-with-body "$API/v1/accounts" \
  -H "x-api-key: $FLENVIO_API_KEY" |
  jq -r '.[] | [.id, .platform, .accountName, .connectionStatus] | @tsv'
