# Audit Preparation

**Status:** Living document, updated at every phase boundary
**Implements:** ADR-0008, control #7
**Last updated:** 2026-12-02
**Version of system described:** Pre-1.0

## 1. Purpose

This document is what we would hand to an external auditor the day
funding lands. It is maintained continuously so that an audit
engagement can begin without a 2-week ramp-up. If this document is
stale at the moment of funding, that is a project failure.

## 2. Scope

**In scope for audit:**

1. **Client cryptographic implementation**
   - `packages/react-zero-knowledge-intake/src/crypto/`
   - `packages/react-zero-knowledge-intake/src/hooks/useZeroKnowledgeUpload.ts`
   - `packages/shared-types/src/envelope.ts`
   - The KATs in `test/kat.test.ts`

2. **Envelope format**
   - `docs/spec/bin-format.md` (normative)
   - `crates/airgap-core/src/envelope.rs` (parser)
   - `apps/stateless-intake-fastapi/app/services/envelope_validation.py` (backend header validation)

3. **CLI decryption**
   - `crates/airgap-core/src/decrypt.rs`
   - `crates/airgap-core/src/signer/*.rs`
   - The KATs run against the CLI

4. **Intake server security guarantees**
   - Header stripping (ADR-0005): `app/core/middleware/header_strip.py`
   - `/tmp` avoidance (ADR-0004): `app/api/intake.py`,
     `app/services/storage.py`
   - Log hygiene: `app/core/logging.py`
   - Storage atomics: `app/services/storage.py`
   - Rate limiting: `app/core/rate_limit.py`

**Out of scope for audit (unless separately engaged):**

- Ansible playbooks, Terraform modules, Caddy config — operational
  hardening, tested by T5.7 but not audited as code.
- The React UI beyond the crypto hooks.
- The TUI redaction workspace (a UI for a human review process, not
  a crypto boundary).
- The KATs themselves (auditor uses them, but a KAT bug is a spec
  bug, not an audit finding).

## 3. Threat model

See `threat-model.md`. The auditor is asked to validate that the
mitigations in §4 of that document actually hold against the
adversaries in §2 of that document.

## 4. Cryptographic invariants

The auditor is asked to verify these invariants:

### Invariants over the client

| ID    | Invariant                                                           | Where tested                |
| ----- | ------------------------------------------------------------------- | --------------------------- |
| I-C-1 | Every `K_sym` is freshly random per submission                      | T2.2 unit test              |
| I-C-2 | Every nonce is freshly random per submission                        | T2.2 unit test              |
| I-C-3 | `K_sym` and ephemeral scalar are zeroized after assembly            | T2.2 unit test              |
| I-C-4 | No key material is written to any storage API                       | T2.2 unit test (spy)        |
| I-C-5 | The envelope matches the KATs byte-for-byte                         | T2.5                        |
| I-C-6 | `K_pub` is verified against the embedded trust anchor before use    | T2.2 unit test              |
| I-C-7 | Image metadata (EXIF, XMP, GPS) is absent from the envelope payload | T2.3 unit test + Playwright |

### Invariants over the intake server

| ID    | Invariant                                                                     | Where tested              |
| ----- | ----------------------------------------------------------------------------- | ------------------------- |
| I-S-1 | Handler scope contains only `Content-Type`, `Content-Length`, method, path    | T3.2 unit test            |
| I-S-2 | Logs contain only `request_id, method, path, status, duration_ms, error_code` | T3.2 unit test            |
| I-S-3 | No new files appear under `/tmp` or `/var/tmp` during a request               | T3.3 unit test (watchdog) |
| I-S-4 | Storage write is atomic: `.tmp` → `fsync` → `rename`, no partial writes       | T3.4 unit test            |
| I-S-5 | No header content from a hostile request appears in any log line              | T3.7 security test        |
| I-S-6 | Rate limit is process-global (no per-IP correlation)                          | T3.5 unit test            |
| I-S-7 | Server does not hold, request, or verify any private key                      | grep + test               |
| I-S-8 | `plaintext_len` field is never trusted by the server                          | T3.3 code review          |

### Invariants over the CLI

| ID    | Invariant                                                                            | Where tested     |
| ----- | ------------------------------------------------------------------------------------ | ---------------- |
| I-K-1 | `K_sym` is zeroized after every decrypt, including on error                          | T4.3 unit test   |
| I-K-2 | Plaintext is returned in `Zeroizing<Vec<u8>>`                                        | T4.3 code review |
| I-K-3 | Parser rejects every malformed envelope with the typed error from `bin-format.md` §6 | T4.2 unit + fuzz |
| I-K-4 | `PlaintextLengthMismatch` is enforced                                                | T4.3             |
| I-K-5 | `FileSigner` refuses to run without `--dev` and warns                                | T4.3             |
| I-K-6 | TUI session state is encrypted on disk and deleted on exit                           | T4.4 unit test   |
| I-K-7 | Export refuses targets outside removable media                                       | T4.5             |

