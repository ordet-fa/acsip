# ADR-0012: Threat model baseline

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High

## Context

Design decisions (crypto, storage, headers, air-gap) are only defensible
against a defined threat model. Without a baseline, each decision is
re-litigated and the system drifts toward either over- or under-
engineering.

The full threat model lives at `docs/spec/threat-model.md` (drafted at
T1.3). This ADR captures the baseline so that any change to the system
can be measured against it.

## Decision

The baseline threat model is:

**Adversaries in scope:**

| Adversary                     | Capability                                            | Effect                                                                                                        |
| ----------------------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| **Passive network adversary** | ISP-level interception, DNS poisoning, SNI inspection | Blocks connectivity, not content (content is TLS + application-layer encrypted)                               |
| **Active network adversary**  | MITM, TLS downgrade                                   | Mitigated by TLS 1.3, HSTS, pinned TLS; no fallback to plaintext                                              |
| **Server-side adversary**     | Legal compulsion, infrastructure seizure              | Yields ciphertext only (ADR-0004); server holds no plaintext and no PII                                       |
| **Device adversary**          | Physical seizure of submitter device                  | Mitigated by no-local-storage design (ADR-0010) and panic button                                              |
| **Operator adversary**        | Malicious or coerced operator                         | Mitigated by air-gap (ADR-0006) and chain-of-custody                                                          |
| **Supply-chain adversary**    | Malicious dependency in client, backend, or CLI       | Mitigated by strict contribution policy (ADR-0009), pinned dependencies, SBOM, reproducible builds (ADR-0018) |

**Adversaries out of scope:**

| Adversary                                                                  | Why out of scope                                                               |
| -------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| **Global passive adversary breaking X25519**                               | Computational infeasibility at present; PQ migration is future work            |
| **Adversary with physical access to the air-gapped workstation over time** | Detected by tamper-evident seals, not prevented cryptographically              |
| **Adversary with root on submitter's device**                              | Game over for any client-side crypto; user education reduces, cannot eliminate |
| **Adversary that can modify the client bundle served to the submitter**    | Mitigated by SRI (ADR-0017) and reproducible frontend builds; not eliminated   |
| **Traffic analysis of submission timing**                                  | Mitigated by Tor for high-risk users; not by ACSIP alone                       |

**Assumptions:**

- Submitters access the site via HTTPS (or Tor, with its caveats).
- The operator YubiKey is not compromised.
- The air-gapped machine is physically controlled by the operator.
- Browser CSPRNG is uncompromised.

## Consequences

**Positive:**

- Every design decision has a rationale tied to a specific adversary.
- Out-of-scope adversaries are documented, so we do not accidentally
  pretend to defend against them.
- Any PR can be evaluated against this baseline.

**Negative:**

- Baseline may be too coarse for some specific deployments; local
  threat-model refinement is expected.
- Reviewing every change against the threat model is a discipline that
  erodes under pressure.

**Neutral:**

- Threat model is expected to be revised as we learn from deployment.

## Review triggers

- Any change to a cryptographic primitive.
- Any change to the air-gap workflow.
- Any change in the operator's custody model.
- At every phase boundary.
- Any deployment in a new country (Iran, Afghanistan are current;
  new countries require new threat-model review).

## References

- `docs/spec/threat-model.md`
- `docs/spec/threat-model/iran.md`
- `docs/spec/threat-model/afghanistan.md`
