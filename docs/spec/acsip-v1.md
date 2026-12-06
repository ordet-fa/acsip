# ACSIP v1.0 — Anonymous Citizen & Stateless Ingestion Protocol

**Status:** Normative specification, v1.0.0
**Date:** 2026-12-02
**Last amended:** 2026-12-06 (T1.3 — four corrections; see §14)
**Not audited:** This protocol has not undergone external cryptographic
audit. See ADR-0008 and `audit-prep.md`. Use at your own risk.

## 1. Scope

This specification defines a one-way, zero-knowledge data submission
pipeline for individuals facing nation-state surveillance, statelessness,
persecution, or human rights violations. It is designed for high
usability by low-literacy and non-technical submitters on ordinary
mobile browsers.

**In scope:** Submission of a single payload (text, voice, or image)
from a browser to an air-gapped operator workstation, with:

- Client-side metadata stripping.
- Client-side hybrid encryption under an offline operator public key.
- Stateless ciphertext-only storage on a public intake server.
- Air-gapped decryption and operator-side redaction.

**Out of scope (v1.0):**

- Two-way communication (see ADR-0013).
- Multi-recipient submissions.
- Streaming payloads above `MAX_PAYLOAD`.
- Post-quantum resistance.
- Anonymity network integration (Tor is a user-side choice, not part
  of the protocol).

Conformance language: MUST, MUST NOT, SHOULD, SHOULD NOT, MAY per
RFC 2119.

## 2. Terminology

| Term | Definition |
| ---- | ---------- |
| **Submitter** | The individual submitting a payload via a browser |
| **Operator** | The individual who decrypts, reviews, and redacts submissions |
| **Intake server** | The public-facing stateless HTTPS-only server that accepts submissions |
| **Transport machine** | The operator's WireGuard-connected workstation (not the air-gap) |
| **Air-gap** | The isolated review machine with no network interfaces |
| **Publisher** | The machine that serves redacted summaries |
| **Envelope** | The `.bin` file: header + `C_key` + `C_payload` |
| **Payload** | The plaintext the submitter wishes to submit |
| **Recipient key** | The operator's X25519 public key, hosted on the intake server |

## 3. Roles and trust boundaries

ACSIP defines three trust boundaries, each enforced by design:

```
┌───────────────────────────────────────────────────────────────┐
│ CLIENT BOUNDARY (submitter's browser)                         │
│                                                               │
│  plaintext → scrub → encrypt with K_pub → envelope            │
│                                                               │
│  Trusts: the served JS bundle (mitigated by SRI, ADR-0017)    │
│  Does not trust: the intake server, the network               │
└───────────────────────────────────────┬───────────────────────┘
                                        │ HTTPS (TLS 1.3)
                                        ▼
┌───────────────────────────────────────────────────────────────┐
│ SERVER BOUNDARY (intake server)                               │
│                                                               │
│  envelope → validate header → write .bin → 200                │
│                                                               │
│  Holds: ciphertext blobs, no private key, no metadata         │
│  Can decrypt: nothing                                          │
│  Can identify: nothing (see ADR-0004, ADR-0005)               │
└───────────────────────────────────────┬───────────────────────┘
                                        │ WireGuard overlay
                                        ▼
┌───────────────────────────────────────────────────────────────┐
│ OPERATOR BOUNDARY (transport + air-gap)                       │
│                                                               │
│  .bin → decrypt with YubiKey → review → redact → publish      │
│                                                               │
│  Holds: private key on hardware token, plaintext in memory    │
│  Can decrypt: everything                                       │
└───────────────────────────────────────────────────────────────┘
```

- The submitter MUST NOT be required to create an account, provide an
  email address, solve a CAPTCHA, or complete any challenge that could
  serve as an identifier.
- The intake server MUST NOT retain any identifier that links two
  submissions.
- The operator's private key MUST NOT be reachable from the intake
  server.

## 4. Cryptographic construction

ACSIP uses X25519 + XChaCha20-Poly1305 with a sealed-key envelope.
The normative construction is in `crypto.md` and ADR-0003. Summary:

1. Generate a random 32-byte `K_sym`.
2. Encrypt the payload with `K_sym` under XChaCha20-Poly1305 with a
   random 24-byte nonce. `C_payload = nonce || AEAD-output`.
3. Seal `K_sym` to the recipient's X25519 public key using
   `crypto_box_seal`. `C_key` is 80 bytes.
4. Assemble the envelope per `bin-format.md`.

All primitives are provided by libsodium. Implementations MUST NOT
implement any primitive themselves (ADR-0008).

## 5. Envelope format

Normative format is defined in `bin-format.md`. A conformant envelope
MUST be exactly `64 + len(C_key) + len(C_payload)` bytes.

## 6. Protocol phases

