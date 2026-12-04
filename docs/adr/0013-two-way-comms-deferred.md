# ADR-0013: Two-way comms deferred to post-MVP

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** Medium

## Context

The original NoH timeline includes a "two-way safe communication
channel" as part of the development outcome. ACSIP v1.0 as specified
is one-way (client submits, operator receives). A two-way channel
implies:

- Operator can send a reply to an anonymous submitter.
- Submitter can respond without revealing identity.

This requires at minimum:

- A reply-token mechanism the submitter holds.
- A dead-drop retrieval path with no persistent identity on the server.
- Ciphertext-at-rest for the reply path.
- Metadata-correlation resistance between submit and retrieve.

That is a distinct protocol problem, not an extension of ACSIP. Adding
it silently to MVP would:

- Expand the threat model.
- Increase surface area in the backend.
- Contradict ADR-0004 (statelessness).

Options:

1. **Fold two-way into MVP.** Rejected. Expands scope and threat model.
2. **Defer to post-MVP.** Adopted.
3. **Never.** Rejected. The user need is real; this is a "when", not
   an "if".

## Decision

Adopt option 2.

**MVP scope:** one-way intake + air-gapped review + public publishing
of sanitized summaries. This is ACSIP v1.0.

**Deferred scope (Phase 8+):** two-way channel. When developed, it will
be a separate protocol (working title: "ACSIP-Reply") with its own
spec, threat model, and ADR.

**Mitigation for MVP:** NoH continues to use existing communication
channels (community outreach, public bulletins, trusted intermediaries)
for anything that requires a response. The platform does not promise
two-way communication. The UI copy does not imply it.

## Consequences

**Positive:**

- MVP ships with a tight threat model and a small attack surface.
- Phase-8 work can be designed against a concrete deployed system.
- No premature commitment to a weak reply mechanism.

**Negative:**

- Submitters cannot get a private response about their specific
  submission. This is a real limitation.
- NoH must be explicit in user education that submission is one-way.

**Neutral:**

- Future ACSIP-Reply work will likely introduce minimal state; that
  state will need its own ADR and a re-review of ADR-0004.

## Alternatives considered

- **Fold into MVP:** rejected on scope.
- **Never:** rejected on user need.
- **Piggyback on existing channels (email):** rejected — email is not
  anonymous.

## Review triggers

- Any post-MVP discussion of two-way communication.
- Any change in NoH's operational need.
- If user research shows that one-way is a blocker for adoption.
