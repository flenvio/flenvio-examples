# Connect an AI agent to Flenvio (MCP)

Flenvio has an MCP (Model Context Protocol) server. An agent signs in with a Flenvio API key and can do exactly what that key allows, and nothing more. The full page is [flenvio.com/docs/mcp](https://flenvio.com/docs/mcp).

| | |
| --- | --- |
| Address | `https://api.flenvio.com/v1/mcp` |
| Transport | Streamable HTTP |
| Sign-in | A Flenvio API key in the `Authorization: Bearer` header. There is no OAuth sign-in. |
| Limits per key | 60 requests a minute, of which at most 10 may change something. |
| Registry name | `com.flenvio/flenvio` in the official MCP Registry |

## Claude Code

```bash
claude mcp add --transport http flenvio https://api.flenvio.com/v1/mcp \
  --header "Authorization: Bearer $FLENVIO_API_KEY"
```

## Clients configured with a JSON file

The field names differ a little between clients; check your client's own documentation for a remote HTTP server with a header.

```json
{
  "mcpServers": {
    "flenvio": {
      "type": "http",
      "url": "https://api.flenvio.com/v1/mcp",
      "headers": {
        "Authorization": "Bearer ${FLENVIO_API_KEY}"
      }
    }
  }
}
```

## From your own code

```js
import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';

const client = new Client({ name: 'my-agent', version: '1.0.0' }, { versionNegotiation: { mode: 'auto' } });
await client.connect(
  new StreamableHTTPClientTransport(new URL('https://api.flenvio.com/v1/mcp'), {
    requestInit: { headers: { Authorization: `Bearer ${process.env.FLENVIO_API_KEY}` } },
  }),
);
const { tools } = await client.listTools();
```

## Keep control of what the agent does

- **Give the key the least it needs.** For an agent that drafts and schedules for you to review: "See accounts", "See posts" and "Schedule and edit posts", without "Publish right away".
- **A key with publishing permissions is not held by a workspace's approval step.** What an agent schedules or publishes with such a key goes out without a second person.
- **Leave approval on in your client** for the tools that change things.
- **Revoke the key when the work is done.** Revoking takes effect immediately.

## Tested clients

The server is tested with the official TypeScript client and with Claude Code. Other clients that support a remote Streamable HTTP server with a header should work, but have not been tested by us.
