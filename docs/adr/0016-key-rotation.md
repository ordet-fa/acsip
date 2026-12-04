# ADR-0016: Key rotation ceremony

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** Medium

## Context

The operator's private key decrypts every submission. If the key is
compromised, every past and future submission is at risk. Key
compromise vectors: YubiKey theft, YubiKey tampering, operator
coercion revealing the PIN, side-channel extraction.

Without a rotation policy, a single compromise is permanent.

Options:

1. **No rotation.** Rejected. Permanent compromise risk.
2. **Rotate on every compromise only.** Insufficient — compromise may
   be undetected.
3. **Scheduled rotation (annually) plus on-suspicion rotation.**
   Adopted.

## Decision

Adopt option 3.

**Rotation schedule:**

- Scheduled: every 12 months.
- Emergency: on any suspicion of private-key compromise, YubiKey
  theft, or operator coercion.

**Keys in flight:** two public keys are published at all times during
rotation:

- `K_pub_current` — accepts new submissions.
- `K_pub_previous` — retained for decrypting submissions made before
  rotation, for a defined grace window (default 90 days).

**Rotation ceremony (T1.7 runbook: `docs/runbooks/key-ceremony.md`):**

1. Generate new X25519 keypair on the air-gapped machine.
2. Write private key to a _new_ YubiKey.
3. Verify the new keypair by decrypting a test submission.
4. Write the new public key to the intake server (signed release).
5. Update intake server config to publish both keys, marking
   `K_pub_current`.
6. Old YubiKey is retained in a sealed tamper-evident container for
   the grace window, then destroyed with recorded destruction.

**Rotation on compromise:**

1. Immediately disable submission acceptance (503) via the CD
   mechanism.
2. Pull all unretrieved ciphertext to the transport machine.
3. Destroy the compromised YubiKey physically.
4. Generate new keypair, deploy new public key, restore service.
5. Post-mortem ADR if the compromise was material.

**Record-keeping:**

- Ceremony recorded in `docs/runbooks/key-ceremony.md` log section.
- Old-key retention and destruction logged with timestamps, witnesses
  where feasible.

## Consequences

**Positive:**

- Compromise is bounded in time.
- Emergency rotation is a rehearsed procedure.
- Old ciphertext remains decryptable during the grace window.

**Negative:**

- Two-key deployment adds complexity to the CLI (must try both).
- YubiKey inventory must be managed.
- Ceremony is a manual, physical process; a mistake can lose access to
  unretrieved submissions.

**Neutral:**

- Rotation cadence may be relaxed to two years after observing
  operational cost. This ADR will be revised if so.

## Alternatives considered

- **No rotation:** rejected.
- **Rotate every 90 days:** rejected as operationally heavy; risk
  outweighs benefit for a small operator team.
- **Ephemeral keys per submission (no operator key):** rejected —
  operators need to decrypt without a submitter-side secret.

## Review triggers

- Any compromise.
- Any change in YubiKey hardware.
- Any change in operator team composition.
