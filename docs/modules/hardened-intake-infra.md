# Module: hardened-intake-infra

> Infrastructure-as-code for a hardened ACSIP deployment. MIT licensed.

## At a glance

|                       |                                                                                                    |
| --------------------- | -------------------------------------------------------------------------------------------------- |
| **Language**          | Terraform, Ansible, Docker Compose                                                                 |
| **License**           | MIT                                                                                                |
| **Distribution**      | GitHub repository (template)                                                                       |
| **Primary consumers** | Sysadmins, DevOps teams in civil society                                                           |
| **Ticket**            | [T5.1](../tickets/phase-5/T5.1-terraform.md)–[T5.7](../tickets/phase-5/T5.7-policy-tests.md) |

## What it provides

1. **Terraform modules** — host provisioning, DNS, LUKS volume
   attachment. Generic VPS, no cloud-provider lock-in.
2. **Ansible hardening** — UFW, sysctl, auditd, rootless Docker,
   LUKS mount, unattended upgrades. Idempotent.
3. **Docker Compose stack** — backend + Caddy + WireGuard, rootless,
   read-only root filesystem, tmpfs writable paths.
4. **Caddy config** — TLS 1.3 only, HSTS preload, CSP per
   [ADR-0017](../adr/0017-csp-sri.md).
5. **WireGuard overlay** — operator access only. Admin endpoints
   bind to the overlay, never to the public interface.
6. **Policy tests** — OPA/Conftest and Trivy in CI.

## What it deliberately omits

- **No managed cloud services.** No RDS, no managed S3, no
  hosted KMS. The point is a self-contained host the operator
  controls physically.
- **No cloud-provider-specific features.** A generic VPS is the
  target.
- **No bundled certification.** The Ansible role follows CIS
  benchmarks but is not itself CIS-certified.

## Security properties (enforced by policy tests)

- No container runs as root.
- No `privileged: true` anywhere.
- Exposed ports: 80, 443, WireGuard UDP. Nothing else.
- Every volume is read-only except the ingest volume.
- `ptrace_scope=3`, `dmesg_restrict=1`, `kptr_restrict=2` on hosts.

## Constraints

- **Not audited.**
- **Example configs, not a service.** An operator deploys, verifies,
  and monitors. No pager duty.
- **Operator security is out of scope.** Coercion, physical access,
  and social engineering are addressed by
  `docs/runbooks/incident-response.md`, not by config.

## Getting started

See the [module README](https://github.com/ordet-fa/acsip/blob/main/infra/hardened-intake-infra/README.md)
and [`docs/runbooks/airgap-workstation.md`](../runbooks/airgap-workstation.md).

## Related

- [Spec: ACSIP v1](../spec/acsip-v1.md)
- [ADR-0004: stateless backend](../adr/0004-stateless-backend.md)
- [ADR-0005: header stripping](../adr/0005-header-stripping.md)
- [ADR-0006: air-gap workflow](../adr/0006-airgap-workflow.md)
- [ADR-0017: CSP and SRI](../adr/0017-csp-sri.md)
