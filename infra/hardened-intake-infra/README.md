# hardened-intake-infra

Infrastructure-as-code for a hardened ACSIP deployment.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> Part of [NoH ACSIP](../../README.md). This repo contains
> **example configurations**, not a managed service.

## What this is

Terraform modules, Ansible playbooks, Docker Compose stacks, and
policy tests for deploying `stateless-intake-fastapi` on a VPS with:

- **Rootless Docker** — containers run as unprivileged users.
- **Read-only root filesystem** on the backend container; tmpfs for
  writable paths; the only persistent mount is the LUKS volume.
- **WireGuard overlay** for operator access. Admin endpoints bind to
  the overlay only; nothing admin is exposed publicly.
- **Caddy reverse proxy** with strict TLS (1.3 only, HSTS preload)
  and a CSP per [ADR-0017](../../docs/adr/0017-csp-sri.md).
- **Host hardening** per CIS benchmark (Ansible roles: `ufw`,
  `sysctl`, `auditd`, `luks-mount`, `docker-rootless`).
- **Policy tests** — OPA/Conftest and Trivy in CI, so a
  misconfigured PR fails before deploy.

## What this is NOT

- **Not a managed service.** No SaaS. No cloud-provider lock-in beyond
  a generic VPS (Hetzner, DigitalOcean).
- **Not a replacement for operational security.** The threat model
  includes operator coercion; no amount of IaC fixes that (see
  `docs/runbooks/incident-response.md` §7).
- **Not audited.** The configs are tested by policy tests but not by
  an external auditor.

## Layout

```
terraform/
  modules/
    host/       VPS provisioning, firewall, SSH
    dns/        A-record management
    luks/       Encrypted volume attachment
  examples/
    single-host/
ansible/
  hardening.yml
  roles/
    ufw/  sysctl/  auditd/  disable-services/  luks-mount/  docker-rootless/
compose/
  docker-compose.yml     production stack
  Caddyfile              reverse proxy + CSP
  wg0.conf.example       WireGuard server
policy/
  docker.rego            no root, no privileged, port allowlist
  terraform.rego
  ansible.rego
  test/                  positive + negative fixtures
```

## Deploying

See [`examples/staging/README.md`](examples/staging/) for a
step-by-step deploy. Two scenarios are supported:

1. **Local** — single developer machine. `docker compose up`.
2. **Staging** — real VPS, real domain, real TLS, real WireGuard.
   Used by NoH for onboarding drills.

A production deploy is a staging deploy plus:

- A production domain with HSTS preload.
- A real LUKS key (not a placeholder).
- Real YubiKey keypair (from `docs/runbooks/key-ceremony.md`).
- A WireGuard peer per operator (not one shared).

## Policy tests

```bash
conftest test compose/ terraform/ ansible/
trivy config .
```

Both run in CI. The negative fixtures in `policy/test/` are
intentional — they prove the policies work. Do not delete them to
"make CI green."

## Host hardening

The Ansible playbook is designed to be idempotent — running it twice
produces no changes. It disables core dumps, restricts `dmesg` and
`kptr`, sets `ptrace_scope=3`, and removes unused services.

`ptrace_scope=3` breaks some debugging workflows. The override for
break-glass debugging is documented in the role's README.

## Security

This module is not a security boundary in itself — it deploys the
other modules. Its job is to make the deployment match the threat
model.

Guarantees enforced by policy tests:

- No container runs as root.
- No `privileged: true` anywhere.
- Exposed ports: 80, 443, WireGuard UDP. Nothing else.
- Every volume is read-only except the ingest volume.

These are verified on every PR. See
[T5.7](../../docs/tickets/phase-5/T5.7-policy-tests.md).

## Reporting a vulnerability

See [SECURITY.md](../../SECURITY.md). **Do not open a public issue.**

## License

MIT. See [LICENSE](LICENSE).
