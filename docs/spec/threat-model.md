# ACSIP Threat Model — v0.1

**Status:** v0.1 (drafted; to be finalized as v1.0 at T1.10)
**Date:** 2026-12-06
**Implements:** ADR-0012
**Supersedes:** 2026-12-02 draft

## 1. Purpose and scope

This document defines the adversaries ACSIP is designed against, the
mitigations applied, the residual risks accepted, and the adversaries
explicitly out of scope. It is the normative threat model for every
phase-boundary review (T1.10, T2.7, T3.7, T4.7, T5.7, T6.6).

**Target submitters:** Individuals in Iran and Afghanistan who face
risk from state surveillance, political violence, gender-based
persecution, or statelessness, and who need to submit sensitive
information to NoH. Some submitters are low-literacy; some face
physical risk.

**Assumptions (tested, see §9):**

- The intake server is hosted outside Iran and Afghanistan on
  infrastructure the operator controls. Reachability from inside the
  target countries is an operational concern, not a protocol
  guarantee.
- The operator team is small and trusted by NoH. Multi-party custody
  is deferred post-MVP (ADR-0006).
- Submitters are ordinary mobile-browser users, not security
  professionals. Tor is available but not required.
- The browser CSPRNG is uncompromised. Stock mobile browsers on
  currently-supported OS versions are assumed adequate. Older devices
  are not defended against.
- Some submitters are illiterate or low-literate, and some share
  devices.

**Country-specific analyses:** `threat-model/iran.md`,
`threat-model/afghanistan.md`. Section 8 summarizes the
protocol-relevant differences.

## 2. Adversary taxonomy

Adversaries are classified into four tiers by what ACSIP does about
them. The **`Defends?`** column is one of:

- **Full** — under the assumptions above, the adversary gains no
  useful capability from an ACSIP submission.
- **Partial** — the mitigation meaningfully reduces risk without
  eliminating it; residual risk recorded in §7.
- **Acknowledged** — ACSIP does not defend against this adversary,
  but explicitly names it as user-side or future-work mitigation
  (Tor, PQ migration, community education). Submitters who need
  protection from this adversary must use the named complementary
  defense.
- **No** — explicitly out of scope, no analysis, no mitigation.

The **`Category`** column records the adversarial dimension: T
(technical), L (legal), P (physical), S (social).

| Adversary | Category | Capability | Defends? | Mitigation / handling |
|-----------|----------|-----------|----------|------------------------|
| Passive network observer (ISP, transit, IXP) | T | Reads unencrypted traffic; observes SNI, DNS, packet timing, volume | Full (content) / Partial (metadata) | TLS 1.3; application-layer crypto; header stripping (ADR-0005). See §3.1. |
| Active network attacker | T | MITM, TLS downgrade, DNS spoofing, BGP hijack | Full | TLS 1.3 only; HSTS preload; CT; CSP+SRI (ADR-0017); no plaintext fallback. See §3.1. |
| Server-side adversary | T, L | Legal compulsion of hosting provider; infrastructure seizure; disk inspection | Full | Ciphertext-only storage (ADR-0004); no server-side keys. See §3.3. |
| Hosting / cloud provider | T | Reads disk; inspects memory; sees edge IP metadata | Full (disk) / Partial (edge) | No keys server-side; header stripping. Edge IP metadata is recorded but not linked to submissions. See §3.1, §5. |
| Mobile carrier / cellular network | T | IMSI correlation; SMS interception; carrier-level DPI; cell-tower location | Partial | Payload is E2E encrypted under TLS + app-layer. Carrier metadata (SIM registration, location) is not defended by ACSIP; see §3.1 and country files. |
| Device adversary (intimate partner, family, employer) | P, S | Physical access to unlocked device; reader of notifications; potential coercive control | Partial | No persistent state; panic button (T2.4); no autofill of PII. See §3.2, §3.4. |
| Physical device seizure (post-hoc forensic) | P | Forensic examination of submitter device | Partial | No local storage (ADR-0010); best-effort in-memory zeroization; browser caches out of our control. See §3.2, §5. |
| Coerced device unlock at checkpoint | P | Forced unlock of device in the submitter's physical presence | No | Out of ACSIP scope. See §6; country files note the risk. |
| Malicious / coerced operator | P, L | Has YubiKey; reviews plaintext; may be legally compelled or physically coerced | Partial | Air-gap (ADR-0006); chain-of-custody (runbook); multi-party custody deferred. See §3.3, §5. |
| Supply-chain attacker | T | Poisoned dependency in client, backend, or CLI | Partial | Strict contribution (ADR-0009); pinned deps; SBOM; reproducible builds (ADR-0018). See §3.5. |
| Site integrity attacker (client-bundle modification) | T | Serves modified JS bundle to the submitter | Partial | SRI + CSP + reproducible frontend build (ADR-0017, ADR-0018). Not eliminated. See §3.5, §5. |
| Decoy-site content-injection attacker (CMS/XSS) | T | Compromises the plausible host site and injects script at the shared origin, reaching the ACSIP client | Partial | Operational: iframe with strict CSP isolation; separate subdomain; operator-selected host site. See §3.5. |
| Global passive adversary (correlation) | T | Correlates submission timing, volume, and network path with real-world events | Acknowledged | Not defended by ACSIP. Submitters who need this protection SHOULD use Tor. See §5. |
| Post-quantum adversary (harvest-now, decrypt-later) | T | Records envelopes today, decrypts when a cryptanalytic capability exists | Acknowledged | Not defended in v1.0. Migration path in ADR-0003. See §5. |
| Cryptanalytic break of X25519 / XChaCha20-Poly1305 | T | Breaks the primitives | No | Out of scope. See §6. |
| Root on submitter device | T | Full control of browser | No | Game over for any client-side crypto. See §6. |
| Root on air-gap machine | T, P | Full plaintext access | No | Physical security; tamper-evident seals. See §6. |
| Compromised YubiKey or compromised PIN | P | Attacker has the token or the PIN | No | Out of scope. See §6. |

