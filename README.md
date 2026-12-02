# NoH ACSIP

**Anonymous Citizen & Stateless Ingestion Protocol — v1.0**

A high-usability, zero-knowledge digital submission pipeline for
vulnerable, stateless, and low-literacy populations facing nation-state
surveillance.

> **Status:** Pre-MVP. Private repository during development.
> Migration to the NoH organization at 1.0.

## What this is

Four independent, open-source modules:

| Module                        | Language          | License | Purpose                            |
| ----------------------------- | ----------------- | ------- | ---------------------------------- |
| `react-zero-knowledge-intake` | TypeScript        | MIT     | Client crypto + metadata scrubber  |
| `stateless-intake-fastapi`    | Python            | MIT     | Stateless ciphertext ingestion API |
| `airgap-review-cli`           | Rust              | GPL-3.0 | Offline decrypt + redaction CLI    |
| `hardened-intake-infra`       | Terraform/Ansible | MIT     | Turnkey hardened deployment        |

Plus the normative spec: [`docs/spec/acsip-v1.md`](docs/spec/acsip-v1.md).

## Threat model

See [`docs/spec/threat-model.md`](docs/spec/threat-model.md).
Target: nation-state threat actors (global network surveillance, ISP
interception, infrastructure seizure, legal coercion).

## Not audited

The protocol has **not** undergone external cryptographic audit.
Compensating controls are documented in [ADR-0008](docs/adr/0008-no-audit-compensating-controls.md).
Use at your own risk until 1.0.

## Development

```bash
make install   # pnpm install + uv sync + cargo fetch
make test      # all toolchains
make build
```

Requires Node 22+, Python 3.12+, Rust stable.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Strict contribution policy.

## Security

See [SECURITY.md](SECURITY.md). PGP-only disclosure.

## License

Mixed. See [LICENSE-NOTICE.md](LICENSE-NOTICE.md).
