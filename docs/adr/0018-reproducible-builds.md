# ADR-0018: Reproducible builds for CLI

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High

## Context

The air-gapped CLI decrypts submissions and handles plaintext. Operators
must trust the binary they run. A compromised build could exfiltrate
plaintext, silently break redaction, or substitute a malicious
encryption routine.

Without reproducible builds, operators cannot verify that the published
binary corresponds to the published source. With reproducible builds,
any operator can rebuild from source and compare hashes.

Options:

1. **Trust the maintainers' published binary.** Rejected. Single point
   of compromise.
2. **Always build from source on the air-gapped machine.** Slower,
   requires a full Rust toolchain on the air-gap, but eliminates the
   "trust the binary" problem entirely.
3. **Reproducible build + signed release + SBOM + published source +
   published build script, plus an option to build-from-source.**
   Adopted.

## Decision

Adopt option 3.

**Build reproducibility:**

- `cargo build --locked --release` with a pinned toolchain in
  `rust-toolchain.toml`.
- Deterministic output: `RUSTFLAGS="-C debuginfo=0 -C strip=symbols"`.
- Build in a pinned Docker image (`rust:1.83-slim-bookworm`).
- No network access during build (`--offline` with pre-fetched crate
  cache).
- CI verifies reproducibility by building twice from a fresh cache and
  comparing hashes.

**Signing:**

- Every release artifact (binary, source tarball, SBOM) signed with
  `cosign sign-blob` (keyless mode, Sigstore Rekor transparency log).
- Secondary signing with `minisign` using a maintainer-held key,
  for operators offline.
- Signed files committed to the release page: `airgap-cli-linux-x86_64`,
  `.sig`, `SHA256SUMS`, `sbom.cdx.json`.

**SBOM:**

- CycloneDX format, generated via `cargo cyclonedx`.
- Published per release.

**Reproducible-build verification by operators:**

- Runbook `docs/runbooks/airgap-workstation.md` includes a
  "verify the binary you are about to run" section:
  1. Download binary + source tarball + `SHA256SUMS` + signatures.
  2. Verify signatures against published keys.
  3. Build from source in an offline Docker environment.
  4. Compare hashes.

**Build-from-source path:**

- For operators who do not want to trust even a reproduced binary, the
  source builds on the air-gapped machine. Requires a Rust toolchain
  pre-staged on the air-gap (set up at T1.7).

## Consequences

**Positive:**

- Supply-chain tampering is detectable by any operator.
- SBOM makes dependency provenance auditable.
- Sigstore transparency log makes release tampering public.
- The air-gap machine can build from source, eliminating binary trust
  entirely.

**Negative:**

- CI must maintain reproducibility; some dependencies may not be
  reproducible (need to be pin-tested).
- Rust toolchain version must be pinned and updated deliberately.
- Operators are asked to do more (verify builds) — some will not.

**Neutral:**

- The MIT modules do not require reproducible builds to the same
  degree; this ADR is scoped to the CLI.

## Alternatives considered

- **Trust published binary:** rejected.
- **Build-from-source only:** rejected as a barrier; most operators
  want a binary.
- **No SBOM:** rejected — required for audit-prep (ADR-0008).

## Review triggers

- Any change in the Rust toolchain version.
- Any new dependency that breaks reproducibility.
- Any compromise of the release pipeline.