## 3. Threat categories

### 3.1 Network threats

**Passive network observer.** The ISP or transit network sees TLS
traffic. SNI reveals the domain unless ECH is negotiated; DNS may
leak. Payload and app-layer metadata are protected by TLS 1.3 and
the ACSIP envelope. Packet timing and volume are *not* hidden: a
submitter's activity pattern correlates with real-world events. See
§5.

**Active network attacker.** MITM and TLS downgrade are defended
against by TLS 1.3 only, HSTS preload, and Certificate Transparency.
The client MUST NOT fall back to HTTP. DNS spoofing is defeated by
TLS validation, not by trusting DNS.

**Mobile carrier.** Target submitters are mobile-first. Carrier-level
DPI is common in Iran; SIM registration requirements bind mobile
numbers to national IDs in both countries. ACSIP cannot change what
the carrier sees at the transport layer. Submitters for whom carrier
metadata is itself a risk MUST use a network the carrier does not
control (Tor over cellular, or a Wi-Fi network they trust — noting
that "trusted Wi-Fi" is a strong assumption in both countries).

**Traffic-shape correlation.** Volume correlates with payload size.
Padding is deferred to v1.1. Submitters for whom payload size is
itself sensitive (e.g., a submission whose size correlates with an
identifiable event) SHOULD wait before submitting or pad at the
application layer themselves.

### 3.2 Device threats

**Forensic seizure (post-hoc).** A seized device may reveal browser
history, cached assets, form autofill, or screenshots. ACSIP mitigates
with no persistent state, no autofill of PII, and a panic button that
clears in-memory keys and navigates away. Browser caches and the
device filesystem are outside ACSIP's control. Recorded as partial
in §5.

**Coerced unlock at a checkpoint.** An adversary with physical access
to the submitter and the device can force biometric or PIN unlock.
ACSIP cannot defend against this. Country files (§Iran, §Afghanistan)
note prevalence. Out of scope (§6).

**Shared device.** Family members, spouses, or household members may
have access to the phone. ACSIP's mitigations: no persistent state,
no autofill, panic button, and UI guidance for incognito mode.
Gendered household surveillance patterns are noted in the country
files. This threat intersects with §3.4 (social).

**Local malware / stalkerware.** Commercial spyware and state-aligned
implants are outside ACSIP's defense. Browser extensions with
broad permissions can read DOM and clipboard. Out of scope (§6).

**Screenshot / screen recording.** A submitter's screen may be
photographed while composing. Out of scope.

**Compromised browser runtime.** Malicious extensions, rooted OS,
modified browser. Out of scope.

### 3.3 Legal and coercive threats

**Operator coercion.** The operator may be legally compelled to
reveal the YubiKey, PIN, or decrypted content, or physically coerced.
Air-gap and chain-of-custody reduce but do not eliminate this.
Recorded as partial in §5; multi-party threshold custody is a v1.1
consideration (ADR-0006).

