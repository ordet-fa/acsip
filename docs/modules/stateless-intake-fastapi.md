# Module: stateless-intake-fastapi

> Stateless HTTP intake server for `.bin` envelopes. MIT licensed.

## At a glance

|                       |                                                                                                              |
| --------------------- | ------------------------------------------------------------------------------------------------------------ |
| **Language**          | Python 3.12+                                                                                                 |
| **License**           | MIT                                                                                                          |
| **Distribution**      | PyPI (`stateless-intake-fastapi`); GitHub template                                                           |
| **Primary consumers** | Backend / API engineers deploying an intake server                                                           |
| **Ticket**            | [T3.1](../tickets/phase-3/T3.1-fastapi-skeleton.md)–[T3.8](../tickets/phase-3/T3.8-rootless-docker.md) |

## What it provides

The server half of the ACSIP pipeline:

1. **`POST /api/v1/intake`** — accepts a `.bin` envelope.
2. **Header stripping** — middleware that discards everything except
   `Content-Type`, `Content-Length`, method, and path.
   Per [ADR-0005](../adr/0005-header-stripping.md).
3. **Memory-only upload streaming** — reads from the ASGI receive
   channel; never touches `/tmp`.
4. **Ciphertext cold storage** — atomic write to
   `/var/ingest/<yyyy>/<mm>/<uuid>.bin`.
   Per [ADR-0014](../adr/0014-storage-backend.md).
5. **Log hygiene** — only `request_id, method, path, status,
duration_ms, error_code`. No PII, no client identifiers.
6. **Rate limiting** — process-global, memory-only. Clears on
   restart by design.

## What it deliberately omits

- **No database.** No Postgres, no SQLite, no Redis.
- **No accounts, sessions, cookies.**
- **No decryption.** The server holds no key material.
- **No retrieval endpoint** reachable from the public internet.
- **No admin UI.** Retrieval is via the WireGuard-only endpoint.

## Security properties (verified by test)

- No header from a hostile request reaches a handler or a log line.
- No file is created in `/tmp` during a request (watchdog test).
- No PII in logs, tested with a fixture containing Persian phone,
  address, and name.
- Storage writes are atomic — no partial files after failure.
- Rate-limit buckets are process-global; a client spoofing
  `X-Forwarded-For` does not get per-IP bucketing.

## Constraints

- **Not audited.**
- **Per-process rate limiting** — with N uvicorn workers, the
  effective limit is N× the configured value. Accepted for MVP
  (ADR-0004).
- **No server-side receipt.** The submitter cannot retrieve their
  submission. Per ADR-0013.
- **No query interface.** Operators pull via `airgap pull`. There is
  no way to search or list submissions from the server.

## Getting started

See the [module README](https://github.com/ordet-fa/acsip/blob/main/apps/stateless-intake-fastapi/README.md).

## Related

- [Spec: ACSIP v1](../spec/acsip-v1.md)
- [Spec: `.bin` format](../spec/bin-format.md)
- [ADR-0004: stateless backend](../adr/0004-stateless-backend.md)
- [ADR-0005: header stripping](../adr/0005-header-stripping.md)
- [ADR-0014: storage backend](../adr/0014-storage-backend.md)