### 6.1 Key provisioning (out of band)

The operator generates an X25519 keypair on an air-gapped machine
(ADR-0006, ADR-0016) and publishes the public key `K_pub` to the
intake server as a static asset. `K_pub` is signed by the operator
with a long-lived signing key whose verification key is embedded in
the client package at build time (see `bin-format.md` §7 for the
trust anchor format).

**Rotation:** Two public keys are published at all times during
rotation — `K_pub_current` (new submissions) and `K_pub_previous`
(existing envelopes during a 90-day grace window). See ADR-0016.

### 6.2 Submission (client-side)

A conformant client MUST:

1. Strip metadata from images (EXIF, XMP, IPTC, GPS) by re-encoding
   through a Canvas/OffscreenCanvas buffer. MUST NOT pass through
   audio or video metadata it cannot inspect; SHOULD warn the user
   that device-level metadata MAY be present in such inputs.
2. Generate `K_sym`, the ephemeral X25519 keypair, and the nonce
   using `crypto.getRandomValues` or an equivalent CSPRNG. MUST NOT
   use `Math.random` or any non-cryptographic source.
3. Encrypt the payload (see §4).
4. Assemble the envelope (see `bin-format.md`).
5. Zero `K_sym` and the ephemeral scalar after the envelope is
   assembled (best-effort in JavaScript; see ADR-0010).
6. POST the envelope to the intake server as
   `Content-Type: application/octet-stream`.

A conformant client MUST NOT:

- Persist key material in `localStorage`, `sessionStorage`, cookies,
  IndexedDB, or the Cache API.
- Include any header beyond `Content-Type` and `Content-Length`.
- Include cookies or authorization tokens.
- Include any identifier in the query string.

### 6.3 Intake (server-side)

A conformant intake server MUST:

1. Terminate TLS 1.3 only.
2. Strip all headers except `Content-Type`, `Content-Length`, method,
   and path (ADR-0005).
3. Validate the envelope header per `bin-format.md` before reading the
   body.
4. Reject envelopes exceeding `MAX_PAYLOAD` (default 50 MiB) with 413.
5. Reject malformed headers with 400 and one of the typed errors
   defined in `bin-format.md` §6.
6. Write the envelope to cold storage at a UUID-named path (ADR-0014).
7. Return `200 OK` with an empty body (see §7).
8. Log only `{request_id, method, path, status, duration_ms,
   error_code?}`.
9. Write nothing to `/tmp` or any system cache (ADR-0004).

A conformant intake server MUST NOT:

- Persist any client identifier.
- Correlate submissions.
- Have access to any decryption key.
- Provide a retrieval endpoint reachable from the public internet.

### 6.4 Retrieval and decryption (operator)

Retrieval happens via a WireGuard-only endpoint (ADR-0006). Decryption
happens on the air-gapped machine using the YubiKey. The
`airgap-review-cli` implements:

1. Parse envelope per `bin-format.md`.
2. Decrypt `C_key` using the private key on the YubiKey.
3. Decrypt `C_payload` with the recovered `K_sym`.
4. Zeroize `K_sym` after use.
5. Present plaintext in the TUI for review.
6. Export a redacted, PII-free summary package.

### 6.5 Publishing (publisher)

The publisher serves only operator-approved summaries. The publisher
MUST NOT have access to envelopes or the private key. The pipeline
from operator to publisher is a physical transfer of sanitized
packages (ADR-0006).

## 7. Response contract

On success, the intake server responds `200 OK` with an empty body.
The response MUST NOT contain any identifier the submitter could use
to retrieve their submission — this is a deliberate design choice to
preserve statelessness (ADR-0004).

If the submitter needs confirmation of receipt, it is the operator's
responsibility to communicate via out-of-band channels (ADR-0013).
ACSIP v1.0 does not provide an in-band receipt mechanism.

## 8. Security guarantees

A conformant ACSIP deployment provides:

1. **Zero-knowledge at rest:** The intake server cannot decrypt any
   submission it stores.
2. **Application-layer zero-metadata persistence:** The intake server
   does not persist any network or device identifier at the
   application layer. Network-layer and TLS-termination-layer IP
   metadata exists; its persistence is the hosting provider's policy,
   outside the protocol's guarantee. See `threat-model.md` §5.
3. **Per-submission key isolation:** Each submission uses a fresh
   symmetric key `K_sym`. Compromise of one submission's `K_sym` does
   not compromise any other. Note: the recipient's long-lived private
   key (on the YubiKey) decrypts all envelopes sealed to its public
   key; this bounds the forward-secrecy property relative to
   compromise of the operator's long-term key. See `crypto.md` §1 and
   `threat-model.md` §5.
4. **Denial-of-possession:** Seizure of the intake server yields only
   ciphertext and request-method/path logs.