**Server-side compulsion.** The hosting provider may be legally
compelled or its infrastructure seized. The server holds only
ciphertext (ADR-0004). Request logs hold no PII (ADR-0005) but do
hold request IDs, method, path, status, duration, and error code.
Edge IP metadata exists at the network / TLS-termination layer;
whether it is persisted is the hosting provider's policy, not a
protocol guarantee.

**Jurisdiction.** Hosting jurisdiction matters. A jurisdiction with
an MLAT or intelligence-sharing arrangement with the submitter's
home state may be worse than one without. This is an operational
decision. Note: jurisdictions outside both target countries are
mandatory (§1 assumption); the specific jurisdiction is a T1.10
decision (open question 7 in `problem-solution.md`).

**Legal risk to the submitter.** Submitting may itself be criminalized
in the target countries. NoH MUST warn submitters in-country. See
country files for context.

**Legal risk to local partners.** NoH's in-country staff, facilitators,
or fixers face their own legal exposure. ACSIP's threat model is
written for submitters; NoH's operational threat model for staff is
outside this document but is a real risk.

### 3.4 Social threats

**Stigma.** A visible "whistleblowing" footprint on a shared or
inspected device endangers the submitter. The plausible-site embedding
strategy (ADR-0015) mitigates by making the site look like an
unremarkable news, culture, or education site. Note: this shifts
threat into §3.5 (site integrity). See §5.

**Low-literacy and comprehension risk.** A confusing UI may cause
the submitter to give up, or to accidentally leak identity through
autofill, screenshot-sharing, or misinterpretation of a security
warning. Concrete failure modes to design against:

- The submitter does not read a "this is not a secure channel" warning
  and submits from a compromised network.
- The submitter shares a screenshot of the UI (including any URL or
  on-screen metadata) via a messaging app.
- The submitter saves the submission in a browser tab that persists
  to session restore.
- The submitter does not understand that "no receipt" is a feature,
  and expects a confirmation, leading them to submit twice or to
  contact NoH in a way that reveals their submission.
- The submitter cannot identify the panic button when needed.

Mitigation is via ADR-0015 (RTL + low-literacy baseline), T2.7
(accessibility review), T7.6 (NoH training). The threat model's job
is to name these failure modes so the UX tickets can be tested
against them.

