# ACSIP Threat Model — v0.1

**Status:** v0.1 (drafted by developer team; to be reviewed and
finalized as v1.0 at T1.10 workshop with NoH)
**Date:** 2026-12-02
**Implements:** ADR-0012

## 1. Purpose and scope

This document defines the adversaries ACSIP is designed against,
the mitigations applied, and the adversaries explicitly out of scope.

**Target submitters:** Individuals in Iran and Afghanistan who face
risk from state surveillance, political violence, gender-based
persecution, or statelessness, and who need to submit sensitive
information to NoH.

**Assumptions:**

- The intake server is hosted outside Iran/Afghanistan on infrastructure
  the operator controls.
- The operator team is small and trusted by NoH.
- The submitters are ordinary mobile-browser users, not security
  professionals.
- Some submitters will be illiterate or low-literate.

Country-specific analyses:

- Iran: `threat-model/iran.md`
- Afghanistan: `threat-model/afghanistan.md`

## 2. Adversary table

| Adversary                                         | Capability                                               | In scope? | Mitigation                                                                     |
| ------------------------------------------------- | -------------------------------------------------------- | --------- | ------------------------------------------------------------------------------ |
| **Passive network observer** (ISP, transit)       | Reads all unencrypted traffic; observes SNI, DNS, timing | Yes       | TLS 1.3; application-layer crypto; no metadata in requests                     |
| **Active network attacker**                       | MITM, TLS downgrade, DNS poisoning                       | Yes       | TLS 1.3 only; HSTS; no plaintext fallback; CSP+SRI                             |
| **Server-side adversary**                         | Legal compulsion, physical seizure                       | Yes       | Ciphertext-only storage; no keys server-side; header stripping                 |
| **Cloud / hosting provider**                      | Reads disk, inspects memory                              | Yes       | Same as server-side: no keys, no plaintext, no PII                             |
| **Device adversary** (spouse, family, employer)   | Reads phone, browser history                             | Yes       | No local storage; panic button; no cookie persistence                          |
| **Physical device seizure**                       | Forensic exam of submitter device                        | Yes       | See "not fully mitigated" below                                                |
| **Malicious / coerced operator**                  | Has YubiKey, reviews plaintext                           | Yes       | Air-gap; chain-of-custody; multi-party for high-risk (TBD post-MVP)            |
| **Supply-chain attacker**                         | Poisoned dependency in client or CLI                     | Yes       | Strict contribution; pinned deps; SBOM; reproducible builds                    |
| **Site integrity attacker**                       | Modifies served JS bundle                                | Partial   | SRI + CSP + reproducible build (not eliminated)                                |
| **Global passive adversary**                      | Correlates submission timing with real-world events      | Yes       | Out of scope for ACSIP; submitters should use Tor                              |
| **Cryptanalytic break**                           | Breaks X25519 or XChaCha20-Poly1305                      | No        | Out of scope; see ADR-0003                                                     |
| **Quantum adversary (harvest-now-decrypt-later)** | Records today, decrypts in future                        | Yes       | Out of scope for v1.0; see ADR-0003                                            |
| **Root on submitter device**                      | Full control of browser                                  | No        | Game over for any client-side crypto; user education reduces, cannot eliminate |
| **Root on air-gap machine**                       | Full plaintext access                                    | No        | Physical security; tamper-evident seals; out of scope                          |
| **Operator coercion revealing PIN**               | Attacker forces operator to decrypt                      | Yes       | Human risk; cannot be fully mitigated; drills and training                     |

## 3. Threat categories

### 3.1 Network threats

- **SNI inspection.** The submitter's ISP sees the domain name being
  contacted. Mitigation: the intake site SHOULD be hosted on a domain
  that looks innocuous (a plausible news site, a weather app, a
  cultural portal). This is an operational choice, not a protocol
  guarantee. See ADR-0015 and `guides/community/`.
- **DNS filtering.** The domain may be blocked by national DNS
  filters. Mitigation: operational (multiple domains, CDN, IP-based
  fallback), outside the protocol.
- **TLS interception.** Some Iranian ISPs have been observed serving
  forged certificates. Mitigation: HSTS with preload; the client
  MUST NOT be usable over HTTP; browsers' TLS validation is the
  first line.
- **Traffic timing.** Submission timing correlates with real events
  (e.g., a protest). Mitigation: none in ACSIP; submitters SHOULD
  use Tor (documented in community guides, not required).
