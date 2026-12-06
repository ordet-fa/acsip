# ADR-0012: Threat model baseline

**Status:** Accepted
**Date:** 2026-12-02
**Last amended:** 2026-12-06 (T1.3 — reconciled with `threat-model.md` v0.1)
**Impact:** High

## Context

Design decisions (crypto, storage, headers, air-gap) are only defensible
against a defined threat model. Without a baseline, each decision is
re-litigated and the system drifts toward either over- or under-
engineering.

The full threat model lives at `docs/spec/threat-model.md` (v0.1 drafted
at T1.3; v1.0 after T1.10). This ADR captures the baseline so that any
change to the system can be measured against it.

Where this ADR and `docs/spec/threat-model.md` v0.1 or later conflict,
**the threat model governs** and this ADR is amended to match. This
baseline establishes the minimum boundary; the full threat model may
refine it in either direction (tighter or looser) with the reasoning
documented there.

## Decision

The baseline threat model is:

**Adversaries in scope:**

| Adversary | Capability | Effect |
| --------- | ---------- | ------ |
| **Passive network adversary** | ISP-level interception, SNI inspection, traffic timing | Blocks connectivity, not content (content is TLS + application-layer encrypted) |
| **Active network adversary** | MITM, TLS downgrade, DNS spoofing | Mitigated by TLS 1.3, HSTS preload, Certificate Transparency; no fallback to plaintext |
| **Server-side adversary** | Legal compulsion, infrastructure seizure | Yields ciphertext only (ADR-0004); server holds no plaintext and no PII |
| **Device adversary** | Physical seizure of submitter device | Mitigated by no-local-storage design (ADR-0010) and panic button |
| **Operator adversary** | Malicious or coerced operator | Mitigated by air-gap (ADR-0006) and chain-of-custody |
| **Supply-chain adversary** | Malicious dependency in client, backend, or CLI | Mitigated by strict contribution policy (ADR-0009), pinned dependencies, SBOM, reproducible builds (ADR-0018) |
| **Site integrity adversary (client-bundle modification)** | Serves modified JS bundle to the submitter | **Partial** — mitigated by SRI (ADR-0017), CSP, and reproducible frontend builds (ADR-0018); not eliminated |
| **Global passive adversary (traffic correlation)** | Correlates submission timing, volume, path with real-world events | **Acknowledged** — not defended by ACSIP; submitters who need this protection SHOULD use Tor |

**Adversaries out of scope:**

| Adversary | Why out of scope |
| --------- | ---------------- |
| **Cryptanalytic break of X25519 / XChaCha20-Poly1305** | Computational infeasibility at present; PQ migration is future work |
| **Adversary with physical access to the air-gapped workstation over time** | Detected by tamper-evident seals, not prevented cryptographically |
| **Adversary with root on submitter's device** | Game over for any client-side crypto; user education reduces, cannot eliminate |

**Assumptions:**

- Submitters access the site via HTTPS (or Tor, with its caveats).
- The operator YubiKey is not compromised.
- The air-gapped machine is physically controlled by the operator.
- Browser CSPRNG is uncompromised.
- Stock mobile browsers on currently-supported OS versions are
  assumed adequate; older devices are not defended against.
- Submitters are ordinary mobile-browser users. Tor is available but
  not required.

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
  `threat-model.md` v0.1 is the current refinement; T1.10 promotes it
  to v1.0.

## Review triggers

- Any change to a cryptographic primitive.
- Any change to the air-gap workflow.
- Any change in the operator's custody model.
- At every phase boundary.
- Any deployment in a new country (Iran, Afghanistan are current;
  new countries require new threat-model review).

## References

- `docs/spec/threat-model.md` (v0.1; v1.0 after T1.10)
- `docs/spec/threat-model/iran.md`
- `docs/spec/threat-model/afghanistan.md`
- `docs/spec/crypto.md`
- `docs/spec/bin-format.md`

## Amendment log

- **2026-12-02** — Initial acceptance.
- **2026-12-06** — Amended to match `threat-model.md` v0.1:
  - DNS poisoning moved from passive to active network adversary
    (spoofing is an injection attack, not passive observation).
  - `pinned TLS` mitigation replaced with `HSTS preload + Certificate
    Transparency`. HPKP is deprecated in modern browsers; the intent
    of the original wording was the preload + CT defense.
  - Client-bundle modification moved from "out of scope" to
    "in scope (partial)"; the mitigation (SRI + CSP + reproducible
    builds) reduces risk and does not eliminate it. Full text in
    `threat-model.md` §3.5.
  - Submission-timing correlation moved from "out of scope" to
    "acknowledged, not defended." ACSIP does not defend against
    global passive adversaries; submitters who need this protection
    are directed to Tor.
  - Cryptanalytic-break row renamed from "Global passive adversary
    breaking X25519" to "Cryptanalytic break of X25519 /
    XChaCha20-Poly1305" for clarity.
  - Compromised YubiKey/PIN remains an assumption, not an explicit
    out-of-scope adversary row. `threat-model.md` §6 lists it as
    explicitly out of scope; this ADR's assumption line is
    equivalent in effect. Future amendment may align the phrasing.
