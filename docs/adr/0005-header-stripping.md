# ADR-0005: Header stripping strategy

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High

## Context

HTTP headers leak:

- `X-Forwarded-For`, `X-Real-IP`, `Forwarded` — client IP.
- `User-Agent` — device, OS, browser version.
- `Referer` — where the submitter came from.
- `Accept-Language` — likely origin country.
- `Cookie`, `Set-Cookie` — correlation across requests.
- TLS Client Hello fingerprints — device and browser fingerprint via
  JA3/JA4.
- `X-Telegram-*`, `X-Requested-With`, custom app headers.

The threat model includes ISP interception and legal compulsion of the
server operator. Any logged or persisted header is a deanonymization
vector.

Options:

1. **Log everything, promise not to look.** Rejected. Logs are
   compellable. Any leak is permanent.
2. **Log selected fields.** Still leaks whatever is selected. Fragile:
   one misconfiguration and a PII field is persisted.
3. **Strip all headers at the proxy, strip again in app middleware,
   log only method/path/status/duration.** Defense in depth.

## Decision

Adopt option 3.

**At the reverse proxy (Caddy):**

- Configured to overwrite or remove `X-Forwarded-*` except for the
  explicit `X-Real-IP` set to the proxy's own loopback address
  (`127.0.0.1`). This prevents smuggling.
- Access logs disabled by default; if enabled, configured to log
  method, path, status, duration only. Never IP.
- Referer scrubbing: no `Referer` policy enforcement; the header is
  dropped.

**At the FastAPI app middleware (`HeaderStripMiddleware`):**

- Executes before any request handler.
- Reads: `Content-Length` (for size enforcement), `Content-Type` (for
  envelope type enforcement), method, path.
- Discards everything else from the ASGI scope.
- Stores an opaque per-request UUID in scope for log correlation
  (uuid4, not persisted, only in the request lifecycle).

**Logging (`structlog`):**

- Emits only `{level, timestamp, request_id, method, path, status,
duration_ms, error_code?}`.
- Path never includes query string.
- No headers, no IPs, no bodies.

**Purges:**

- After the request, all header dicts are cleared from scope before the
  response is sent.
- The ASGI connection object is not retained beyond the response.

**TLS fingerprint:** Caddy forwards the Client Hello fingerprint to
the app only if explicitly configured. It is not, by default. No JA3/JA4
is logged anywhere.

## Consequences

**Positive:**

- Compromise of the server yields no client PII in logs or caches.
- Legal compulsion of logs yields method/path/status, which is
  effectively useless for deanonymization (path is like
  `/api/v1/intake`, not submitter-specific).
- No accidental PII via framework defaults (FastAPI does not log
  headers by default, but third-party middleware might).

**Negative:**

- Debugging relies on request IDs and client-side reproduction. We
  cannot debug "user agent X has an issue" from the server side.
- Bot/abuse detection based on UA is impossible. We rely on rate
  limiting and content validation.

**Neutral:**

- Rate limiting by IP requires trusting the reverse proxy's `X-Real-IP`.
  In a single-proxy deployment this is the loopback address; the limit
  is per-deployment, not per-client. See `HANDOFF.md` §7 for the
  per-process caveat.

## Alternatives considered

- **Log-all-and-hope:** rejected.
- **Selective logging:** rejected as fragile.
- **No logging at all:** rejected — operational blindness during
  incident response outweighs the privacy gain, given that method/path
  carry no PII.

## Review trigger

- Any change in the deployed reverse proxy.
- Any change in FastAPI middleware ordering.
- Discovery of a framework logging path we did not anticipate.
