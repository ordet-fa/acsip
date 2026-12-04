# NOTICE

NoH ACSIP includes the following third-party software and assets.
This file is updated on any dependency change; a CI check enforces
that it stays in sync with the SBOM (see T7.1).

## Cryptographic primitives

The protocol and all three implementations rely exclusively on
[libsodium](https://libsodium.org/) and its language bindings. Per
ADR-0008, no cryptographic primitive is implemented in this project.

| Component            | License    | Used by                       | Homepage                                 |
| -------------------- | ---------- | ----------------------------- | ---------------------------------------- |
| libsodium            | ISC        | all                           | https://libsodium.org                    |
| libsodium-wrappers   | ISC        | `react-zero-knowledge-intake` | https://github.com/jedisct1/libsodium.js |
| PyNaCl               | Apache-2.0 | `stateless-intake-fastapi`    | https://github.com/pyca/pynacl           |
| libsodium-sys-stable | ISC        | `airgap-review-cli`           | https://github.com/jedisct1/libsodium    |

## Runtime dependencies

### `react-zero-knowledge-intake` (MIT)

| Package                 | License |
| ----------------------- | ------- |
| react                   | MIT     |
| libsodium-wrappers      | ISC     |
| @noh/acsip-shared-types | MIT     |

### `stateless-intake-fastapi` (MIT)

| Package           | License           |
| ----------------- | ----------------- |
| fastapi           | MIT               |
| uvicorn           | BSD-3-Clause      |
| pydantic          | MIT               |
| pydantic-settings | MIT               |
| structlog         | Apache-2.0 OR MIT |
| sentry-sdk        | MIT               |
| PyNaCl            | Apache-2.0        |

### `airgap-review-cli` (GPL-3.0-or-later)

| Crate                | License           |
| -------------------- | ----------------- |
| libsodium-sys-stable | ISC               |
| zeroize              | Apache-2.0 OR MIT |
| thiserror            | Apache-2.0 OR MIT |
| serde                | Apache-2.0 OR MIT |
| serde_json           | Apache-2.0 OR MIT |
| clap                 | Apache-2.0 OR MIT |
| ratatui              | MIT               |
| crossterm            | MIT               |
| cryptoki             | Apache-2.0 OR MIT |
| sha2                 | Apache-2.0 OR MIT |

### `hardened-intake-infra` (MIT)

| Component | License             |
| --------- | ------------------- |
| Caddy     | Apache-2.0          |
| WireGuard | GPL-2.0             |
| Docker    | Apache-2.0          |
| Terraform | BSL-1.1 (HashiCorp) |
| Ansible   | GPL-3.0             |
| Conftest  | Apache-2.0          |
| Trivy     | Apache-2.0          |

## Assets

| Asset          | License | Used in                                                |
| -------------- | ------- | ------------------------------------------------------ |
| Vazirmatn font | OFL-1.1 | `react-zero-knowledge-intake` (self-hosted, not CDN)   |
| Libsodium WASM | ISC     | `react-zero-knowledge-intake` (via libsodium-wrappers) |

## Full text

The full text of each license is available at the listed homepage.
The `LICENSE` file in each module directory contains the license for
that module's own code.

`LICENSE-NOTICE.md` explains the mixed-licensing structure of this
repository.

## SBOM

Every release includes a CycloneDX SBOM (`sbom.cdx.json`) in the
release artifacts. The SBOM is the authoritative dependency list;
this NOTICE.md is a human-readable summary.

## Reporting a missing attribution

If you believe a third-party component is used without attribution,
email `security@noh` (PGP key in `SECURITY.md`) and it will be
corrected in the next release.
