# ADR-0019: Rust toolchain — track latest stable

**Status:** Proposed
**Date:** 2026-12-05
**Impact:** Medium

## Context

`rust-toolchain.toml` pins Rust 1.83.0 (stable at project bootstrap).
The crate ecosystem has since moved past it:

- **Edition 2024 was stabilised in Rust 1.85.0** (2025-02-20). Cargo 1.83
  cannot parse manifests declaring `edition2024`.
- During T1.1 (`cargo generate-lockfile`), the resolver selected
  `windows-link 0.101.0`, `darling 0.24.1`, `instability 0.3.14`, and
  `clap 4.6.10` — all requiring Rust ≥ 1.85. `cargo fetch --locked`
  then failed with `feature edition2024 is required`.

The project is pre-code. No Rust source exists beyond empty stubs; no
downstream consumers depend on the MSRV. The cost of migration is zero.

Options:

1. **Stay on 1.83.0 with exact version pins.** Pin every offending
   crate (`clap=4.5.61`, `windows-link=0.2.1`, `ratatui` and its
   `darling`/`instability` transitives, etc.). Downside: whack-a-mole,
   contradicts the "latest stable" dependency policy, and will break
   again on the next dependency resolution.
2. **Bump to latest stable (1.100.0) and enable MSRV-aware resolution.**
   Downside: some new-transitive crates will still be incompatible
   with anything below their MSRV — but the resolver stops picking
   them once `rust-version` is declared.
3. **Bump to Rust 1.85.0 (the minimum that understands edition 2024).**
   Downside: still hits the same wall the moment `darling 0.24.x`
   (requires 1.88) is pulled in, which it already is via `ratatui`.

## Decision

Adopt **option 2**.

- `rust-toolchain.toml` channel → `"1.100.0"`.
- Root `Cargo.toml` `rust-version` → `"1.100"`.
- Root `Cargo.toml` `resolver` → `"3"` (MSRV-aware; stable since
  Cargo 1.84).
- CI Rust job pins `toolchain: "1.100.0"` explicitly (already how the
  workflow is written; only the version string changes).
- Project constant in HANDOFF §7 updates to "Rust 1.100.0" and the
  policy becomes: **track latest stable; bump at phase boundaries via
  a superseding ADR if MSRV drift requires it.**

## Consequences

**Positive:**

- `cargo generate-lockfile` / `cargo fetch --locked` resolve cleanly
  against the current crates.io index.
- `cargo clippy` sees the same code newer ecosystem crates expect.
- Resolver v3 stops future manifests from silently pulling
  edition-2024-only crates into a project that cannot build them.
- No migration cost — zero Rust code exists.

**Negative:**

- MSRV jumps from 1.83 to 1.100. Contributors need a recent rustup.
  Mitigated: `rust-toolchain.toml` auto-installs the pinned channel.
- `cargo` may now *refuse* some newer crates that require Rust > 1.100
  once 1.101+ crates land; this is the intended trade (fail loudly in
  resolution, not at parse time in a random transitive manifest).
- `airgap-review-cli` is still GPL-3.0; nothing changes licensing-wise.

**Neutral:**

- CI Rust job already pins an explicit toolchain string; only the
  version literal changes.
- `Cargo.lock` is regenerated; nothing depends on the old one.

## Alternatives considered

- **Stay on 1.83 with exact pins:** rejected — maintenance debt and
  re-breaks on the next resolution.
- **Bump to 1.85 only:** rejected — already blocked by `darling 0.24.x`
  (requires 1.88) pulled in via `ratatui`.
- **Track nightly:** rejected — ADR-0001 and ADR-0008 assume stable
  toolchains for reproducibility (ADR-0018); nightly defeats that.

## Review trigger

- On each Rust release-train tick (6-weekly), if the current stable is
  ≥ 2 minors ahead of our pin.
- If any crate in `Cargo.lock` requires a Rust version above our MSRV,
  re-evaluate at that point (the resolver should prevent this, but
  pre-1.84 crates may still declare an MSRV they don't enforce).
- At every phase boundary (T1→T2, T4→T5, T7) as a routine check.

## References

- [Rust 1.100.0 announcement](https://blog.rust-lang.org/2026/11/12/Rust-1.100.0/)
- [Rust 1.85.0 / Rust 2024 announcement](https://blog.rust-lang.org/2025/02/20/Rust-1.85.0/)
- [Cargo resolver v3 (MSRV-aware)](https://doc.rust-lang.org/nightly/cargo/reference/resolver.html#resolver-versions)
- [HANDOFF §7 — project constants](https://github.com/ordet-fa/acsip/blob/main/HANDOFF.md)
- Ticket T1.1 — `docs/tickets/phase-1/T1.1-scaffold-monorepo.md`