**Language comprehension.** The initial UI plan is English, Persian,
and Dari (`problem-solution.md` §6 #3). Pashto — one of Afghanistan's
two primary languages — is omitted. Submitters who read Pashto but
not Dari may not be able to use the UI safely. This is a material
risk, not a translation-priority quibble. Tracked in HANDOFF §5;
decision at T2.8.

**Social-engineering coercion.** An adversary may impersonate NoH
to solicit submissions via an insecure channel, or to warn a submitter
off the platform. Community education is the only defense. NoH's
official verification channels are outside this document.

**Household coercion (gendered).** In both target countries, women
and girls face elevated household surveillance (device inspection
by family members, coerced disclosure of contacts and content).
Gendered threat patterns are noted in the country files. The panic
button and no-persistent-state design are the relevant ACSIP
mitigations; they reduce but do not eliminate this risk.

### 3.5 Site integrity and supply chain

**Client-bundle modification.** If the served JS bundle is altered,
the submitter's crypto runs under the attacker's control and
plaintext leaks. Mitigations: SRI (ADR-0017), CSP, reproducible
frontend builds (ADR-0018), and code review. Partial defense in §5.

**Decoy-site content injection.** If the plausible host site shares
an origin with the ACSIP client and has a CMS-level or XSS
vulnerability, an attacker can inject script at the same origin and
reach the client's runtime. This threat is *not* covered by the
"bundle integrity" mitigation because the attacker doesn't modify
the bundle — they run alongside it. Mitigations are operational:

- Serve the ACSIP client from a separate origin or subdomain that the
  host site cannot inject into.
- If iframing is used, use strict CSP + sandbox attributes on both
  the host page and the client frame.
- Host-site operator is a trust party for the decoy strategy; the
  threat model must record this dependency.

The specific isolation architecture is a T3.2 / T5.5 decision; the
threat-model's job is to name it as a first-class threat and not let
it hide under "site integrity attacker."

**Supply-chain attack.** A malicious dependency in the client,
intake server, or CLI can exfiltrate or substitute crypto behavior.
Mitigations: strict contribution policy (ADR-0009), pinned
dependencies, SBOM, reproducible builds (ADR-0018). Partial defense
in §5; residual risk in §7.

## 4. Mitigation-to-component mapping

Mitigations map to **protocol phases** (per `acsip-v1.md` §6). Each
row names the phase, the component, the threat addressed, and the
implementing ticket. "Per phase" in the ticket AC is resolved here as
protocol phase, not project phase; project-phase ownership is in the
rightmost column.

| # | Phase | Component | Threat | Mitigation | Impl. ticket |
|---|-------|-----------|--------|------------|--------------|
| M1 | Key provisioning | Air-gapped key-gen | Operator key compromise | YubiKey custody; ceremony runbook | T1.7, T4.3 |
| M2 | Submission | Browser client | Passive network | TLS 1.3; app-layer envelope | T2.2, T5.5 |
| M3 | Submission | Browser client | Active network | HSTS preload; CT; CSP+SRI | T5.5 |
| M4 | Submission | Browser client | Image metadata | Canvas re-encode; EXIF/GPS strip | T2.3 |
| M5 | Submission | Browser client | Shared device | No persistent state; panic button | T2.4 |
| M6 | Submission | Browser client | Client-bundle tamper | SRI + CSP + reproducible build | T5.5, T4.6 |
| M7 | Submission | Browser client | Decoy-site XSS | Separate origin / strict sandbox | T3.2, T5.5 (open) |
| M8 | Submission | Transport | TLS downgrade | TLS 1.3 only; no plaintext fallback | T5.5 |
| M9 | Intake | FastAPI | Header-based correlation | Header stripping (allowlist) | T3.2 |
| M10 | Intake | FastAPI | Body-based correlation | No query-string identifiers; empty 200 | T3.3 |
| M11 | Intake | FastAPI | `/tmp` leak | Memory-only streaming | T3.3 |
| M12 | Intake | FastAPI | DoS / flooding | Rate limiting (memory-bound) | T3.5 |
| M13 | Intake | Storage | Server seizure | Ciphertext-only; UUID paths | T3.4 |
| M14 | Intake | Logging | PII in logs | Allowlist log fields | T3.2 |
| M15 | Retrieval | WireGuard endpoint | Network exposure of retrieval | WireGuard overlay only | T5.4 |
| M16 | Decryption | airgap-review-cli | Plaintext at rest | Zeroize; `Zeroizing<Vec<u8>>` | T4.3 |
| M17 | Decryption | airgap-review-cli | Operator coercion | Air-gap; chain-of-custody | T1.7, T6.5 |
| M18 | Decryption | airgap-review-cli | Malicious input | `.bin` parser + fuzz corpus | T4.2, T6.3 |
| M19 | Publishing | Exporter | PII in export | Redaction TUI; sanitized package | T4.4, T4.5 |
| M20 | All | Build/CI | Supply chain | Pinned deps; SBOM; reproducible | T4.6, T7.1 |

## 5. Partially mitigated and acknowledged

### Partially mitigated

1. **Edge IP metadata.** The intake server does not persist IP as
   PII in its application logs. Network-layer and TLS-termination
   layers see it; persistence there is the hosting provider's policy.
2. **Client-bundle integrity.** SRI + CSP + reproducible builds
   reduce the risk of a modified bundle. They do not eliminate it.
3. **Decoy-site isolation.** Shared-origin XSS is mitigated by
   origin separation and sandboxing. It is not eliminated if the
   host site is compromised.
4. **Device seizure.** Best-effort cleanup; browser caches out of
   our control.
5. **Operator coercion.** Training and air-gap reduce risk; determined
   coercion cannot be defended against.
6. **Supply chain.** Pinning + review + reproducible builds reduce
   risk; novel attack on a well-reviewed dependency is possible.

### Acknowledged, not defended by ACSIP

1. **Global passive adversary correlating timing, volume, or path
   with real-world events.** Submitters who need this protection
   SHOULD use Tor. Documented in community guides.
2. **Post-quantum harvest-now-decrypt-later.** Out of v1.0 scope;
   ADR-0003 records the migration path. The threat model does not
   pretend otherwise.
3. **Compromise of the operator's YubiKey *after* a submission.**
   The sealed envelope is designed so the ephemeral key is gone;
   but the recipient's long-lived private key on the YubiKey is
   still the decryption path for any envelope the operator can
   still retrieve. This bounds the "forward secrecy" claim — see
   the correction noted in §7 of this document and in HANDOFF §5.
   What ACSIP actually provides is per-submission symmetric key
   isolation: compromise of one submission's `K_sym` does not
   compromise others.

## 6. Explicitly out of scope

The following are outside ACSIP's threat model. They are named here
so they cannot be mistaken for defended threats:

1. A submitter with a compromised device (root, malicious OS).
2. A submitter who shares their submission out-of-band.
3. A cryptanalytic break against X25519 or XChaCha20-Poly1305.
4. A post-quantum adversary (harvest-now, decrypt-later) — see §5.
5. A sustained physical attack on the air-gapped machine over time.
6. An adversary who has compromised the YubiKey or its PIN.
7. Coerced device unlock at a checkpoint (physical presence).
8. Global-scale traffic analysis by an adversary willing to expend
   nation-state resources to correlate timing — see §5.
9. Compromise of a submitter's mobile carrier or mobile number.
10. Compromise of a decoy host site's CMS to inject into the ACSIP
    client without origin separation — this is *defended partially*
    via M7 but not eliminated; see §5.

## 7. Residual risk acceptance

Accepted risks after all ACSIP mitigations:

1. **Endpoint compromise.** A submitter under active, targeted
   nation-state surveillance with endpoint compromise cannot be
   protected by ACSIP. This is fundamental.
2. **No external cryptographic audit.** ADR-0008 records the
   compensating controls. A bug may exist that a paid audit would
   have found. This is documented publicly in `audit-prep.md`.
3. **Human operator error.** The air-gap workflow depends on operator
   discipline. Training and drills reduce but do not eliminate error.
4. **Shared-origin host-site compromise.** Decoy-site strategy
   reduces stigma and SNI exposure; it introduces a trust dependency
   on the host site's security posture.
5. **Pashto-language comprehension gap.** Afghan submitters who read
   Pashto but not Dari may be unable to use the UI safely until
   T2.8 resolves language coverage. Recorded as an accepted risk
   pending T2.8.

## 8. Country summary

Full analyses in `threat-model/iran.md` and
`threat-model/afghanistan.md`. Differences that affect protocol or
operator design:

| Dimension | Iran | Afghanistan |
|-----------|------|-------------|
| Network centralization | High — NIN, TIC, national DPI at scale | Low — fragmented ISPs, per-provider filtering |
| SNI filtering | Systematic | Provider-dependent, less systematic |
| TLS interception | Observed historically | Rarely documented, not assumed absent |
| Tor accessibility | Blocked at network level; bridges required | Less systematically blocked; bridges usually not needed |
| Internet shutdowns | During unrest (2019, 2022 documented) | Localized, provincial-level |
| Primary adversary | IRGC / MOIS, domestic ISPs | Taliban GDI, physical enforcement |
| Legal framework | Cybercrime law, foreign-agent laws, apostasy risk | Taliban decrees, sharia-influenced |
| Physical enforcement | Checkpoint device inspection documented | Checkpoints; house-to-house |
| Gender-based risk | High | Extremely high under Taliban edicts |
| Language coverage | Persian | Dari, Pashto |

Confidence markers and T1.10 deferrals are in the country files.

## 9. Review and revision

Reviewed at every phase boundary (T1.10, T2.7, T3.7, T4.7, T5.7,
T6.6), on any change in adversary behavior reported by NoH, on any
deployment in a new country, and on any incident suggesting a
mitigation failed.

Changes require lead maintainer approval. Changes to the adversary
table require the same reviewer count as ADR-0009 applies to
`docs/spec/` paths.

**Versioning:** this document is v0.1 at T1.3. T1.10 promotes to
v1.0. Phase boundaries thereafter produce v1.x point releases.

## 10. Open questions for T1.10

1. Is single-operator custody acceptable for v1.0, or is threshold
   custody a launch requirement?
2. Which hosting jurisdiction satisfies NoH's legal-risk posture?
3. Is Tor the recommended network for high-risk submitters, or is
   there an in-country-preferred alternative?
4. What is NoH's incident-response protocol when a submitter reports
   being identified?
5. Is Pashto a launch requirement, or can it defer to v1.1?
6. Does NoH's existing infrastructure constrain the decoy-site
   architecture, or is origin separation fully in our control?
7. What languages must the panic button and security warnings be
   available in before launch?
8. What is the accepted policy for edge IP metadata persistence at
   the hosting provider?