- **Traffic volume.** The size of a submission correlates with the
  payload size. Mitigation: none in v1.0. Padding is a v1.1
  consideration.

### 3.2 Device threats

- **Forensic seizure.** A seized device may reveal browser history,
  cached assets, form autofill. Mitigation: no form autofill fields
  that store PII; panic button clears in-memory state; session ends
  cleanly. Not eliminated — cached JS bundles may still be present.
- **Shared device.** Family members may access the phone. Mitigation:
  no persistent state; panic button; incognito guidance.
- **Compromised browser.** Malicious extensions, spyware. Mitigation:
  none — the client cannot detect or defend against a compromised
  runtime.
- **Screenshot / screen recording.** A submitter's screen may be
  photographed while reviewing their submission. Out of scope.

### 3.3 Legal and coercive threats

- **Compulsion of the operator.** The operator may be legally
  compelled to reveal their key or their decrypted submissions.
  Mitigation: air-gap; chain-of-custody; operator training on what
  to do and what not to do. Not eliminable — legal coercion is a
  human problem.
- **Compulsion of the intake server operator** (hosting provider).
  Mitigation: server holds only ciphertext (ADR-0004); request logs
  hold no PII (ADR-0005).
- **Cross-border jurisdiction.** The intake server may be in a
  jurisdiction that cooperates with the submitter's home state.
  Mitigation: operational — pick a jurisdiction deliberately.
- **Legal threats to the submitter.** Submitting may be illegal in
  some jurisdictions. NoH MUST warn submitters in-country.

### 3.4 Social threats

- **Stigma of visiting a "whistleblower" site.** If the URL looks
  like a reporting portal, the submitter is at risk if their device
  history is inspected. Mitigation: embed the intake in a plausible
  site (ADR-0015).
- **Low-literacy UX risk.** A confusing UI may cause the submitter
  to give up, or to reveal their identity accidentally through
  autofill or sharing screenshots. Mitigation: ADR-0015 baseline;
  user testing at T6.1 / T7.6.
- **Social-engineering coercion.** An adversary may impersonate NoH
  to solicit submissions via an insecure channel. Mitigation:
  community education; the official NoH channels for verification.

## 4. What is fully mitigated

These properties hold under the target threat model, assuming the
client bundle is intact and the crypto primitives are sound:

1. Seizure of the intake server reveals no plaintext.
2. Intake server logs contain no PII.
3. Network observers see no payload content or meaningful path.
4. Submissions cannot be correlated server-side.
5. Client-side image metadata (EXIF, GPS) is stripped before
   transmission.
6. Panic button clears in-memory keys and navigates away.

## 5. What is partially mitigated

These properties are improved but not guaranteed:

1. **Device seizure.** Best-effort cleanup; browser caches out of
   our control.
2. **Site integrity.** SRI + CSP + reproducible builds reduce the
   risk of a malicious bundle; they do not eliminate it.
3. **Operator coercion.** Training and air-gap reduce risk;
   determined coercion cannot be defended against.
4. **Traffic correlation.** Tor is a complementary tool, not a
   protocol guarantee.

## 6. What is explicitly out of scope

1. A submitter with a compromised device.
2. A submitter who shares their submission out-of-band.
3. A cryptanalytic break against X25519 or XChaCha20-Poly1305.
4. A post-quantum adversary.
5. Physical attack on the air-gapped machine.
6. An adversary who has compromised the YubiKey or its PIN.
7. Global-scale traffic analysis with the goal of identifying
   specific submitters.

Stating these out of scope is not ignoring them; it is being honest
that ACSIP alone is not sufficient for these adversaries. Community
guides address complementary defenses (Tor, device hygiene, etc.).

## 7. Residual risk acceptance

Residual risks that remain after all mitigations:

- A submitter under active, targeted surveillance by a nation-state
  adversary with endpoint compromise on their device cannot be
  protected by ACSIP. This is fundamental.
- The absence of an external cryptographic audit means a bug may
  exist that would have been found by a paid audit (ADR-0008).
- The air-gap workflow depends on operator discipline; human error
  is possible.

These residual risks are accepted and documented publicly. See
`audit-prep.md` §7 (known limitations).

## 8. Review and revision

This threat model is reviewed:

- At every phase boundary (T1.10, T2.7, T3.7, T4.7, T5.7, T6.6).
- When NoH reports a change in adversary behavior.
- When a new country is targeted (beyond Iran and Afghanistan).
- Any time a submitter reports an incident that suggests a
  mitigation failed.

Changes to this document require lead maintainer approval.
