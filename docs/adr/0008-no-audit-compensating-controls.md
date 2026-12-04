# ADR-0008: No external cryptographic audit — compensating controls

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High — every engineer must internalize this

## Context

External cryptographic audits cost $10k–$80k (Radically Open Security,
Trail of Bits, Cure53). The project has no budget for one before 1.0.

Shipping un-audited crypto to vulnerable populations is a real harm.
The threat model is nation-state surveillance. A bug is not a
convenience issue.

Options:

1. **Ship without audit and without compensating controls.** Rejected —
   reckless.
2. **Delay 1.0 until audit is funded.** Rejected — indefinite delay
   harms the populations the project serves.
3. **Ship without audit but with compensating controls proportionate to
   the risk.** Adopted.

## Decision

Adopt option 3. The compensating controls below are **not optional** and
are enforced by CI and review policy.

### 1. No novel cryptographic primitives

- X25519, XChaCha20-Poly1305, and the sealing construction are all
  well-reviewed, widely deployed primitives.
- We use `libsodium-wrappers` (client), `PyNaCl` (backend), and
  `libsodium-sys` or `RustCrypto` (CLI). We do not implement any
  primitive ourselves.
- Adding a new primitive requires an ADR and a crypto reviewer approval.

### 2. Known-answer tests (KATs) from public sources

- Every primitive and construction tested against published vectors
  from RFCs, libsodium's test suite, or Wycheproof.
- Committed as JSON in `docs/spec/test-vectors/`.
- CI runs KATs across all three toolchains on every PR.

### 3. Continuous fuzzing

- `cargo-fuzz` on the Rust `.bin` parser, run nightly.
- `atheris` on the Python HTTP body and envelope parser, run nightly.
- Corpus committed to `crates/airgap-core/fuzz/corpus/`.
- Any fuzz-discovered bug is a security advisory, not a bug fix.

### 4. Two-reviewer rule on security-sensitive paths

- Enforced by CODEOWNERS + branch protection.
- One reviewer must hold the `crypto reviewer` role.
- Veto on security grounds recorded in the PR and in HANDOFF.md.

### 5. Internal red-team pass before every release

- Before tagging a release, a maintainer not involved in the release
  branch performs a scripted adversarial review (checklist in
  `docs/runbooks/red-team-checklist.md`).
- Findings logged in the release PR, whether or not they block.

### 6. Public spec + community review

- `docs/spec/` is public from day 1 of the MVP.
- A 2-week community review period precedes 1.0.
- We invite review from academic cryptography groups, OTF, and the
  broader human-rights tech community.

### 7. Audit-readiness artifact maintained continuously

- `docs/spec/audit-prep.md` is a living document that lists exactly
  what an auditor would need: scope, threat model, invariants, KATs,
  known limitations, test coverage report, SBOM.
- If funding materializes, we hand this document to the auditor and
  start the engagement without a 2-week prep cycle.

### 8. Bug bounty plan documented but not launched until 1.0

- `docs/spec/bounty-plan.md` describes the intended program: scope,
  payout tiers, disclosure timeline.
- Launch requires a small budget ($5k–$10k/yr) to pay out findings.
- Until then, `SECURITY.md` response SLA is the contract.

### 9. Threat model as living document

- `docs/spec/threat-model.md` reviewed at every phase boundary.
- Any PR that changes the threat surface updates it.

### 10. Honest public framing

- `README.md` and `SECURITY.md` state clearly: **not audited**.
- The docs site banner says the same.
- Do not market ACSIP as "secure" — market it as "designed for, and
  tested against, a specific threat model, with documented controls
  and known limitations."

## Consequences

**Positive:**

- Ships without an external audit, with a real security posture.
- Cheap to audit later — audit-prep is 1–2 days of work, not 2 weeks.
- Community review partially substitutes for paid review.
- Fuzzing and KATs catch many bug classes before audit would.

**Negative:**

- Not equivalent to external audit. A determined adversary with an
  audit-grade budget may still find issues we miss.
- Two-reviewer rule slows development, especially on crypto PRs.
- Internal red team is less adversarial than a paid one — bias risk.

## Risk acceptance

We accept residual risk that un-audited crypto may contain
vulnerabilities that would have been caught by a paid audit. Mitigation
is the ten controls above. This risk is documented publicly in the
README and SECURITY.md, and users are warned.

## Review trigger

This ADR is reviewed:

- When an audit is funded (then ADR superseded).
- At every minor version bump (to check controls are still in force).
- On any bug that would plausibly have been caught by an audit.
