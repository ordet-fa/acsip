# Modules

ACSIP is implemented in four independent open-source modules. Each
can be adopted alone; together they form the full protocol.

## The four modules

| Module                                                          | Language          | License | Purpose                            |
| --------------------------------------------------------------- | ----------------- | ------- | ---------------------------------- |
| [`react-zero-knowledge-intake`](react-zero-knowledge-intake.md) | TypeScript        | MIT     | Client crypto + metadata scrubber  |
| [`stateless-intake-fastapi`](stateless-intake-fastapi.md)       | Python            | MIT     | Stateless ciphertext ingestion API |
| [`airgap-review-cli`](airgap-review-cli.md)                     | Rust              | GPL-3.0 | Offline decrypt + redaction CLI    |
| [`hardened-intake-infra`](hardened-intake-infra.md)             | Terraform/Ansible | MIT     | Turnkey hardened deployment        |

## How they fit together

```
┌───────────────────────────────────────────────────────────────┐
│ CLIENT BOUNDARY                                               │
│ react-zero-knowledge-intake                                   │
│   scrub → encrypt → .bin envelope                             │
└───────────────────────────────────────┬───────────────────────┘
                                        │ HTTPS
                                        ▼
┌───────────────────────────────────────────────────────────────┐
│ SERVER BOUNDARY                                               │
│ stateless-intake-fastapi  (deployed by hardened-intake-infra) │
│   strip headers → validate → write ciphertext                 │
└───────────────────────────────────────┬───────────────────────┘
                                        │ WireGuard
                                        ▼
┌───────────────────────────────────────────────────────────────┐
│ OPERATOR BOUNDARY                                             │
│ airgap-review-cli                                             │
│   decrypt → review → redact → export                          │
└───────────────────────────────────────────────────────────────┘
```

See [ACSIP v1.0](../spec/acsip-v1.md) §3 for the trust boundaries in
detail.

## Adopting a single module

The modules were split specifically so an organization can use one
without the others:

- **A newsroom with an existing secure-drop backend** can adopt only
  `react-zero-knowledge-intake` for the client side, producing `.bin`
  envelopes for its own backend — as long as the backend implements
  the format in [bin-format.md](../spec/bin-format.md).
- **A clinic with its own client** can adopt only
  `stateless-intake-fastapi` to receive envelopes from its own
  submission form, and use `airgap-review-cli` for the operator side.
- **An operator team with its own deployment** can use only
  `airgap-review-cli` if their backend already produces compatible
  envelopes.
- **A sysadmin** can use `hardened-intake-infra` as a reference for
  deploying any of the other modules; the example configs work with
  the reference backend but can be adapted.

The compatibility contract is the `.bin` format and the crypto
construction. As long as your implementation matches the spec, it
interoperates with the rest of ACSIP.

## Licenses

Mixed per [ADR-0007](../adr/0007-licensing-strategy.md):

- MIT for the client, backend, shared-types, and infrastructure —
  maximises adoption.
- GPL-3.0-or-later for the CLI — ensures any fork's redaction logic
  remains open, because redaction logic is where PII leaks live.
- CC-BY-4.0 for documentation.

Full details in
[LICENSE-NOTICE.md](https://github.com/NoH/acsip/blob/main/LICENSE-NOTICE.md).

## Status

All four modules are **pre-1.0**. The protocol spec is frozen;
implementations are in progress. See
[tickets](../tickets/index.md) for the current phase and what is
landing when.

None of the modules are externally audited. See
[ADR-0008](../adr/0008-no-audit-compensating-controls.md).
