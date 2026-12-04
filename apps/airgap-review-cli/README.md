# airgap-review-cli

Offline decryption, review, and redaction for ACSIP `.bin` envelopes.

[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

> Part of [NoH ACSIP](../../README.md). **Not audited.** See
> [ADR-0008](../../docs/adr/0008-no-audit-compensating-controls.md).
> GPL-3.0-or-later per [ADR-0007](../../docs/adr/0007-licensing-strategy.md).

## What this is

A CLI and TUI for operators working on an air-gapped machine. Given
`.bin` envelopes from the intake server and the operator's YubiKey,
`airgap` decrypts, presents plaintext for review, exports a sanitized
package, and destroys the raw ciphertext.

## What it does NOT do

- **No network access.** Verified at the crate level — `airgap-core`
  has no `reqwest`, no `hyper`, no `curl` (enforced by CI).
- **No key storage on disk.** The private key lives on the YubiKey.
  Per ADR-0010.
- **No automatic redaction.** The operator reviews and redacts
  manually. The TUI provides heuristic hints, not a redaction engine.
  See T4.4.
- **No recovery of the plaintext after export.** The plaintext is
  zeroized when the session ends.

## Install

### From release (recommended for operators)

Download the binary from the release page and verify:

```bash
airgap --version
```

See [`docs/runbooks/verify-release.md`](../../docs/runbooks/verify-release.md)
for full verification — SHA-256, cosign, minisign, and reproducible
build.

### From source

```bash
cargo build --release --locked -p airgap-cli
```

Requires libsodium (`libsodium-dev` on Debian). Toolchain pinned to
1.83.0 in `rust-toolchain.toml`.

## Subcommands

### `airgap pull`

Pull new envelopes from the intake server's internal endpoint
(WireGuard-only).

```bash
airgap pull --url http://10.66.0.1:8443/internal/pull --out /media/usb-a/raw
```

### `airgap review`

Open the TUI for review and redaction.

```bash
airgap review --batch /mnt/transport/raw --draft /mnt/transport/drafts
```

The TUI opens with two panes: raw plaintext (read-only) and summary
editor. Keys:

| Key       | Action                         |
| --------- | ------------------------------ |
| `Tab`     | Switch panes                   |
| `Enter`   | Open envelope                  |
| `Ctrl+R`  | Mark selection as `[REDACTED]` |
| `Ctrl+S`  | Save draft                     |
| `n` / `p` | Next / previous envelope       |
| `Ctrl+Q`  | Quit (confirmation if unsaved) |

### `airgap export`

Export the reviewed batch as a sanitized package.

```bash
airgap export --draft /mnt/transport/drafts --out /mnt/export
```

Produces `<uuid>.md` + `<uuid>.json` + `<uuid>.sha256`. Only the
operator-approved summary is written; the raw plaintext never
leaves the TUI.

### `airgap export --verify`

Verify the package hashes.

```bash
airgap export --verify /mnt/export
```

### `airgap destroy`

Overwrite and destroy a batch of `.bin` files (with confirmation).

```bash
airgap destroy --batch /media/usb-a/raw --confirm
```

### `airgap ceremony` (operator-only)

Key generation, YubiKey write, rotation, destruction. Only the
person designated as the ceremony operator should run this. See
[`docs/runbooks/key-ceremony.md`](../../docs/runbooks/key-ceremony.md).

### `airgap signer list`

List detected hardware signers. Useful for verifying that the
YubiKey is reachable before starting a batch.

## Hardware

Requires a YubiKey 5 series (or equivalent PKCS#11 hardware) for
production use. A `FileSigner` dev mode exists for tests but refuses
to run without `--dev` and prints a loud warning.

## Architecture

```
crates/
  airgap-core/     parser, decrypt, no UI, no network
  airgap-cli/      clap binary, subcommands
  airgap-tui/      ratatui redaction workspace
```

`airgap-core` is the auditable surface. It has zero UI and zero
network dependencies. CI enforces this via `cargo tree`.

## Fuzzing

The parser is fuzzed nightly (`cargo-fuzz`). Corpus is committed
under `crates/airgap-core/fuzz/corpus/`. A crash found by fuzzing is
a security advisory, not a bug fix.

## Reproducibility

Every release binary is reproducible per
[ADR-0018](../../docs/adr/0018-reproducible-builds-cli.md). The
`Dockerfile` and `rust-toolchain.toml` pin everything. CI verifies
by building twice and diffing.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE). This is a deliberate
choice — any fork of the CLI must remain open, because redaction
logic is where PII leaks live.
