# ACSIP Cryptography — Normative Construction

**Status:** Normative, v1.0
**Last amended:** 2026-12-06 (T1.3 — §1 correction; see §9)
**Implements:** ADR-0003
**Primitives:** X25519, XChaCha20-Poly1305, BLAKE2b (via libsodium)

## 1. Why this construction

The submitter must encrypt a payload for an operator without prior
key exchange. The operator publishes a static X25519 public key.
The submitter uses it to seal a one-time symmetric key, then encrypts
the payload with that symmetric key.

The construction has three properties that matter here:

1. **Per-submission symmetric key isolation.** Each submission uses
   a fresh symmetric key `K_sym`, sealed to the recipient under
   `crypto_box_seal`. Compromise of one submission's `K_sym` does not
   compromise any other. **Note on terminology:** this is *not*
   forward secrecy in the ratcheted sense. `C_key` carries the
   ephemeral *public* key (32 bytes at offset 0 of `C_key`), so
   compromise of the recipient's long-lived private key allows
   re-derivation of the shared secret for every stored envelope. The
   recipient's long-lived key is the trust anchor and must be
   protected accordingly (YubiKey, ADR-0006). See `threat-model.md`
   §5.
2. **Nonce safety.** XChaCha20-Poly1305 has a 24-byte nonce, so
   random nonces are safe (collision probability is negligible below
   2^96 messages per key; we use one key per submission).
3. **No novel primitives.** All operations are libsodium primitives
   with reference implementations. See ADR-0008.

## 2. Primitives

- **X25519** — Diffie-Hellman on Curve25519, as specified in RFC 7748.
- **XChaCha20-Poly1305** — AEAD with extended nonce, as specified in
  the libsodium documentation (not an IETF RFC; libsodium's
  `crypto_aead_xchacha20poly1305_ietf` construction).
- **BLAKE2b** — used internally by libsodium's sealed box construction
  to derive the nonce, not the key. See §3 step 3.

No other primitives are used. No hash of the plaintext is computed
(integrity is provided by AEAD tag only).

## 3. Client operations (normative)

Given:

- `plaintext` — bytes (already scrubbed)
- `K_pub` — 32-byte recipient public key (verified against the
  embedded trust anchor per `bin-format.md` §7)

Produce:

- `C_key` — 80 bytes
- `C_payload` — `24 + len(plaintext) + 16` bytes

### Step 1 — Generate `K_sym`

```
K_sym = random_bytes(32)      // crypto.getRandomValues
```

### Step 2 — Encrypt the payload

```
nonce = random_bytes(24)
aead_out = crypto_aead_xchacha20poly1305_ietf_encrypt(
              message=plaintext,
              additional_data=(empty),
              nonce=nonce,
              key=K_sym)
C_payload = nonce || aead_out
```

`additional_data` is empty in v1.0. A v1.x extension MAY bind
metadata into the AD; v1.0 readers MUST use empty AD.

### Step 3 — Seal `K_sym`

```
C_key = crypto_box_seal(K_sym, K_pub)
```

`crypto_box_seal` is libsodium's one-shot sealed box
(`crypto_box_curve25519xchacha20poly1305_seal`). Internally:

1. Generate an ephemeral X25519 keypair `(esk, epk)`.
2. Compute `nonce = BLAKE2b(epk || K_pub)` truncated to 24 bytes
   (`_crypto_box_curve25519xchacha20poly1305_seal_nonce`). This is a
   derived nonce, not a random one.
3. Compute `S = X25519(esk, K_pub)`.
4. Derive `K_seal = HChaCha20(zero_nonce, S)`
   (`crypto_box_curve25519xchacha20poly1305_beforenm`). BLAKE2b is
   **not** used for key derivation.
5. Encrypt `K_sym` with `K_seal` under XChaCha20-Poly1305 using
   `nonce`.
6. Output `epk || ciphertext || tag` = 32 + 32 + 16 = 80 bytes.

The ephemeral key `esk` is zeroized internally by libsodium after the
seal operation.

### Step 4 — Zeroize

```
memzero(K_sym)
```

The client MUST zeroize `K_sym` in a `finally` block. This is
best-effort in JavaScript (see ADR-0010 for the limitations).

## 4. CLI operations (normative)

Given:

- `C_key` — 80 bytes
- `C_payload` — arbitrary
- `K_priv` — operator's X25519 private key, held on YubiKey (or a
  file for dev/test only)
- `K_pub` — corresponding public key

Produce:

- `plaintext` — bytes

### Step 1 — Unseal `K_sym`

```
K_sym = crypto_box_seal_open(C_key, K_pub, K_priv)
```

Internally: extract `epk` from `C_key[0..32]`, derive `K_seal` from
`X25519(K_priv, epk)` and `HChaCha20`, decrypt `C_key[32..80]`.

Failure (tampered `C_key`, wrong key) MUST return `DecryptError` and
MUST NOT return partial output.

