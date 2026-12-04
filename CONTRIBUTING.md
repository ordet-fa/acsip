# Contributing to NoH ACSIP

## Non-negotiable rules

1. **DCO required.** Every commit carries `Signed-off-by:`.
2. **GPG-signed commits on `main`.**
3. **Two maintainer approvals** for paths under:
   - `docs/spec/`
   - `packages/react-zero-knowledge-intake/src/crypto/`
   - `crates/airgap-core/`
   - `apps/stateless-intake-fastapi/app/core/security.py`
4. **No real data in the repo.** Synthetic fixtures only. CI runs
   `gitleaks` + custom PII detector (phone numbers, GPS coords,
   Persian/Arabic names).
5. **No operational details in public issues.** No staging URLs, tokens,
   IPs, operator identities.
6. **No new dependency in a crypto-adjacent path without an ADR.**
   Auto-merge disabled for `libsodium*`, `ring`, `rustls`,
   `cryptography`, `pynacl`, and YubiKey/HSM crates.
7. **Fuzzing required for any parser change.** New or modified parser
   requires a fuzz target + CI fuzz smoke.
8. **Threat-model impact statement in every PR.** Fill in the
   "Threat-model impact" section of the PR template. Medium/high requires
   maintainer review.

## Branch model

- `main` — protected, linear history, signed commits.
- `feat/<ticket-id>-<slug>` — feature branches.
- `fix/<ticket-id>-<slug>` — bug fixes.

PRs are rebase-merged, never squash-merged (DCO signatures must survive).

## Local development

```bash
make install
make test
```

See [`docs/mkdocs.yml`](docs/mkdocs.yml) for the docs preview:
`make docs-serve`.

## Commit message format

```
<ticket-id>: <summary>

<body, wrap at 72>

Signed-off-by: Name <email>
```

Example: `T1.2: pin .bin envelope format with KATs`

## Review SLA

Maintainers respond to PRs within **5 business days**. Security-sensitive
PRs within **2 business days**.

## Reporting security issues

Do **not** open a public issue. See [SECURITY.md](SECURITY.md).
