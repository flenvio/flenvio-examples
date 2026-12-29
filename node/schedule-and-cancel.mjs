#!/usr/bin/env node
// Lists your accounts, schedules a text post for tomorrow on one of them,
// reads it back, then cancels it. Nothing is published.
//
// Needs Node.js 18+ and nothing else (built-in fetch).
// Usage: FLENVIO_API_KEY=... node schedule-and-cancel.mjs [account id]
// The key needs "See accounts", "See posts" and "Schedule and edit posts".
import { randomUUID } from 'node:crypto';

const API = process.env.FLENVIO_API_URL ?? 'https://api.flenvio.com';
const KEY = process.env.FLENVIO_API_KEY;
if (!KEY) {
  console.error('Set FLENVIO_API_KEY to an API key from Settings > Developer');
  process.exit(1);
}

async function call(method, path, body, idempotencyKey) {
  const res = await fetch(API + path, {
    method,
    headers: {
      'x-api-key': KEY,
      ...(body ? { 'Content-Type': 'application/json' } : {}),
      // A repeat of the request with the same key returns the first post
      // instead of scheduling a second one.
      ...(idempotencyKey ? { 'Idempotency-Key': idempotencyKey } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  // Errors carry a status, a code and a sentence a person can read.
  if (!res.ok) throw new Error(`${method} ${path} failed: ${res.status} ${text}`);
  return text ? JSON.parse(text) : null;
}

const accounts = await call('GET', '/v1/accounts');
for (const a of accounts) {
  console.log(`${a.id}  ${a.platform.padEnd(10)} ${a.accountName}  ${a.connectionStatus}`);
}

const accountId = process.argv[2];
if (!accountId) {
  console.error('Pass one of the ids above to schedule and cancel a test post on it.');
  process.exit(1);
}

const when = new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString();
const created = await call(
  'POST',
  '/v1/posts',
  { accountIds: [accountId], caption: 'Scheduled from the Flenvio API examples.', scheduledAt: when },
  `example-${randomUUID()}`,
);
console.log(`Scheduled post ${created.postId} for ${when}`);

const post = await call('GET', `/v1/posts/${created.postId}`);
for (const log of post.logs) {
  console.log(`  ${log.connectedAccount.accountName}: ${log.status}`);
}

await call('POST', `/v1/posts/${created.postId}/cancel`);
console.log(`Canceled post ${created.postId}`);
