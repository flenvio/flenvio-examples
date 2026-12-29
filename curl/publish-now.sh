#!/usr/bin/env bash
# Publishes a text post to one account right away and waits for the result.
# THIS POSTS FOR REAL: the text appears on the account. Publishing cannot be undone from the API.
# Needs: curl, jq. Usage: FLENVIO_API_KEY=... ./publish-now.sh <account id> "Text of the post"
# The key needs "See posts", "Schedule and edit posts" and "Publish right away".
set -euo pipefail
API="${FLENVIO_API_URL:-https://api.flenvio.com}"
: "${FLENVIO_API_KEY:?Set FLENVIO_API_KEY to an API key from Settings > Developer}"
ACCOUNT_ID="${1:?Pass the id of an account from list-accounts.sh}"
CAPTION="${2:?Pass the text of the post}"

POST_ID=$(curl -sS --fail-with-body -X POST "$API/v1/posts" \
  -H "x-api-key: $FLENVIO_API_KEY" \
  -H "Idempotency-Key: example-$(uuidgen)" \
  -H 'Content-Type: application/json' \
  -d "$(jq -n --arg id "$ACCOUNT_ID" --arg caption "$CAPTION" '{accountIds: [$id], caption: $caption}')" |
  jq -r '.postId')
echo "Post $POST_ID accepted"

# Each account gets its own delivery. Poll until none is still in progress.
for _ in $(seq 1 30); do
  LOGS=$(curl -sS --fail-with-body "$API/v1/posts/$POST_ID" -H "x-api-key: $FLENVIO_API_KEY" | jq -c '[.logs[] | {status, errorMessage, platformPostId}]')
  if echo "$LOGS" | jq -e 'all(.[]; .status == "COMPLETED" or .status == "FAILED")' >/dev/null; then
    echo "$LOGS" | jq .
    echo "$LOGS" | jq -e 'all(.[]; .status == "COMPLETED")' >/dev/null
    exit $?
  fi
  sleep 2
done
echo "Still in progress after a minute; check the post later." >&2
exit 1