5. **Client-side metadata stripping:** For images, device and location
   metadata is absent from the envelope.

## 9. Known limitations

The following are documented limitations. They are not bugs and not
part of the protocol's security claims.

1. **Client-side trust.** The submitter must trust the served
   JavaScript bundle. Mitigated by SRI, CSP, and reproducible builds
   (ADR-0017, ADR-0018), not eliminated.
2. **No post-quantum resistance.** A harvest-now-decrypt-later
   adversary can decrypt future submissions when a sufficient
   cryptanalytic capability exists. See ADR-0003 for migration plan.
3. **Traffic analysis.** ACSIP does not protect against a global
   passive adversary correlating submission timing with events. Tor
   or other network-level anonymity is complementary and outside the
   protocol.
4. **No recovery.** A submitter who closes the browser mid-submission
   loses the submission. This is intentional (ADR-0010).
5. **No receipt.** The submitter has no in-band way to confirm
   receipt. This is intentional (ADR-0013).
6. **Audio/video metadata.** The client strips image metadata but
   does not inspect audio or video containers. `MediaRecorder` output
   typically carries no device-identifying metadata; other sources
   might. The client SHOULD warn the submitter.
7. **Submission size.** Limited to `MAX_PAYLOAD` (default 50 MiB).
8. **Operator trust.** A malicious or coerced operator has full access
   to decrypted submissions. Mitigated by air-gap and chain-of-custody
   (ADR-0006), not eliminated.
9. **Compelled device unlock.** The submitter's device may be seized
   and unlocked. Mitigated by panic button and no local storage
   (ADR-0010), not eliminated.

## 10. Versioning

- Format version is signaled in the envelope header (byte offset 4).
- A v1.0 reader MUST reject any envelope with format version != 0x01
  with `UnsupportedVersion`.
- A v1.x reader (major version 1) MUST accept envelopes with format
  version 0x01 and MAY accept 0x02 if a superseding spec defines it.
- Reserved header bytes MUST be zero in v1.0. Any use of them is a
  v1.1 decision, not free-form.

## 11. Conformance

A conformant client:

- Produces envelopes that a conformant CLI can decrypt.
- Passes the KATs in `test-vectors/`.
- Does not use any primitive not defined in §4.

A conformant intake server:

- Passes the security test suite defined in `audit-prep.md` §5.
- Produces storage that contains only ciphertext.
- Logs only the allowlisted fields.

A conformant CLI:

- Parses envelopes per `bin-format.md`.
- Decrypts using the private key held on a hardware token.
- Exports only sanitized summaries.

## 12. Not audited

**This protocol has not undergone external cryptographic audit.**
Compensating controls are documented in ADR-0008. Audit scope, if
funded, is pre-drafted in `audit-prep.md`. Use of this protocol
carries residual risk that would have been reduced by a paid audit.

## 13. References

- `crypto.md` — normative cryptographic construction
- `bin-format.md` — normative envelope format
- `threat-model.md` — threat model and adversary table
- `audit-prep.md` — audit scope, invariants, coverage
- ADR-0002 — envelope format decision
- ADR-0003 — crypto construction decision
- ADR-0004 — stateless backend
- ADR-0005 — header stripping
- ADR-0006 — air-gap workflow
- ADR-0010 — client key handling
- ADR-0016 — key rotation
- ADR-0017 — CSP and SRI
- ADR-0018 — reproducible builds

## 14. Amendment log

- **2026-12-02** — Initial v1.0.0.
- **2026-12-06** — Amended per T1.3:
  - **§2** — `Intake server` definition: `HTTP server` →
    `HTTPS-only server`, consistent with §6.3 requirement to
    terminate TLS 1.3 only.
  - **§8.2** — Qualified the zero-metadata claim. The prior text
    (`does not persist any network or device identifier, at any
    layer`) overclaimed: network-layer and TLS-termination-layer
    IP metadata exists outside the application's control. Corrected
    to `application-layer zero-metadata persistence` with an
    explicit scope note.
  - **§8.3** — Reworded `Forward secrecy` to `Per-submission key
    isolation`. The prior claim (`compromise of the recipient's
    private key after the fact does not decrypt old submissions`)
    was factually incorrect: `C_key` carries the ephemeral *public*
    key, so the recipient's long-lived private key decrypts any
    stored envelope. No construction change; only the claimed
    property corrected. See `crypto.md` §1 and `threat-model.md` §5.
  - **§10** — Clarified format-version acceptance. The prior text
    made 0x01 a `v1.x` value, leaving the reader's obligations
    ambiguous. Corrected to distinguish v1.0 reader (rejects !=
    0x01) from v1.x reader (accepts 0x01, MAY accept 0x02).
