#!/usr/bin/env python3
"""Lists your accounts, schedules a text post for tomorrow on one of them,
reads it back, then cancels it. Nothing is published.

Needs Python 3.8+ and nothing else (standard library only).
Usage: FLENVIO_API_KEY=... python3 schedule_and_cancel.py [account id]
The key needs "See accounts", "See posts" and "Schedule and edit posts".
"""
import json
import os
import sys
import urllib.error
import urllib.request
import uuid
from datetime import datetime, timedelta, timezone

API = os.environ.get("FLENVIO_API_URL", "https://api.flenvio.com")
KEY = os.environ.get("FLENVIO_API_KEY") or sys.exit(
    "Set FLENVIO_API_KEY to an API key from Settings > Developer"
)


def call(method, path, body=None, idempotency_key=None):
    headers = {"x-api-key": KEY}
    if body is not None:
        headers["Content-Type"] = "application/json"
    if idempotency_key:
        # A repeat of the request with the same key returns the first post
        # instead of scheduling a second one.
        headers["Idempotency-Key"] = idempotency_key
    req = urllib.request.Request(
        API + path,
        method=method,
        headers=headers,
        data=json.dumps(body).encode() if body is not None else None,
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            text = res.read().decode()
            return json.loads(text) if text else None
    except urllib.error.HTTPError as err:
        # Errors carry a status, a code and a sentence a person can read.
        sys.exit(f"{method} {path} failed: {err.code} {err.read().decode()}")


accounts = call("GET", "/v1/accounts")
for a in accounts:
    print(f'{a["id"]}  {a["platform"]:<10} {a["accountName"]}  {a["connectionStatus"]}')

account_id = sys.argv[1] if len(sys.argv) > 1 else None
if not account_id:
    sys.exit("Pass one of the ids above to schedule and cancel a test post on it.")

when = (datetime.now(timezone.utc) + timedelta(days=1)).strftime("%Y-%m-%dT%H:%M:%SZ")
created = call(
    "POST",
    "/v1/posts",
    {
        "accountIds": [account_id],
        "caption": "Scheduled from the Flenvio API examples.",
        "scheduledAt": when,
    },
    idempotency_key=f"example-{uuid.uuid4()}",
)
post_id = created["postId"]
print(f"Scheduled post {post_id} for {when}")

post = call("GET", f"/v1/posts/{post_id}")
for log in post["logs"]:
    print(f'  {log["connectedAccount"]["accountName"]}: {log["status"]}')

call("POST", f"/v1/posts/{post_id}/cancel")
print(f"Canceled post {post_id}")
