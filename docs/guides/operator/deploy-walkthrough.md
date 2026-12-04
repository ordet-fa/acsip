# Deployment walkthrough

**Audience:** A sysadmin deploying ACSIP for the first time
**Time estimate:** Half a day for staging; 1–2 days for production
**Prerequisites:** A VPS, a domain, a YubiKey, and the ability to
follow a runbook precisely

## What you will end up with

A staging or production ACSIP deployment:

- `stateless-intake-fastapi` running behind Caddy on a public HTTPS
  domain.
- Ciphertext written to a LUKS-encrypted volume on the host.
- WireGuard-only admin access for the operator.
- An air-gapped review machine that can pull, decrypt, redact, and
  export.
- A chain-of-custody log at the air-gap.

This walkthrough is the short version. Every step links to the
detailed runbook. **Read the linked runbook before executing the
step.** The runbook is the source of truth; this walkthrough is the
map.

!!! warning "Production deploy requires the key ceremony"

    Do not skip [key-ceremony](../../runbooks/key-ceremony.md). The
    staging deployment can use a test keypair generated locally;
    production must use a YubiKey-generated keypair with two
    participants present.

## Phase 1 — VPS and DNS

### 1.1 Provision a VPS

Use a provider outside the target population's country (Iran,
Afghanistan). Recommended: Hetzner, DigitalOcean, or a European
provider. **Do not use a US provider if the threat model includes
US legal compulsion** — check the jurisdiction against
[threat-model](../../spec/threat-model.md).

Minimum specs:

- 2 vCPU
- 2 GB RAM
- 40 GB SSD (the ingest volume is separate)
- Debian 12
- Non-root SSH access

