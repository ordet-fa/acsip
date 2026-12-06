# ADR-0003: X25519 + XChaCha20-Poly1305 hybrid construction

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High

## Context

The client must encrypt arbitrary-size payloads (text, voice, image)
so that only the air-gapped operator with the private key can decrypt
them. Requirements:

- No prior key exchange between submitter and operator.
- Public-key encryption so the client only needs the operator's public
  key (hosted publicly on the intake server).
- Forward secrecy for each submission.
- Resistance to nonce reuse (submissions must not weaken each other).
- Fast in a WebAssembly build in mobile browsers.
- Available in libsodium, which is our only client crypto dependency
  (per ADR-0008).
- No novel primitives.

Options considered:

1. **RSA-OAEP + AES-GCM.** Widely deployed but RSA in browser is slow,
   key sizes are large, and WebCrypto's RSA-OAEP API constrains us in
   ways that complicate the panic-button and zeroize story.
2. **`crypto_box` (X25519 + XSalsa20-Poly1305).** Solid, but XSalsa20
   is legacy; libsodium recommends XChaCha20-Poly1305 for new code.
3. **`crypto_box_curve25519xchacha20poly1305_seal` + XChaCha20-Poly1305
   payload encryption.** This is libsodium's "sealed box" construction:
   ephemeral X25519 keypair, HKDF-like derivation to a symmetric key,
   XChaCha20-Poly1305 to encrypt the payload.

## Decision

Adopt option 3. The construction is a two-layer envelope:

**Layer 1 — payload encryption:**

- Client generates a random 32-byte symmetric key `K_sym` via
  `crypto.getRandomValues`.
- Client generates a random 24-byte nonce `N`.
- `C_payload = XChaCha20-Poly1305(K_sym, N, plaintext)`.
  Output format is the standard AEAD output: `N || ciphertext || tag`.

**Layer 2 — key sealing:**

- Generate an ephemeral X25519 keypair `(esk, epk)` via
  `crypto.getRandomValues` for the scalar.
- Compute `nonce = BLAKE2b(epk || K_pub)` truncated to 24 bytes.
- Compute `S = X25519(esk, K_pub)`.
- Derive `K_seal = HChaCha20(zero_nonce, S)`
  (`crypto_box_curve25519xchacha20poly1305_beforenm`).
- `C_key = crypto_box_curve25519xchacha20poly1305_seal(K_pub, K_sym)`.
  This is libsodium's one-shot sealed box; it handles the ephemeral
  key, nonce derivation, and AEAD internally. BLAKE2b is used only
  for the nonce, not for key derivation.
- `C_key` is a fixed-size container: the ephemeral public key (32
  bytes) plus AEAD output (48 bytes for a 32-byte payload) = 80 bytes
  total. See ADR-0002 for the `C_key` length constraint.

**Combined envelope:** `C_key || C_payload`, wrapped per ADR-0002.

**Decryption (operator side, air-gapped CLI):**

- `K_sym = crypto_box_seal_open(C_key, K_pub, K_priv)`.
- `plaintext = XChaCha20-Poly1305-open(K_sym, C_payload)`.
- `K_sym` zeroized immediately after use via `zeroize` (Rust) or
  `sodium_memzero` (libsodium).

**Why two layers?** The sealed box could encrypt the payload directly,
but then the payload size is bounded by what fits in one sealed box
seal call in one operation, and each encrypt requires a fresh ephemeral
key. Two layers means one ephemeral key per submission, and the payload
can be streamed in chunks (chunk boundaries not yet specified; MVP
sends one AEAD operation per envelope up to `MAX_PAYLOAD`).

## Consequences

**Positive:**

- Only reviewed primitives (X25519, XChaCha20-Poly1305, BLAKE2b).
- libsodium is the reference implementation, available in
  `libsodium-wrappers` (client), `PyNaCl` (backend), `libsodium-sys`
  (Rust CLI).
- Forward secrecy per submission because each uses a fresh ephemeral
  key and fresh `K_sym`.
- No nonce-reuse risk: 24-byte nonce, freshly random per submission.
- Deterministic KATs possible via fixed ephemeral keys.

**Negative:**

- Sealed box uses X25519, which is not post-quantum. Harvest-now,
  decrypt-later against a future quantum adversary is possible in
  principle. Accepted for MVP; a PQ-hybrid mode is a 1.1+ consideration.
- Streaming payloads require a chunking spec (T1.2 deferral; MVP sends
  single-shot AEAD up to 50 MiB).

**Neutral:**

- The backend never decrypts. It only stores `C_key || C_payload`.
  This is the "zero-knowledge at rest" guarantee.
- The sealed-box nonce is derived, not random; it is safe because epk
  is fresh per submission. Reusing an ephemeral key would be
  catastrophic. KATs pin ephemeral_sk precisely so the derivation is
  exercised deterministically.

## Alternatives considered

- **RSA-OAEP + AES-GCM:** rejected for size, browser performance, and
  API friction.
- **`crypto_box` with XSalsa20:** rejected for legacy AEAD.
- **age (Rust crate):** rejected because the age format assumes age
  recipients; our envelope is one-shot and operator-side decryption
  does not benefit from age's key-derivation flexibility.
- **PQ hybrid (X25519 + Kyber):** deferred to 1.1.

## Review trigger

- Post-quantum standardization milestones (NIST PQC IR).
- Discovery of a weakness in X25519, XChaCha20-Poly1305, or BLAKE2b.
- Any change in the size or structure of the envelope (ADR-0002 is the
  paired decision).