### Cross-cutting invariants

| ID    | Invariant                                                   | Where tested             |
| ----- | ----------------------------------------------------------- | ------------------------ |
| I-X-1 | The client produces envelopes the CLI can decrypt           | T6.1 E2E                 |
| I-X-2 | The KATs pass in all three implementations                  | T2.5, T4.2, CI           |
| I-X-3 | Two consecutive submissions share no server-side identifier | T3.7 test_no_correlation |
| I-X-4 | CSP hashes match the built bundle                           | T5.5 + Playwright        |
| I-X-5 | Release binaries are reproducible                           | T4.6 CI                  |

## 5. Test coverage

At time of audit engagement, provide:

- Coverage report for `packages/react-zero-knowledge-intake/src/crypto/`
  (target ≥ 90% line, ≥ 85% branch).
- Coverage report for `crates/airgap-core/src/` (target ≥ 90% line).
- Coverage report for `apps/stateless-intake-fastapi/app/core/` and
  `app/services/` (target ≥ 85% line).
- Fuzz coverage: cumulative corpus size, hours fuzzed, no crashes
  outstanding.
- Security test suite (`tests/security/`) — pass/fail per test.

Regenerate this section at every phase boundary with current numbers.

## 6. Known limitations (auditor is asked to confirm these are accurate)

1. **Not post-quantum.** X25519 and XChaCha20-Poly1305 are not
   quantum-resistant. Harvest-now-decrypt-later applies (ADR-0003).
2. **Client-side trust.** The client bundle can be substituted by an
   adversary who controls the origin (ADR-0017 mitigates, does not
   eliminate).
3. **No receipt mechanism.** The submitter cannot confirm receipt
   (ADR-0013).
4. **No receipt replay protection.** A captured envelope can be
   replayed; DoS only (T3.5).
5. **Operator trust.** A malicious or coerced operator can read
   everything (ADR-0006 mitigates physically, not cryptographically).
6. **Per-process rate limiting.** Uvicorn with N workers means N× the
   configured limit (T3.5, HANDOFF §7).
7. **JavaScript zeroization is best-effort.** GC may copy buffers
   (ADR-0010).
8. **Audio metadata not scrubbed.** `MediaRecorder` output is treated
   as metadata-free; other sources may carry metadata.
9. **No padding.** Payload size is visible on the wire (v1.1
   consideration).

## 7. Known issues / deviations

Tracked in `HANDOFF.md` §4. At audit time, provide the current
deviations table with rationale for each deviation.

## 8. SBOM

Provide the current `sbom.cdx.json` for each module. Generated per
release (T7.1) and on every commit (CI).

The auditor is asked to review:

- Direct cryptographic dependencies (`libsodium-wrappers`, `PyNaCl`,
  `libsodium-sys`) and their versions.
- Transitive dependencies that could affect timing, randomness, or
  memory handling.

## 9. Build reproducibility

- Rust CLI: reproducible per ADR-0018. Auditors are given the
  `Dockerfile` and `rust-toolchain.toml`.
- Client bundle: reproducible but not required to be
  byte-identical — the auditor verifies the source-to-bundle mapping
  via SRI hashes.
- Backend image: reproducible but not required.

## 10. Questions we would ask an auditor

We would ask the auditor to answer:

1. Does the client implementation match `crypto.md` §3 exactly, with
   no shortcuts or optimizations that weaken the construction?
2. Is the `crypto_box_seal` usage correct? Are there any substitution
   attacks that the sealed-box-only form allows that the two-layer
   form does not?
3. Does the CLI zeroize `K_sym` on every failure path, including
   panics?
4. Are there any header fields, on any HTTP path, that the intake
   server logs or stores that could correlate submissions?
5. Is the KAT coverage sufficient? Are there primitive-level KATs
   (Wycheproof) that should be added?
6. Are there any obvious side-channel concerns in the TUI display
   path that could leak plaintext (e.g., terminal scrollback)?
7. Does the air-gap workflow (ADR-0006) have any gaps where plaintext
   or key material could transit a networked machine?
8. What compensating control, if any, is missing from ADR-0008?

## 11. What we would not ask an auditor to do

- Design a new protocol. We are not asking "is this a good design" —
  we are asking "does this implementation match this design and does
  the design hold against this threat model."
- Audit the human process. That is T6.5 / T6.6 territory.

## 12. Maintenance

This document is updated:

- At every phase boundary.
- On any change to `crypto.md`, `bin-format.md`, or `threat-model.md`.
- On any change to the test suite's structure (new invariant).
- At the start of any actual audit engagement (as the kickoff
  document).

If this document is more than 30 days stale, that is a warning sign
that ADR-0008 is not being followed. Record the staleness in
`HANDOFF.md`.
