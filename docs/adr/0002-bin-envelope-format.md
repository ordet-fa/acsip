# ADR-0002: `.bin` envelope format v1

**Status:** Accepted
**Date:** 2026-12-02

## Context

The client, backend, and CLI all handle the same encrypted envelope.
The format is the contract. It must be:

- Length-prefixed (no ambiguity, no reliance on EOF).
- Versioned (1.0 ships; 1.1 must be decodable by 1.0 CLI with a clear
  error if unsupported).
- Robust to truncation.
- Cheap to validate before decryption.
- Fuzzable.

## Decision

The envelope is a fixed 64-byte header followed by two length-prefixed
ciphertext segments.

```
Offset  Len  Field
------  ---  --------------------------------------------------
0       4    Magic: 0x41 0x43 0x53 0x49 ("ACSI")
4       1    Format version: 0x01
5       1    Flags (reserved, 0x00 in v1)
6       2    Reserved (0x00 0x00)
8       8    C_key length (u64, big-endian)
16      8    C_payload length (u64, big-endian)
24      8    Plaintext payload length before encryption (u64)
32      8    Timestamp — Unix seconds (u64, big-endian)
40      24   Reserved (0x00)
64      ...  C_key bytes (length from offset 8)
        ...  C_payload bytes (length from offset 16)
```

Constraints enforced by the parser:

- `magic == ACSI`
- `version == 0x01` (reject otherwise with `UnsupportedVersion`)
- `flags == 0` in v1
- `reserved` must be zero
- `C_key length` in [48, 128] (X25519 sealed key is 80 bytes:
  32-byte ephemeral public key + 48-byte AEAD output; allowance for
  future schemes)
- `C_payload length` ≤ `MAX_PAYLOAD` (configurable, default 50 MiB)
- Total file size == 64 + `C_key length` + `C_payload length`
- `plaintext payload length` ≥ 0 and ≤ `MAX_PAYLOAD`

## Test vectors

Committed to `docs/spec/test-vectors/` as JSON:

```json
{
  "name": "kat-1",
  "ephemeral_sk_hex": "<fixed>",
  "recipient_pk_hex": "<fixed>",
  "plaintext_hex": "48656c6c6f",
  "envelope_hex": "<expected .bin output>"
}
```

Three initial KATs: empty payload, 1-byte payload, 64-byte payload.
Each with a fixed ephemeral key so ciphertext is deterministic.

## Consequences

**Positive:**

- Parser is trivially fuzzable. Truncation, bit-flip, and length-overflow
  are all fuzz targets.
- Versioning is unambiguous.
- Timestamp is useful for operator-side audit without being a client
  identifier.
- No JSON, no CBOR, no format library dependency.

**Negative:**

- Clients must not trust the plaintext length before decrypting. The
  backend ignores it; only the CLI uses it as a sanity check post-decrypt.
- Reserved bytes invite scope creep. Hard rule: any use of reserved
  bytes is a v1.1 decision, not a free-for-all.

## Rejected alternatives

- **age format:** excellent but opinionated about recipients; our
  envelope carries a sealed symmetric key, not an age recipient stanza.
- **JWE (RFC 7516):** JSON-based, requires a JOSE library in three
  toolchains, larger wire size, JSON parser surface for fuzzing.
- **Protobuf:** adds toolchain per language, overkill for a fixed header.