Detailed Terraform is in
[`infra/hardened-intake-infra/terraform/`](https://github.com/ordet-fa/acsip/tree/main/infra/hardened-intake-infra).

### 1.2 Point DNS at the VPS

Create an A record (and AAAA if the VPS has IPv6) for your domain.
Wait for propagation. Verify with `dig`.

### 1.3 Harden the host

Run the Ansible playbook:

```bash
cd infra/hardened-intake-infra/ansible
ansible-playbook -i inventory/production.ini hardening.yml
```

This configures UFW, sysctl, auditd, rootless Docker, and disables
core dumps.

**Read the playbook output.** Any skipped step is a question to
answer, not a step to ignore.

See [T5.2](../../tickets/phase-5/T5.2-ansible-hardening.md) for what
the playbook does and why.

## Phase 2 — Storage

### 2.1 Create the LUKS volume

Create a separate volume or partition, format it with LUKS, and
mount it at `/var/ingest`.

The exact steps depend on your VPS provider. The Terraform module
`modules/luks/` covers the common case.

**Record the LUKS passphrase.** It is not recoverable.

### 2.2 Configure auto-mount

The volume must mount at boot without prompting. This is why the
LUKS passphrase is stored in `/etc/crypttab` — which is why it must
be a strong passphrase and the host must be hardened first.

See [T5.2](../../tickets/phase-5/T5.2-ansible-hardening.md) for the
`luks-mount` role.

## Phase 3 — WireGuard

### 3.1 Configure the WireGuard server

Copy `wg0.conf.example` from
[`infra/hardened-intake-infra/compose/`](https://github.com/ordet-fa/acsip/tree/main/infra/hardened-intake-infra/compose)
to `/etc/wireguard/wg0.conf` on the host.

Generate server keys:

```bash
wg genkey | tee /etc/wireguard/server.key | wg pubkey > /etc/wireguard/server.pub
chmod 600 /etc/wireguard/server.key
```

Edit `wg0.conf` to use the keys.

### 3.2 Generate the first operator peer

```bash
./scripts/gen-wg-client.sh <operator-name>
```

This produces a client config. Distribute it to the operator **over
a pre-agreed secure channel**, not email.

See [T5.4](../../tickets/phase-5/T5.4-wireguard-overlay.md).

### 3.3 Verify

From a WireGuard-connected client:

```bash
curl -sS http://10.66.0.1:8443/internal/health
```

Expected: `{"status": "ok"}`.

From a non-WireGuard client, the same call must fail (connection
refused or timeout).

## Phase 4 — Intake service

### 4.1 Configure the environment

Copy `docker-compose.yml` and `Caddyfile` from
[`infra/hardened-intake-infra/compose/`](https://github.com/ordet-fa/acsip/tree/main/infra/hardened-intake-infra/compose)
to the host. Create a `.env` file with:

- `APP_ENV=production`
- `INGEST_DIR=/var/ingest`
- `MAX_PAYLOAD=52428800`
- `CORS_ORIGINS=https://<your-domain>`
- `SENTRY_DSN=` (optional; leave empty to disable)

**Do not commit `.env`.** It is gitignored.

### 4.2 Start the stack

```bash
docker compose up -d
```

### 4.3 Verify

```bash
curl -sS https://<your-domain>/health
```

Expected: `{"status": "ok"}`.

```bash
curl -sS https://<your-domain>/health/ready
```

Expected: `{"status": "ok"}` if the LUKS volume is writable.

### 4.4 Check TLS

```bash
curl -sS -I https://<your-domain>/
```

Expected headers:

- `Strict-Transport-Security: max-age=31536000; includeSubDomains; preload`
- `Content-Security-Policy: default-src 'self'; ...`
- `X-Frame-Options: DENY`

If any is missing, the Caddy config is wrong. Fix it before
continuing.

## Phase 5 — Key provisioning

### 5.1 Generate the operator keypair

Follow [key-ceremony](../../runbooks/key-ceremony.md). This is a
two-person procedure: one operator, one witness.

### 5.2 Deploy the public key

```bash
airgap ceremony export-pubkey --yubikey primary --out /mnt/deploy/k_pub_current.pem
```

Copy `k_pub_current.pem` and its signature to the host, and place
them where the intake server serves them:

```bash
scp k_pub_current.pem k_pub_current.sig <host>:/srv/intake/keys/
```

The client fetches this public key during initial load.

### 5.3 Verify

```bash
curl -sS https://<your-domain>/keys/k_pub_current.pem
```

Expected: the PEM file.

```bash
curl -sS https://<your-domain>/keys/k_pub_current.sig
```

Expected: the signature file.

## Phase 6 — Air-gap station

### 6.1 Provision the air-gap machine

Follow [airgap-workstation](../../runbooks/airgap-workstation.md).
This is a half-day procedure: hardware prep, OS install, physical
network removal, YubiKey setup, sealing.

Do not rush this. Every "⚠️" in the runbook is a real harm if
skipped.

### 6.2 Run the first batch

Follow [operator-workflow](../../runbooks/operator-workflow.md)
end-to-end with a test submission.

### 6.3 Verify chain-of-custody

The physical log has every entry, signed. The digital backup is on
a LUKS USB stored with the log.

See [chain-of-custody](../../runbooks/chain-of-custody.md).

## Phase 7 — Handoff to the operator

### 7.1 Training

The deployer is not the operator. The operator runs through
[training-curriculum](training-curriculum.md) sessions 1–5 with a
maintainer.

### 7.2 Onboarding

Follow [operator-onboarding](../../runbooks/operator-onboarding.md).

### 7.3 Sign the handoff

The deployer and the operator both sign a handoff record in the
private NoH ops log. The deployer steps back; the operator is now
the primary.

## What can go wrong

The most common problems at each phase, and where to look:

| Phase       | Symptom                            | Where to look                                                   |
| ----------- | ---------------------------------- | --------------------------------------------------------------- |
| VPS         | SSH blocked after Ansible          | `incident-response §4`; you may have locked yourself out        |
| DNS         | Domain does not resolve            | Wait; check with `dig +trace`                                   |
| LUKS        | Volume does not mount at boot      | `crypttab` entry is wrong or passphrase is wrong                |
| WireGuard   | Peer cannot reach `10.66.0.1:8443` | Check peer config; check firewall allows UDP                    |
| Intake      | Caddy returns 502                  | Backend container not started; `docker compose logs`            |
| TLS         | Missing HSTS                       | Caddy config is wrong; re-check                                 |
| Key         | Client rejects the public key      | Signature does not verify; re-export and re-deploy              |
| Air-gap     | Cannot install libsodium           | The air-gap was sealed too early; see `airgap-workstation §2.3` |
| First batch | `PlaintextLengthMismatch`          | Envelope corrupted; re-pull per `troubleshooting`               |

## After deployment

- **Monitor the intake server's disk usage.** `/var/ingest` fills
  up if operators do not pull regularly.
- **Rotate keys annually.** See
  [key-ceremony §3](../../runbooks/key-ceremony.md).
- **Update dependencies.** Security advisories are published;
  upgrade and re-test.
- **Run the red-team checklist before every release.**
  See [red-team-checklist](../../runbooks/red-team-checklist.md).

## If you get stuck

- Re-read the linked runbook. The answer is almost always there.
- Check [troubleshooting](../../runbooks/troubleshooting.md).
- Escalate to the maintainer team via the pre-agreed channel.
- Do not skip steps, improvise, or "just try one thing." Every
  improvisation is a footgun in a system designed to be followed
  exactly.
