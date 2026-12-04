# Changelog

All notable changes to NoH ACSIP are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Pre-1.0, breaking changes may land in minor versions. From 1.0 onward,
standard SemVer applies.

## [Unreleased]

### Added

- (in progress)

### Changed

- (in progress)

### Fixed

- (in progress)

### Security

- (in progress)

## [0.0.0] — 2026-12-02

Initial scaffold. No functional code. Contains the project's
non-code artifacts that define the plan and the contract.

### Added

- **Protocol spec:** `docs/spec/acsip-v1.md`,
  `docs/spec/bin-format.md`, `docs/spec/crypto.md`
- **Threat model:** `docs/spec/threat-model.md` with country-specific
  sections for Iran and Afghanistan
- **Architecture Decision Records:** 18 ADRs covering the monorepo
  shape, `.bin` envelope format, crypto construction, stateless
  backend, header stripping, air-gap workflow, licensing,
  no-audit compensating controls, strict contribution policy,
  client key handling, documentation model, threat model baseline,
  two-way deferral, storage backend, RTL/low-literacy UX, key
  rotation, CSP/SRI, and reproducible builds
- **Tickets:** 52 tickets across 7 phases (Foundation, Client crypto,
  Backend pipeline, Operator CLI, Infrastructure, Integration +
  hardening, 1.0 release)
- **Runbooks:** 11 operator and incident-response runbooks
- **Docs site scaffold:** MkDocs Material config (build runs at T1.6)
- **Root config:** `Makefile`, `turbo.json`, `package.json`,
  `pnpm-workspace.yaml`, `Cargo.toml`, `rust-toolchain.toml`,
  `.editorconfig`, `.gitignore`, `.dockerignore`, `.gitleaks.toml`,
  `tsconfig.base.json`
- **Community files:** `README.md`, `CONTRIBUTING.md`,
  `SECURITY.md`, `GOVERNANCE.md`, `CODE_OF_CONDUCT.md`,
  `MAINTAINERS.md`, `SUPPORT.md`, `LICENSE-NOTICE.md`, `NOTICE.md`
- **Git hooks:** DCO sign-off via `prepare-commit-msg`
- **CI skeleton:** GitHub Actions workflows for CI, security scans,
  fuzzing, and docs

### Security

- **Not audited.** See ADR-0008 and `docs/spec/audit-prep.md`. The
  compensating controls in ADR-0008 are the project's security posture
  until 1.0.

[Unreleased]: https://github.com/NoH/acsip/compare/v0.0.0...HEAD
[0.0.0]: https://github.com/NoH/acsip/releases/tag/v0.0.0
