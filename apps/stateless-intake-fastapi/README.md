# stateless-intake-fastapi

Stateless HTTP intake server for ACSIP `.bin` envelopes.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> Part of [NoH ACSIP](../../README.md). **Not audited.** See
> [ADR-0008](../../docs/adr/0008-no-audit-compensating-controls.md).

## What this is

A FastAPI application that receives encrypted `.bin` envelopes and
writes them to cold storage. It is designed to be **cryptographically
blind** — it holds no private key, cannot decrypt any submission, and
persists no client identifier. Per
[ADR-0004](../../docs/adr/0004-stateless-backend.md) and
[ADR-0005](../../docs/adr/0005-header-stripping.md).

## What it does

- Accepts `POST /api/v1/intake` with `Content-Type: application/octet-stream`.
- Validates the envelope header per `bin-format.md`.
- Writes ciphertext atomically to `/var/ingest/<yyyy>/<mm>/<uuid>.bin`.
- Strips every HTTP header except `Content-Type`, `Content-Length`,
  method, and path.
- Logs only `{request_id, method, path, status, duration_ms, error_code}`.
- Never writes to `/tmp`, never spawns temporary files, never reads a
  body into a `SpooledTemporaryFile`.

## What it does NOT do

- **No accounts, sessions, cookies.** Stateless per ADR-0004.
- **No database.** No Postgres, no SQLite, no Redis.
- **No admin interface.** Retrieval is via the WireGuard-only
  internal endpoint used by `airgap-review-cli`.
- **No decryption.** The server has no key material.
- **No analytics.** Zero telemetry.

## Running locally

```bash
docker compose up
```

The container listens on `http://localhost:8000`. `GET /health`
returns 200 when the process is up. `GET /health/ready` returns 200
only when the storage directory is writable.

Submit a test envelope:

```bash
curl -X POST http://localhost:8000/api/v1/intake \
  -H "Content-Type: application/octet-stream" \
  --data-binary @tests/fixtures/sample-envelope.bin
```

Expected: `200 OK`, empty body, and a new file under
`/var/ingest/`.

## Configuration

Environment variables (see `.env.example`):

| Variable                    | Default             | Purpose                                |
| --------------------------- | ------------------- | -------------------------------------- |
| `APP_ENV`                   | `development`       | `development`, `staging`, `production` |
| `INGEST_DIR`                | `/var/ingest`       | Storage root (must be writable)        |
| `MAX_PAYLOAD`               | `52428800` (50 MiB) | Max envelope size                      |
| `RATE_LIMIT_RPM`            | `60`                | Requests per minute per process        |
| `SENTRY_DSN`                | unset               | Disabled when unset                    |
| `SENTRY_TRACES_SAMPLE_RATE` | `0.0`               | Default 0 to preserve quota            |

## Deployment

See `infra/hardened-intake-infra/` and
[`docs/runbooks/`](../../docs/runbooks/).

The production image runs as a non-root user with a read-only root
filesystem and tmpfs for `/tmp`, `/run`, and `~/.cache`. See
[T3.8](../../docs/tickets/phase-3/T3.8-rootless-docker.md).

## Security guarantees (verified by test)

The following are enforced by `tests/security/` and will fail loudly
if regressed:

- No client header reaches a handler or a log line.
- No file is created under `/tmp` or `/var/tmp` during a request.
- No PII appears in any log line, tested with a hostile fixture.
- Rate-limit buckets are process-global (no per-IP correlation).
- Storage writes are atomic — no partial files remain after failure.

These guarantees are audited by the red-team checklist (T6.6). They
are **not** audited by an external firm (ADR-0008).

## Running tests

```bash
uv run pytest
uv run pytest tests/security/   # the security suite specifically
```

## License

MIT. See [LICENSE](LICENSE).
