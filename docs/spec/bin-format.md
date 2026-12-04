# `.bin` Envelope Format — Normative Specification

**Status:** Normative, v1.0
**Implements:** ADR-0002
**Consumed by:** Client, backend, CLI

## 1. Overview

The `.bin` envelope is the wire and storage format produced by the
client, validated by the backend, and consumed by the CLI. It is a
fixed 64-byte header followed by two length-prefixed ciphertext
segments.

## 2. Byte layout

All multi-byte integers are big-endian. Offsets are from the start of
the file.

```
Offset  Length  Field                       Constraint
------  ------  --------------------------  --------------------------
0       4       Magic                       0x41 0x43 0x53 0x49 ("ACSI")
4       1       Format version              0x01
5       1       Flags                       0x00
6       2       Reserved                    0x0000
8       8       C_key length (u64)          48 ≤ N ≤ 128
16      8       C_payload length (u64)      0 ≤ N ≤ MAX_PAYLOAD
24      8       Plaintext length (u64)      0 ≤ N ≤ MAX_PAYLOAD
32      8       Timestamp (u64, Unix sec)   any u64
40      24      Reserved                    0x00 × 24
64      N_key   C_key                       bytes (length at offset 8)
64+N_key  N_payload  C_payload              bytes (length at offset 16)
```

**Total file size** MUST equal `64 + N_key + N_payload`.

## 3. Field semantics

### Magic (offset 0, 4 bytes)

Fixed ASCII `ACSI` (0x41 0x43 0x53 0x49). Distinguishes a `.bin`
envelope from any other file.

### Format version (offset 4, 1 byte)

`0x01` for v1.0. Any other value is rejected with `UnsupportedVersion`.

### Flags (offset 5, 1 byte)

`0x00` in v1.0. Reserved for future signaling. Nonzero is rejected
with `UnsupportedFlags`.

### Reserved (offset 6, 2 bytes + offset 40, 24 bytes)

Must be zero. Nonzero is rejected with `ReservedNonZero`. Future
versions MAY use these; v1.0 readers MUST reject any nonzero value.

### C_key length (offset 8, u64)

Length of the sealed symmetric key. In v1.0 (X25519 sealed box), this
is exactly 80 bytes: 32-byte ephemeral X25519 public key + 48-byte
AEAD output of a 32-byte plaintext.

Range is bounded to `[48, 128]` to allow future schemes with different
key sizes without a format version bump, at the cost of a wider
parser range. Actual v1.0 readers MUST accept exactly 80 and MAY
accept other values if a v1.x extension is specified.

### C_payload length (offset 16, u64)

Length of the encrypted payload segment. Bounded by `MAX_PAYLOAD`,
default 50 MiB (52,428,800 bytes). The limit is configurable on the
intake server (env `MAX_PAYLOAD`); clients MUST respect the limit the
server advertises (or the default if unadvertised).

### Plaintext length (offset 24, u64)

Length of the plaintext payload before encryption. Used by the CLI as
a sanity check after decryption: the decrypted output MUST be exactly
this many bytes.

The intake server MUST NOT trust this field and MUST NOT use it for
any decision. It is present for the CLI, not the backend.

**Rationale:** AEAD output includes a 16-byte authentication tag, and
`C_payload` in v1.0 also includes a 24-byte nonce prefix. So
`N_payload = 24 + plaintext_length + 16`. The CLI verifies this
identity after decryption and rejects a mismatch with
`PlaintextLengthMismatch`.

### Timestamp (offset 32, u64)

Unix seconds at the time the client assembled the envelope. The CLI
uses this to record submission date in the exported sanitized package
(T4.5). It is NOT a submitter identifier: it is client-set, coarse to
one second, and truncated in the exported summary to the calendar day.

The intake server MUST NOT validate or trust this field.

**Privacy note:** The timestamp is not used for correlation by design.
An observer who watches the network sees the submission time anyway
(timing attacks are out of scope per ADR-0012). The timestamp exists
so that the operator's exported summary has a submission date even if
the ciphertext is pulled days later.

## 4. Assembly (client, normative)

A conformant client MUST produce a byte string that satisfies §2 and §3.
The construction (per ADR-0003):

1. Compute `plaintext` bytes (already scrubbed per `acsip-v1.md` §6.2).
2. Generate random `K_sym` (32 bytes) via `crypto.getRandomValues`.
3. Generate random 24-byte nonce via `crypto.getRandomValues`.
4. `aead_out = XChaCha20-Poly1305(K_sym, nonce, plaintext)`
5. `C_payload = nonce || aead_out` (length = `24 + len(plaintext) + 16`)
6. `C_key = crypto_box_seal(K_sym, K_pub)` (length = `80`)
7. Emit:
   - bytes 0..4: `ACSI`
   - bytes 4..5: `0x01`
   - bytes 5..6: `0x00`
   - bytes 6..8: `0x00 0x00`
   - bytes 8..16: `u64be(80)` (`N_key`)
   - bytes 16..24: `u64be(len(C_payload))` (`N_payload`)
   - bytes 24..32: `u64be(len(plaintext))` (`Plaintext length`)
   - bytes 32..40: `u64be(unix_seconds_now)`
   - bytes 40..64: `0x00 × 24`
   - bytes 64..64+80: `C_key`
   - bytes 64+80..64+80+N_payload: `C_payload`

