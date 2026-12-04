# Module: airgap-review-cli

> Offline decryption, review, and redaction for `.bin` envelopes.
> GPL-3.0-or-later licensed.

## At a glance

|                       |                                                                                                                   |
| --------------------- | ----------------------------------------------------------------------------------------------------------------- |
| **Language**          | Rust (1.83 MSRV)                                                                                                  |
| **License**           | GPL-3.0-or-later ([ADR-0007](../adr/0007-licensing.md))                                                  |
| **Distribution**      | Signed standalone binary (Linux, macOS); GitHub releases                                                          |
| **Primary consumers** | NGO operators, human-rights investigators                                                                         |
| **Ticket**            | [T4.1](../tickets/phase-4/T4.1-cargo-workspace.md)–[T4.7](../tickets/phase-4/T4.7-cross-platform-matrix.md) |

## What it provides

The operator half of the ACSIP pipeline:

1. **`airgap pull`** — retrieve new envelopes via the WireGuard-only
   internal endpoint.
2. **`airgap review`** — TUI for decrypting and redacting, per
   [ADR-0006](../adr/0006-airgap-workflow.md).
3. **`airgap export`** — write a sanitized package (`.md` + `.json`
   - `.sha256`) that never contains raw plaintext.
4. **`airgap destroy`** — overwrite and destroy processed ciphertext
   with confirmation.
5. **`airgap ceremony`** — key generation, YubiKey write, rotation,
   destruction. Per [ADR-0016](../adr/0016-key-rotation.md).

## Architecture

Three crates:

- **`airgap-core`** — parser, decryption, no UI, no network
  dependencies. This is the auditable surface. CI checks
  `cargo tree` to prevent UI or network crates from creeping in.
- **`airgap-cli`** — `clap`-based binary, subcommands.
- **`airgap-tui`** — `ratatui` redaction workspace.

## What it deliberately omits

- **No network access.** Verified by `cargo tree` in CI.
- **No key storage on disk.** The private key lives on the YubiKey.
- **No automatic redaction.** Heuristic hints only. The operator
  makes every redaction decision.
- **No plaintext retention.** Session state is encrypted on disk and
  deleted on clean exit.

## Security properties (verified by test)

- `K_sym` is zeroized after every decrypt, including on error
  (via `Zeroizing<Vec<u8>>`).
- Parser rejects every malformed envelope with the typed error from
  `bin-format.md` §6 (verified by fuzz).
- `FileSigner` dev mode refuses to run without `--dev` and warns.
- Export refuses targets outside removable media.
- Every release binary is reproducible (ADR-0018) and signed with
  cosign + minisign.

## Constraints

- **Not audited.**
- **Operator trust.** A malicious operator has full plaintext access.
  Mitigated by air-gap and chain-of-custody (ADR-0006), not
  cryptographically.
- **Linux-first.** macOS is supported for dev builds; Windows is
  documented but not part of the air-gap runbook.
- **Requires libsodium** on the air-gap (pre-staged at T1.7).

## Getting started

See the [module README](https://github.com/ordet-fa/acsip/blob/main/apps/airgap-review-cli/README.md) and
[`docs/runbooks/operator-workflow.md`](../runbooks/operator-workflow.md).

## Related

- [Spec: ACSIP v1](../spec/acsip-v1.md)
- [Spec: `.bin` format](../spec/bin-format.md)
- [Spec: crypto construction](../spec/crypto.md)
- [ADR-0006: air-gap workflow](../adr/0006-airgap-workflow.md)
- [ADR-0016: key rotation](../adr/0016-key-rotation.md)
- [ADR-0018: reproducible builds](../adr/0018-reproducible-builds.md)
