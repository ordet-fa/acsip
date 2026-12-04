# Tickets

| Phase | Scope                   | Hours |
| ----- | ----------------------- | ----- |
| 1     | Foundation              | 48    |
| 2     | Client crypto           | 30    |
| 3     | Backend pipeline        | 32    |
| 4     | Operator CLI            | 40    |
| 5     | Infrastructure          | 28    |
| 6     | Integration + hardening | 26    |
| 7     | 1.0 release             | 20    |

**Total: ~224h.** No compression — full scope per decision on
2026-12-02.

## Phase 1 — Foundation

| ID    | Title                                             | Hours | Depends on |
| ----- | ------------------------------------------------- | ----- | ---------- |
| T1.1  | Scaffold hybrid monorepo                          | 3     | —          |
| T1.2  | `.bin` envelope spec + KATs                       | 4     | —          |
| T1.3  | Threat model v0.1 (Iran + Afghanistan)            | 12    | —          |
| T1.4  | CI skeleton (all three toolchains)                | 4     | T1.1       |
| T1.5  | Community files + PGP key + gitleaks              | 3     | T1.1       |
| T1.6  | MkDocs docs site skeleton                         | 3     | T1.1, T1.2 |
| T1.7  | Air-gapped workstation procurement + setup        | 8     | —          |
| T1.8  | ADR batch 1 (0003–0007, 0010–0012)                | 4     | T1.1       |
| T1.9  | `packages/shared-types` — envelope + crypto types | 3     | T1.2       |
| T1.10 | Consultative workshop with NoH                    | 4     | T1.3       |

## Phase 2 — Client crypto

| ID   | Title                                               | Hours | Depends on |
| ---- | --------------------------------------------------- | ----- | ---------- |
| T2.1 | `react-zero-knowledge-intake` package scaffold      | 3     | T1.1, T1.9 |
| T2.2 | `useZeroKnowledgeUpload()` hook — hybrid encryption | 6     | T2.1       |
| T2.3 | `<MetadataScrubber/>` — Canvas EXIF/GPS strip       | 5     | T2.1       |
| T2.4 | `<PanicButton/>` + `useSessionPurge()`              | 3     | T2.1       |
| T2.5 | KAT tests against spec fixtures                     | 3     | T2.2       |
| T2.6 | Playwright E2E — submit encrypted payload           | 4     | T2.2, T3.3 |
| T2.7 | Accessibility + low-literacy UX review              | 3     | T2.2–T2.4  |
| T2.8 | RTL + Persian/Dari localization baseline            | 3     | T2.1       |

## Phase 3 — Backend pipeline

| ID   | Title                                               | Hours | Depends on |
| ---- | --------------------------------------------------- | ----- | ---------- |
| T3.1 | FastAPI skeleton — config, logging, health          | 3     | T1.1       |
| T3.2 | Header stripping middleware                         | 4     | T3.1       |
| T3.3 | Memory-only upload streaming (no `/tmp`)            | 5     | T3.1       |
| T3.4 | Ciphertext cold-storage write                       | 4     | T3.3       |
| T3.5 | Memory-bound rate limiting                          | 3     | T3.2       |
| T3.6 | Sentry integration (no-op by default, PII-scrubbed) | 3     | T3.1       |
| T3.7 | Security test suite (headers, `/tmp`, logs)         | 5     | T3.2–T3.6  |
| T3.8 | Rootless Docker image, read-only, tmpfs             | 5     | T3.4       |

## Phase 4 — Operator CLI

| ID   | Title                                             | Hours | Depends on |
| ---- | ------------------------------------------------- | ----- | ---------- |
| T4.1 | Cargo workspace — core/cli/tui                    | 3     | T1.1, T1.2 |
| T4.2 | `.bin` parser + `cargo-fuzz` targets              | 8     | T4.1       |
| T4.3 | Decryption with YubiKey PKCS#11                   | 8     | T4.2, T1.7 |
| T4.4 | TUI redaction workspace (ratatui)                 | 8     | T4.2, T4.3 |
| T4.5 | Sanitized package exporter                        | 4     | T4.4       |
| T4.6 | Reproducible build + cosign/minisign signing      | 5     | T4.2       |
| T4.7 | Cross-platform build matrix (Linux/macOS/Windows) | 4     | T4.6       |

## Phase 5 — Infrastructure

| ID   | Title                                 | Hours | Depends on |
| ---- | ------------------------------------- | ----- | ---------- |
| T5.1 | Terraform provider + module skeletons | 4     | T3.8       |
| T5.2 | Ansible — host hardening playbooks    | 5     | T3.8       |
| T5.3 | Compose — rootless, tmpfs, read-only  | 4     | T3.8       |
| T5.4 | WireGuard overlay                     | 3     | T5.3       |
| T5.5 | Caddy + CSP configs                   | 3     | T3.2       |
| T5.6 | Dev + staging example deployments     | 5     | T5.1–T5.5  |
| T5.7 | Policy tests — OPA/Conftest, Trivy    | 4     | T5.1–T5.3  |

## Phase 6 — Integration + hardening

| ID   | Title                                 | Hours | Depends on       |
| ---- | ------------------------------------- | ----- | ---------------- |
| T6.1 | E2E: browser → API → CLI → redact     | 6     | T2.2, T3.3, T4.4 |
| T6.2 | Load test — memory-bound upload       | 3     | T3.5             |
| T6.3 | Fuzz corpus integration + nightly     | 3     | T4.2             |
| T6.4 | Air-gap drill — offline full workflow | 4     | T4.4, T6.1       |
| T6.5 | Operator runbook                      | 4     | T4.4, T4.5       |
| T6.6 | Internal red-team pass                | 6     | All              |

## Phase 7 — 1.0 release

| ID   | Title                             | Hours | Depends on       |
| ---- | --------------------------------- | ----- | ---------------- |
| T7.1 | SBOM + signed release             | 3     | T6.6             |
| T7.2 | Public spec + audit-prep          | 3     | T1.2, T1.3, T6.6 |
| T7.3 | Community review period (2 weeks) | 4     | T7.1, T7.2       |
| T7.4 | Migration to NoH org              | 3     | T7.3             |
| T7.5 | Bug bounty plan + disclosure      | 3     | T7.4             |
| T7.6 | NoH training material + delivery  | 4     | T7.4             |
