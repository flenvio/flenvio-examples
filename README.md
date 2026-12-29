# Flenvio API examples

Small, working examples for the [Flenvio](https://flenvio.com) API: list your connected social accounts, schedule a post, read it back, cancel it, and publish one right away.

Flenvio is a social media scheduler and publishing API. One request can publish or schedule a post to Facebook Pages, Instagram, Threads, YouTube, TikTok, LinkedIn (personal profiles) and X. The full documentation is at [flenvio.com/docs](https://flenvio.com/docs).

## Before you start

1. Create a Flenvio account at [flenvio.com](https://flenvio.com) and connect at least one social account.
2. Create an API key in **Settings → Developer**. Give it only the permissions the example needs; each file says which.
3. Put the key in an environment variable. Never put it in a file you commit.

```bash
export FLENVIO_API_KEY="your key here"
```

## The examples

| What it does | curl | Python | Node.js |
| --- | --- | --- | --- |
| List your accounts (reads only) | [`curl/list-accounts.sh`](curl/list-accounts.sh) | in the file below | in the file below |
| Schedule a post for tomorrow, read it back, cancel it. **Nothing is published.** | [`curl/schedule-and-cancel.sh`](curl/schedule-and-cancel.sh) | [`python/schedule_and_cancel.py`](python/schedule_and_cancel.py) | [`node/schedule-and-cancel.mjs`](node/schedule-and-cancel.mjs) |
| Publish a post right away and wait for the result. **This posts for real.** | [`curl/publish-now.sh`](curl/publish-now.sh) | | |

Start with the schedule-and-cancel example: it goes through the whole flow and leaves nothing behind.

```bash
# curl (needs jq)
bash curl/list-accounts.sh
bash curl/schedule-and-cancel.sh <account id>

# Python 3.8+, standard library only
python3 python/schedule_and_cancel.py <account id>

# Node.js 18+, no packages
node node/schedule-and-cancel.mjs <account id>
```

Use an account that takes a text-only post, such as a Facebook Page or a Threads profile. Instagram, YouTube and TikTok need media; see [Upload media](https://flenvio.com/docs/guides/upload-media). A post to X is paid from your X publishing balance.

## AI agents (MCP)

Flenvio has an MCP server, so an agent can use named tools instead of HTTP requests. See [`mcp/`](mcp/README.md).

## Good to know

- **Idempotency.** Every example sends an `Idempotency-Key` when it creates a post. If a request times out and you send it again with the same key, you get the first post back instead of a second one.
- **One delivery per account.** A post has a delivery for each account, with its own status: `SCHEDULED`, `PENDING`, `PROCESSING`, `COMPLETED`, `FAILED` or `CANCELED`.
- **Errors** come with a status, a `code` and a sentence a person can read. See [Errors and rate limits](https://flenvio.com/docs/errors).
- **For agents and scripts that read docs:** [flenvio.com/llms.txt](https://flenvio.com/llms.txt).

## How these were checked

Each script in this repository was run against the Flenvio API before it was published. The publish example was run against a test account, not a live social network.

## Questions

support@flenvio.com

Flenvio is operated by Flevin LLC. It is not affiliated with Meta, Google, TikTok, LinkedIn or X.
