# ADR-0014: Storage backend — filesystem + LUKS USB for MVP

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** Medium

## Context

The intake server stores encrypted `.bin` envelopes. Options:

1. **Postgres + BYTEA.** Rejected — adds a DB we do not otherwise have
   (ADR-0004), queryable SQL is a compellable artifact.
2. **S3 / object storage (MinIO, SeaweedFS, cloud).** Attractive for
   scaling. Downsides: additional service, additional config surface,
   and cloud providers are compellable third parties.
3. **Filesystem.** Simple, auditable, portable, no service to secure.
   A directory of `.bin` files named by UUID.

## Decision

Adopt option 3 for MVP.

**Layout:**

- `/var/ingest/<yyyy>/<mm>/<uuid>.bin`
- Files are written atomically: `write to .tmp` → `fsync` → `rename`.
  `.tmp` is in the same directory and is cleaned up on boot.
- Directory permissions: `0750`, owned by the `ingest` user, group
  `ingest`.
- The filesystem is on a dedicated LUKS volume on the intake server.

**Retrieval:**

- Operator pulls via the WireGuard-only internal endpoint (ADR-0006).
- The endpoint serves files by UUID only; no listing without auth.
- Pulled files are removed from the intake server after a confirmation
  round-trip (source hash matches pulled hash).

**Retention:**

- Files not pulled within 30 days are deleted by a cron job. Default
  retention is configurable.
- Deleted files leave no audit trail server-side (ADR-0004); operator
  side has chain-of-custody (ADR-0006).

**Backups:**

- No server-side backups. Any backup would be a second copy of
  ciphertext that must be secured; the risk outweighs the benefit.
- If a backup is required, it must be an encrypted tar stored offline.

## Consequences

**Positive:**

- Trivial to audit: `ls -la /var/ingest` is the entire state.
- Easy to migrate to object storage later — interface is "read/write
  by UUID".
- No third-party service; no query interface; no compellable logs.
- LUKS at rest protects even if disk is physically extracted.

**Negative:**

- Filesystem limits total storage to one volume. For MVP volumes,
  this is fine; a scaling redesign is a future ADR.
- No replication. Disk failure loses unreplicated ciphertext. Accepted:
  operators pull promptly.
- No content integrity beyond AEAD tag validation at decrypt time.

**Neutral:**

- Migration path to S3 is straightforward if the UUID-named-object
  invariant is preserved.

## Alternatives considered

- **Postgres + BYTEA:** rejected on ADR-0004.
- **MinIO:** rejected for added service and cloud-compatibility
  pressure.
- **Cloud object storage directly:** rejected on third-party
  compellability.

## Review triggers

- Volume exceeding 80% capacity.
- Need for geo-redundancy.
- Introduction of a two-way channel (ADR-0013) that changes the write
  pattern.
