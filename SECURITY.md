# Security Policy

## Supported versions

Only the latest 1.x release is supported. Pre-1.0 releases are not
supported once superseded.

## Reporting a vulnerability

**Do not open a public issue.**

Email: `security@noh.example` (PGP key below).
If unavailable, use the private GitHub Security Advisory.

Encrypt all reports to:

```
-----BEGIN PGP PUBLIC KEY BLOCK-----
[placeholder — real key to be generated at T1.5]
-----END PGP PUBLIC KEY BLOCK-----
```

Include:

- Affected module(s) and version(s).
- Reproduction steps or proof-of-concept.
- Threat-model impact assessment if possible.

## Response timeline

| Severity | Acknowledgment | Triage  | Fix target   |
| -------- | -------------- | ------- | ------------ |
| Critical | 24h            | 72h     | 14 days      |
| High     | 48h            | 5 days  | 30 days      |
| Medium   | 5 days         | 10 days | 90 days      |
| Low      | 10 days        | 30 days | next release |

## Scope

**In scope:**

- Cryptographic correctness in `react-zero-knowledge-intake`, `airgap-review-cli`.
- Metadata leakage in client or backend.
- Header stripping bypass in `stateless-intake-fastapi`.
- CSP bypass, XSS, or key exfiltration in client packages.
- Privilege escalation in `hardened-intake-infra` default configs.

**Out of scope:**

- Physical device seizure (mitigated by protocol design, not code).
- Traffic analysis by global passive adversaries.
- Compromise of the operator's air-gapped workstation.
- Attacks requiring the operator's private key.

## Bug bounty

Not yet live. Planned for 1.0. See ADR-0008.

## Audit status

**Not externally audited.** See `docs/spec/audit-prep.md` for the
documented scope that would be handed to an auditor. Compensating
controls in ADR-0008.
