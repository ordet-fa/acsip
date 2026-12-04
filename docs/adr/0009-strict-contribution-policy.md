# ADR-0009: Strict contribution policy

**Status:** Accepted
**Date:** 2026-12-02

## Context

The target threat model includes nation-state adversaries. The
contributor base is public. The artifact is security-critical.

Loose contribution policies (auto-merge, single review, anonymous
maintainers) are common in OSS and are the wrong choice here.

## Decision

Adopt a strict policy, documented in `CONTRIBUTING.md`:

- DCO sign-off on every commit.
- GPG-signed commits on `main`.
- Two approvals on security-sensitive paths, one from a crypto reviewer.
- No auto-merge for crypto-adjacent dependencies.
- Fuzz target required for parser changes.
- Threat-model impact statement in every PR.
- Private issue channel for operational details.
- Verified identity for maintainer roles.
- Fork PRs run with no secrets.
- PGP-only security disclosure.

## Consequences

**Positive:**

- Higher bar than default OSS. Catches low-effort and malicious
  contributions.
- Audit trail for every crypto change.
- No accidental auto-merge of a poisoned dependency.

**Negative:**

- Higher friction for legitimate contributors. Mitigated by clear
  templates and a 5-day review SLA.
- Requires maintainers with GPG + DCO workflow configured.

## Rejected alternatives

- **Default GitHub OSS policy:** too loose for the threat model.
- **No external contributions:** rejected — the open-source commitment
  is part of the project's mission.