### Step 2 — Decrypt the payload

```
nonce = C_payload[0..24]
aead_out = C_payload[24..]
plaintext = crypto_aead_xchacha20poly1305_ietf_decrypt(
              ciphertext=aead_out,
              additional_data=(empty),
              nonce=nonce,
              key=K_sym)
```

Failure (tampered `C_payload`) MUST return `DecryptError` and MUST
zeroize `K_sym` before returning.

### Step 3 — Sanity check

```
if len(plaintext) != envelope.plaintext_len:
    return Err(PlaintextLengthMismatch)
```

### Step 4 — Zeroize

```
memzero(K_sym)
```

The CLI MUST use `zeroize` crate (`Zeroizing<Vec<u8>>`) to
guarantee zeroization even on early return / panic. `K_sym` in
particular MUST be wrapped in `Zeroizing` immediately after step 1.

The plaintext returned from step 2 SHOULD also be wrapped in
`Zeroizing`; the TUI dereferences it only to display, then drops
the wrapper.

## 5. Security rationale

**Why `crypto_box_seal` and not a hand-rolled KEM?**
libsodium's sealed box is a well-reviewed, widely deployed
construction. Rolling our own X25519 + HKDF + AEAD combination would
introduce new design surface — precisely what ADR-0008 forbids.

**Why XChaCha20-Poly1305 for the payload?**

- 24-byte nonce means random nonces are safe.
- libsodium's implementation is constant-time on all architectures
  we target.
- Performance in WASM is adequate for our `MAX_PAYLOAD`.

**Why two AEAD layers (sealed key + payload)?**
Sealing the entire payload directly would work, but:

1. It would bound the payload to what fits in one sealed box, limiting
   chunking extensions.
2. The two-layer form separates "who can read this" (the sealed key)
   from "what is this" (the payload ciphertext), which is useful for
   future extensions (e.g., multiple recipients, see ADR-0003's
   rejected alternatives).

**Why not `age`?**
age is a good format but its recipient model (age recipients,
X25519 or SSH) is broader than we need. Our envelope is one-shot;
we do not need age's per-line or per-file recipient flexibility. The
extra implementation surface would be dead code, and dead code is
attack surface.

## 6. What this construction does NOT provide

- **Sender authentication.** The submitter is anonymous by design.
  Any authentication would deanonymize.
- **Forward secrecy relative to recipient key compromise.** `C_key`
  carries the ephemeral *public* key (32 bytes at offset 0 of
  `C_key`); the recipient's long-lived private key is sufficient to
  re-derive the shared secret for every stored envelope. Compromise
  of the recipient's long-lived key after the fact decrypts all past
  submissions. What the construction *does* provide is per-submission
  symmetric key isolation (see §1 point 1): compromise of one
  submission's `K_sym` does not compromise others.
- **Replay protection.** A captured envelope can be replayed at the
  intake server; the server accepts it as a new submission. That is
  a DoS consideration (T3.5), not an integrity consideration. The
  operator sees two identical submissions and can decide what to do.
- **Post-quantum security.** See ADR-0003 for the migration path.
- **Receiver authentication to the submitter.** The submitter trusts
  the `K_pub` served by the site, verified against the embedded
  trust anchor. This is only as strong as the integrity of the served
  bundle (ADR-0017).

## 7. Test vectors

See `bin-format.md` §8 and `test-vectors/`. The three KATs pin the
exact output bytes given fixed ephemeral keys. Any drift in these
KATs is a spec change, not a bug fix.

## 8. Versioning

Any change to the primitives, the order of operations, or the empty
AD in v1.0 is a new format version. v1.0 implementations MUST NOT
silently accept a v1.x construction.

## 9. Amendment log

- **2026-12-06** — §1 point 1 corrected. The prior text claimed
  forward secrecy per submission on the basis that "compromise of the
  recipient's private key after the fact does not decrypt old
  submissions, because the ephemeral private key is gone." That is
  factually incorrect: `C_key` carries the ephemeral *public* key,
  and the recipient's long-lived private key re-derives the shared
  secret for any stored envelope. The corrected property is
  *per-submission symmetric key isolation*. No construction change;
  only the claimed property corrected. §6 gained an explicit bullet
  for "Forward secrecy relative to recipient key compromise" to
  record the limitation positively rather than only as a
  counter-claim. See `threat-model.md` §5 and `acsip-v1.md` §8.3.

- **2026-12-06 (earlier)** — §3 step 3 corrected. Prior text described
  the sealed-box derivation as `K_seal = BLAKE2b(S || epk || K_pub)`
  with no mention of HChaCha20. Actual libsodium construction is
  `nonce = BLAKE2b(epk || K_pub)[:24]` and
  `K_seal = HChaCha20(zero_nonce, X25519(esk, K_pub))`. No
  construction change; text fix only.
