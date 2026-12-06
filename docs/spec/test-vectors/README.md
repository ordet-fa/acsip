# `.bin` envelope KATs

Each `kat-*.json` pins every input that affects the envelope bytes,
so the expected output is fully deterministic:

| Field | Length | Notes |
|---|---|---|
| `ephemeral_sk_hex` | 32 bytes | X25519 scalar; drives `ephemeral_pk` and `C_key`. |
| `recipient_sk_hex` | 32 bytes | Corresponding private key; lets the verifier exercise `open`. |
| `recipient_pk_hex` | 32 bytes | Derived from `recipient_sk_hex`; pinned to catch base-mult drift. |
| `ephemeral_pk_hex` | 32 bytes | Present in `kat-empty` only (`_derived_informational: true`). |
| `plaintext_hex` | 0, 1, 64 bytes | Input to the payload AEAD. |
| `ksym_hex` | 32 bytes | Payload symmetric key; pinned so `C_payload` is reproducible. |
| `payload_nonce_hex` | 24 bytes | Nonce for the payload AEAD. |
| `timestamp_unix` | integer | Pinned so the header bytes are reproducible. |
| `version` | integer, must be `1` | |
| `flags` | integer, must be `0` | |
| `reserved_hex` | 26 bytes (52 hex chars) | Concatenation of offsets 6..8 and 40..64. All zero. |
| `envelope_hex` | variable | Exact bytes a conformant client MUST emit. |
| `expected_parse` | object | Fields a conformant parser MUST extract. |

`expected_parse` includes `version`, `flags`, and `reserved_must_be_zero: true`
so a parser regression that starts honouring reserved bytes fails at
parse time, not just at `envelope_hex` comparison.

## Seeding

The derived fields (`recipient_pk_hex`, `ephemeral_pk_hex` where present,
`envelope_hex`, `expected_parse`) start as `null`. Fill them once with:

```bash
cargo generate-lockfile --manifest-path scripts/verify-kats/Cargo.toml
cargo run --manifest-path scripts/verify-kats/Cargo.toml -- --seed
```

`--seed` refuses to overwrite any non-null field and refuses to run when
`CI` is set. Review the diff, then commit the populated KATs together with
`scripts/verify-kats/Cargo.lock`.

## Verification

CI runs the verifier in verify mode (no `--seed`). Any mismatch is a
spec drift, not a bug fix — coordinate with the crypto reviewer.
