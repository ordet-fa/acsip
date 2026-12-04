# Specification

The normative specification for ACSIP v1.0. If code disagrees with
these documents, the code is wrong (or an ADR records the deviation).

!!! warning "Not audited"

    The specification has **not** undergone external cryptographic
    audit. See [audit-prep](audit-prep.md) for the documented scope
    that would be handed to an auditor, and
    [ADR-0008](../adr/0008-no-audit-compensating-controls.md) for the
    compensating controls.

## Read in this order

If you are new to ACSIP, read the spec in this order:

1. **[ACSIP v1.0](acsip-v1.md)** — the protocol: scope, roles, phases,
   guarantees, limitations. This is the entry point.
2. **[Envelope format](bin-format.md)** — the `.bin` wire and storage
   format. Normative byte layout, validation, error taxonomy.
3. **[Cryptography](crypto.md)** — the X25519 + XChaCha20-Poly1305
   construction. Normative operations and rationale.
4. **[Threat model](threat-model.md)** — the adversaries ACSIP is
   and is not designed against. With country-specific sections for
   [Iran](threat-model/iran.md) and
   [Afghanistan](threat-model/afghanistan.md).

## Supporting documents

- **[Problem / solution](problem-solution.md)** — why ACSIP, and why
  not GlobaLeaks or SecureDrop, for NoH's target population. Draft
  for the T1.10 workshop with NoH.
- **[Audit preparation](audit-prep.md)** — scope, invariants, test
  coverage, known limitations. Kept current so a funded audit can
  begin without a ramp-up.
- **[Bug bounty plan](bounty-plan.md)** — documented program, pending
  funding. Not yet launched.

## Test vectors

Normative KATs live in [`test-vectors` directory](test-vectors/). Any
implementation, in any language, must produce byte-identical output
for these fixtures. A KAT mismatch is a spec drift, not a bug fix.

## Versioning

The protocol is versioned by the envelope header's format version
byte (currently `0x01`). The spec document version tracks the
release; the format version tracks the wire format. A v1.1 protocol
with format version `0x02` will be a new spec document; v1.0 readers
must reject `0x02` envelopes.

## Conformance

A conformant ACSIP deployment:

- Produces envelopes that a conformant CLI can decrypt.
- Passes the KATs in `test-vectors` directory.
- Meets the security guarantees in [ACSIP v1.0](acsip-v1.md) §8.

See [ACSIP v1.0](acsip-v1.md) §11 for the full conformance criteria.
