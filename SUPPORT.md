# Support

## What we can help with

| Question                                                          | Where                                                       |
| ----------------------------------------------------------------- | ----------------------------------------------------------- |
| "How do I install / use module X?"                                | Open a discussion: https://github.com/ordet-fa/acsip/discussions |
| "I found a bug in the client / backend / CLI"                     | Use the bug report template                                 |
| "I have an idea for a feature"                                    | Use the feature request template                            |
| "I want to discuss a design change that affects the threat model" | Use the security-adjacent template                          |
| "I want to deploy ACSIP in my organization"                       | Read `docs/guides/operator/` first; then open a discussion  |
| "How do I verify a release?"                                      | See `docs/runbooks/verify-release.md`                       |

## What we cannot help with

We do **not** provide:

- **Incident response for your deployment.** If your infrastructure
  is compromised, follow your own IR process. `docs/runbooks/incident-response.md`
  is a template, not a service.
- **Legal advice.** We do not advise on whether submitting is legal
  in your jurisdiction. That is for a lawyer in your country.
- **Operator coaching on individual submissions.** Redaction decisions
  are made by the operator, not by us.
- **Individual submitter safety planning.** ACSIP is one tool among
  many; safety planning should involve local organizations with that
  expertise.
- **Recovery of lost submissions.** ACSIP is designed to have no
  server-side recovery path (ADR-0004). A lost submission is lost.

## Security issues

Do **not** open a public issue. See [SECURITY.md](SECURITY.md).

## Response expectations

- **Bug reports:** triaged within 5 business days.
- **Discussions:** best-effort; no SLA.
- **Security reports:** see `SECURITY.md` for the SLA, which is
  stricter.

## Community

No public chat during MVP. Post-MVP, a Matrix room will be announced
in the README.

## Sponsorship and funding

The project has no funding for external support. If your organization
is using ACSIP and needs support, please consider:

- Contributing a fix or documentation improvement.
- Funding a specific feature via an issue tagged `funding-wanted`.
- Sponsoring a bug bounty (see `docs/spec/bounty-plan.md`).

## Translations

Translation contributions are welcome post-1.0. During MVP, the
supported locales are English, Persian (`fa`), and Dari (`prs`).
See `docs/guides/community/` for translation guidance.

## Accessibility

Accessibility reports are treated as bugs, not enhancements. Use the
bug report template and tag the report `a11y`.
