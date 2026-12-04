# Bug Bounty Plan

**Status:** Stub — not launched. Plan documented per ADR-0008, control
#8.
**Launched:** Not yet. Contingent on funding.
**Target launch:** Post-1.0, if funding is secured.

## 1. Purpose

This plan describes the bug bounty program we intend to launch once
funding allows. Publishing the plan now:

- Signals intent to funders and potential bounty sponsors.
- Lets researchers plan ahead.
- Provides a concrete ask for grant applications.

The plan is _not_ a promise of payout until launch. Payout tiers
below are contingent on budget.

## 2. Scope

**In scope:**

| Category                  | Examples                                                                                                  |
| ------------------------- | --------------------------------------------------------------------------------------------------------- |
| Cryptographic correctness | Weakness in the envelope construction, KAT mismatches indicating a bug, side-channel in the client or CLI |
| Client metadata leakage   | EXIF not stripped, referrer leak, cache leak, storage API writes                                          |
| Client key handling       | `K_sym` recovery, key persistence, panic-button failure                                                   |
| Server header stripping   | Any header field reaching a handler or a log line                                                         |
| Server `/tmp` writes      | Any file written to `/tmp` during a request                                                               |
| Server log PII            | Any phone, address, GPS, or name in any log line                                                          |
| Server rate-limit bypass  | No-auth, no-header, or timing-based bypass                                                                |
| CLI decryption            | Plaintext recovery without the private key, parser differential                                           |
| CLI sanitization          | Redaction bypass, exported package containing raw plaintext                                               |
| Infrastructure defaults   | Root user, exposed port, permissive CSP in default configs                                                |
| Supply chain              | Dependency substitution attack path in the published artifacts                                            |

**Out of scope:**

- Physical attacks on the operator.
- Social engineering of NoH personnel or operators.
- Attacks requiring the operator's private key.
- Compromise of the air-gapped machine by an attacker with physical
  access.
- Denial of service above the rate-limit layer (upstream network
  layer).
- Theoretical cryptographic breaks against X25519 / XChaCha20-Poly1305
  (those are published to the IACR ePrint, not us).

## 3. Payout tiers (contingent on funding)

| Severity | Description                                                                    | Payout  |
| -------- | ------------------------------------------------------------------------------ | ------- |
| Critical | Recovers plaintext without the private key, or deanonymizes submitters in bulk | $10,000 |
| High     | Deanonymizes a single submitter, or bypasses the client crypto for a target    | $5,000  |
| Medium   | Metadata leak, log PII, redaction bypass, or reproducible parser differential  | $2,000  |
| Low      | Defense-in-depth issue, hardening recommendation accepted                      | $500    |

Severity classification follows CVSS 3.1 as a starting point, adjusted
for the target threat model (e.g., a bug that only affects users with
an uncompromised device may be scored lower).

## 4. Disclosure timeline

- **Standard:** 90 days from triage to public disclosure.
- **Extended:** mutual agreement, up to 180 days, for complex issues
  that require coordinated fix and re-release across all three
  modules.
- **Accelerated:** if the issue is being exploited in the wild, we
  disclose immediately with a fix.

## 5. Program structure

**Option A (preferred):** Self-hosted. Researchers submit via PGP
email to `security@noh`. Triage within 48 hours. Payout via bank
transfer or privacy-preserving payment (TBD at launch).

**Option B:** HackerOne or a similar platform, if budget allows.

**Rationale for A:** Reduces third-party dependency. The threat model
includes supply-chain and third-party risk; a managed platform adds
one.

## 6. Triage process

1. Report received (PGP-only).
2. Acknowledgment within 48h.
3. Triage within 5 business days.
4. Severity classification documented.
5. Fix priority per `SECURITY.md`.
6. Public disclosure per §4.

Triage is done by a maintainer with the `crypto reviewer` role for
crypto issues, or the lead maintainer for others.

## 7. Launch prerequisites

Before launch, we need:

- [ ] Funding committed for at least 12 months of payouts (~$15k).
- [ ] A designated bounty program lead.
- [ ] PGP key for bounty submissions (separate from `security@noh`,
      or the same key with documented sub-key).
- [ ] A documented process for payout without collecting excessive
      PII from researchers.
- [ ] A public page describing the program, scope, tiers, and
      process.

## 8. Reporting the program to funders

This document is used as the ask when applying for grants. The
specific ask:

> "A bug bounty program with a 12-month runway, targeting a critical
> cryptographic pipeline used by human rights organizations in Iran
> and Afghanistan. Total ask: $15,000 USD."

## 9. What this plan does not commit to

- Specific payout amounts. The tiers above are aspirational and
  subject to funding.
- A specific launch date.
- A specific platform.

They will be finalized at launch.

## 10. If the program is never funded

If no funding is secured:

- `SECURITY.md` response SLA remains the contract.
- Reports are still triaged and fixed.
- Reports are not paid.
- This document remains as a template for a future funder.
