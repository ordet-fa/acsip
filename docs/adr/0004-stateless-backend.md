# ADR-0004: Stateless backend, no database

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High

## Context

The threat model includes legal coercion and infrastructure seizure.
Any state the intake server holds can be compelled, seized, or leaked.
Any identifier the server can correlate can be used to deanonymize
submitters across submissions.

Options:

1. **Postgres + sessions.** Conventional web app. Rich capabilities
   (audit, dashboards, retry, resume). Downsides: state is compellable,
   correlation across submissions is trivial, sessions are identifiers,
   logs of queries leak content and timing.
2. **SQLite + no sessions.** Simpler but same problem: local DB on disk
   is readable, backups are readable, rows correlate.
3. **Stateless.** No DB. No sessions. No cookies. No accounts. Ciphertext
   written to cold storage with an opaque filename. Rate limiting in
   memory only. Logs contain only method/path/status/duration.

## Decision

Adopt option 3.

**What the backend holds:**

- Ciphertext files on disk (`/var/ingest/<uuid>.bin`), nothing else.
- In-memory rate-limit buckets (cleared on restart by design).
- Application logs: method, path, status, duration, opaque request ID.
  No headers, no IPs, no bodies, no query strings.

**What the backend never holds:**

- User accounts, sessions, cookies, tokens.
- Submission IDs that map to anything.
- Metadata about the submitter: no IP, no user agent, no referer, no
  TLS fingerprint, no timing correlation beyond request duration.
- Plaintext of any kind. The backend is cryptographically blind (it has
  no private key).
- Any file in `/tmp`, any cache on disk, any tracing, any analytics.

**Presigned URLs:** not used for submitter-facing paths. A submitted
`.bin` is uploaded via a single POST and acknowledged with a 200 and an
opaque request ID that is not persisted. There is no way to retrieve a
submission by ID from the server.

**Operator access:** does not exist server-side. Operators pull `.bin`
files via a WireGuard-overlay admin endpoint that is bound to loopback
and requires mutual TLS with an operator cert (see ADR-0006). There is
no admin UI on the intake server.

## Consequences

**Positive:**

- Seizure of the server yields nothing but ciphertext blobs and
  request-method/path logs.
- No cross-submission correlation is possible.
- Legal compulsion of the server operator yields nothing useful.
- The server can be rebuilt from scratch with zero data loss for the
  submitter (submissions are already on the operator side if pulled;
  if not, they are gone by design — see Negative below).
- Scaling is trivial: N stateless backends behind a load balancer.

**Negative:**

- No retry/resume. If a submission is uploaded but not pulled before
  the retention window, it is lost.
- No way for the submitter to check status of their submission without
  a two-way channel (see ADR-0013).
- Rate limiting is per-process, not per-deployment (see §7 of
  `HANDOFF.md`).
- No queryable submission log. Operators maintain their own log
  externally (chain-of-custody in ADR-0006).

**Neutral:**

- The system cannot be admin'd remotely. This is intentional.

## Alternatives considered

- **Postgres + sessions:** rejected on compellability.
- **Redis for rate limiting:** rejected on the same reasoning — Redis
  is another service with persistent state that must be seized.
- **Append-only log of submission timestamps:** rejected — the point
  of "no metadata" is no metadata.

## Review trigger

- If a two-way channel is added (ADR-0013), a minimal state may need to
  be introduced. Any such state must be re-evaluated against this ADR.
- If the operator workflow requires server-side submission search, that
  is a re-evaluation trigger.
