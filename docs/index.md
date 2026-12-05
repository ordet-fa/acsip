# NoH ACSIP

**Anonymous Citizen & Stateless Ingestion Protocol** — a high-usability,
zero-knowledge submission pipeline for vulnerable, stateless, and
low-literacy populations facing nation-state surveillance.

!!! warning "Not audited"

    ACSIP has **not** undergone external cryptographic audit. The
    project ships with documented compensating controls (see
    [ADR-0008](adr/0008-no-audit-compensating-controls.md) and
    [audit-prep](spec/audit-prep.md)). Use of the protocol carries
    residual risk that would have been reduced by a paid audit.

    Do not deploy ACSIP as the sole channel for a high-risk population
    without reviewing the threat model and the audit preparation
    document first.

## What ACSIP is

ACSIP is a **one-way** encrypted submission channel. A submitter in a
browser produces a `.bin` envelope that only the operator (holding an
offline private key on a hardware token) can decrypt. The intake server
in the middle is cryptographically blind — it stores ciphertext, logs
no client identifiers, and cannot link two submissions.

The protocol is specified in [ACSIP v1.0](spec/acsip-v1.md). It is
implemented in four independent open-source modules.

## Where to start

Choose the path that matches your role.

### I am a developer

You want to embed secure submission into a site, or understand the
crypto.

- [Client crypto](https://github.com/ordet-fa/acsip/tree/main/packages/react-zero-knowledge-intake) — React
  hooks and components
- [Envelope format](spec/bin-format.md) — the wire format
- [Cryptographic construction](spec/crypto.md) — X25519 + XChaCha20-Poly1305
- [ADR index](adr/index.md) — every architectural decision
- [Ticket index](tickets/index.md) — the work plan

### I am an operator or sysadmin

You are deploying ACSIP for an organization, or running the review
workflow.

- [Deployment walkthrough](guides/operator/deploy-walkthrough.md)
- [Air-gap workstation runbook](runbooks/airgap-workstation.md)
- [Operator workflow](runbooks/operator-workflow.md)
- [Key ceremony](runbooks/key-ceremony.md)
- [Incident response](runbooks/incident-response.md)

### I am a submitter, or advising submitters

You are considering sending information, or helping someone who is.

- [Submitter guide](guides/community/submitter-guide.md)
- [Staying safe online](guides/community/staying-safe-online.md)

## What ACSIP does not do

This is as important as what it does.

- **It does not protect against a compromised device.** If the
  submitter's browser, operating system, or extension is malicious,
  no client-side crypto can help.
- **It does not provide anonymity against a global passive adversary.**
  Submitters facing targeted state surveillance should use Tor or
  equivalent (see the [threat model](spec/threat-model.md)).
- **It does not provide two-way communication.** No reply channel,
  no status check, no receipt. This is deliberate
  ([ADR-0013](adr/0013-two-way-comms-deferred.md)).
- **It does not protect against operator coercion.** A coerced
  operator with the YubiKey can decrypt everything. The air-gap and
  chain-of-custody reduce the risk; they do not eliminate it.
- **It is not post-quantum.** A harvest-now-decrypt-later adversary
  can decrypt future submissions once a sufficiently capable quantum
  computer exists.

## The four modules

| Module                                                                  | Language          | License | Purpose                           |
| ----------------------------------------------------------------------- | ----------------- | ------- | --------------------------------- |
| [`react-zero-knowledge-intake`](modules/react-zero-knowledge-intake.md) | TypeScript        | MIT     | Client crypto + metadata scrubber |
| [`stateless-intake-fastapi`](modules/stateless-intake-fastapi.md)       | Python            | MIT     | Stateless ciphertext ingestion    |
| [`airgap-review-cli`](modules/airgap-review-cli.md)                     | Rust              | GPL-3.0 | Offline decrypt + redaction       |
| [`hardened-intake-infra`](modules/hardened-intake-infra.md)             | Terraform/Ansible | MIT     | Turnkey hardened deployment       |

Each module can be adopted independently. The
[problem/solution analysis](spec/problem-solution.md) explains why we
built ACSIP instead of adopting GlobaLeaks or SecureDrop, and why the
choice is specific to NoH's target population.

## Project status

- **Repository:** public; migrating to the NoH organization at 1.0.
- **Version:** pre-1.0. Protocol spec v1.0.0 is frozen; implementation
  is in progress.
- **Not audited:** see the warning above.
- **Contributions:** strict policy per
  [ADR-0009](adr/0009-strict-contribution-policy.md). See
  [CONTRIBUTING](https://github.com/ordet-fa/acsip/blob/main/CONTRIBUTING.md).

## Reporting security issues

Do **not** open a public issue. See
[SECURITY.md](https://github.com/ordet-fa/acsip/blob/main/SECURITY.md) for
the private disclosure path.

## License

Mixed per [ADR-0007](adr/0007-licensing.md):

- MIT for the client, backend, shared-types, and infrastructure.
- GPL-3.0-or-later for the CLI (operator-side; changes must remain
  open so redaction logic is always reviewable).
- CC-BY-4.0 for documentation.

Full details in
[LICENSE-NOTICE.md](https://github.com/ordet-fa/acsip/blob/main/LICENSE-NOTICE.md).