## 5. Validation (parser, normative)

The following pseudocode is normative for the parser. Any deviation
risks a parser differential between the three implementations.

```
function parse(bytes: &[u8]) -> Result<Envelope, ParseError>:
    if len(bytes) < 64:
        return Err(Truncated { need: 64, got: len(bytes) })

    if bytes[0..4] != [0x41, 0x43, 0x53, 0x49]:
        return Err(BadMagic)

    version = bytes[4]
    if version != 0x01:
        return Err(UnsupportedVersion { got: version })

    flags = bytes[5]
    if flags != 0x00:
        return Err(UnsupportedFlags { got: flags })

    if bytes[6..8] != [0x00, 0x00]:
        return Err(ReservedNonZero { range: "6..8" })

    n_key = u64_be(bytes[8..16])
    if n_key < 48 or n_key > 128:
        return Err(LengthOverflow { field: "n_key", got: n_key })

    n_payload = u64_be(bytes[16..24])
    if n_payload > MAX_PAYLOAD:
        return Err(LengthOverflow { field: "n_payload", got: n_payload })

    plaintext_len = u64_be(bytes[24..32])
    if plaintext_len > MAX_PAYLOAD:
        return Err(LengthOverflow { field: "plaintext_len", got: plaintext_len })

    timestamp = u64_be(bytes[32..40])

    if bytes[40..64] != [0x00; 24]:
        return Err(ReservedNonZero { range: "40..64" })

    expected_total = 64 + n_key + n_payload
    if len(bytes) != expected_total:
        return Err(Truncated {
            need: expected_total,
            got: len(bytes)
        })

    c_key = bytes[64 .. 64+n_key]
    c_payload = bytes[64+n_key .. 64+n_key+n_payload]

    return Envelope {
        version, flags, timestamp,
        plaintext_len, c_key, c_payload
    }
```

All length arithmetic MUST be performed in `u64`; conversion to a
platform `usize` MUST be checked for overflow before use.

## 6. Error taxonomy

All parsers MUST return exactly these error types, named consistently:

| Error                     | Trigger                         | Intake server HTTP                      |
| ------------------------- | ------------------------------- | --------------------------------------- |
| `BadMagic`                | bytes 0..4 != "ACSI"            | 400                                     |
| `UnsupportedVersion`      | byte 4 != 0x01                  | 400                                     |
| `UnsupportedFlags`        | byte 5 != 0x00                  | 400                                     |
| `ReservedNonZero`         | reserved bytes nonzero          | 400                                     |
| `Truncated`               | len < needed or len != expected | 400                                     |
| `LengthOverflow`          | any length out of range         | 400 (413 for `n_payload > MAX_PAYLOAD`) |
| `PlaintextLengthMismatch` | CLI-only, after decrypt         | n/a                                     |

The intake server MUST NOT reveal which specific check failed to the
client beyond the HTTP status code. Logs MAY include the error type
for operators, but per ADR-0005 the error type alone is not a
deanonymizing signal.

## 7. Trust anchor format (client configuration)

The client package is configured at build time with the operator's
`K_pub` and a signature over it. A conformant client MUST verify:

- `K_pub` is exactly 32 bytes.
- `sig(K_pub)` verifies against the embedded operator signing key.

If verification fails, the client MUST NOT submit; it SHOULD show a
clear error to the user ("this site's key is not valid — do not
submit") and it MUST NOT fall back to an unverified key.

The trust anchor (signing public key) is embedded in the client
bundle at build time. Rotation of the signing key requires a client
release (ADR-0016).

## 8. KATs (test vectors)

Three KATs live in `test-vectors/`:

- `kat-empty.json` — zero-byte payload
- `kat-1byte.json` — 1-byte payload
- `kat-64byte.json` — 64-byte payload

Each KAT includes:

- `ephemeral_sk_hex` — fixed ephemeral scalar for determinism
- `recipient_pk_hex` — fixed recipient X25519 public key
- `plaintext_hex`
- `envelope_hex` — the exact byte sequence a conformant client MUST
  produce
- `expected_parse` — the fields a conformant parser MUST extract

A KAT mismatch indicates either a client bug, a libsodium version
drift, or a spec drift. All three are blockers.
