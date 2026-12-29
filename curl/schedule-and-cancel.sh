#!/usr/bin/env bash
# Schedules a text post for tomorrow on one account, reads it back, then cancels it.
# Nothing is published. A safe way to try the API end to end.
# Needs: curl, jq. Usage: FLENVIO_API_KEY=... ./schedule-and-cancel.sh <account id>
# The key needs "See posts" and "Schedule and edit posts".
set -euo pipefail
API="${FLENVIO_API_URL:-https://api.flenvio.com}"
: "${FLENVIO_API_KEY:?Set FLENVIO_API_KEY to an API key from Settings > Developer}"
ACCOUNT_ID="${1:?Pass the id of an account from list-accounts.sh}"

# Tomorrow at this time, in UTC (GNU date, then BSD/macOS date).
WHEN=$(date -u -d '+1 day' +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -v+1d +%Y-%m-%dT%H:%M:%SZ)

# The Idempotency-Key makes a repeat of this request return the same post
# instead of scheduling a second one.
POST=$(curl -sS --fail-with-body -X POST "$API/v1/posts" \
  -H "x-api-key: $FLENVIO_API_KEY" \
  -H "Idempotency-Key: example-$(uuidgen)" \
  -H 'Content-Type: application/json' \
  -d "$(jq -n --arg id "$ACCOUNT_ID" --arg when "$WHEN" \
    '{accountIds: [$id], caption: "Scheduled from the Flenvio API examples.", scheduledAt: $when}')")
POST_ID=$(echo "$POST" | jq -r '.postId')
echo "Scheduled post $POST_ID for $WHEN"

curl -sS --fail-with-body "$API/v1/posts/$POST_ID" \
  -H "x-api-key: $FLENVIO_API_KEY" |
  jq '{id, scheduledAt, deliveries: [.logs[] | {account: .connectedAccount.accountName, status}]}'

curl -sS --fail-with-body -X POST "$API/v1/posts/$POST_ID/cancel" \
  -H "x-api-key: $FLENVIO_API_KEY" >/dev/null
echo "Canceled post $POST_ID"
