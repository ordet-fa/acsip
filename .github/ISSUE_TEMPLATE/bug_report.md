---
name: Bug report
about: Something is broken in a module or in the spec
labels: ["bug", "triage"]
assignees: []
---

## What is broken

<!-- One sentence. Which module, which behavior, which environment. -->

## Affected module(s)

- [ ] `react-zero-knowledge-intake`
- [ ] `stateless-intake-fastapi`
- [ ] `airgap-review-cli`
- [ ] `hardened-intake-infra`
- [ ] Spec / documentation
- [ ] CI / tooling

## Threat-model impact

<!--
  This is a security-critical project. Every bug report must state
  whether the bug could affect the threat model in
  docs/spec/threat-model.md. Honest "no, this is cosmetic" is fine.
  If yes, describe the impact. If unsure, choose "possible" and a
  maintainer will triage.

  Do NOT include exploit details for issues that could deanonymize
  submitters. If the bug is security-relevant, file it as a security
  advisory instead: https://github.com/ordet-fa/acsip/security/advisories/new
-->

- [ ] No threat-model impact (cosmetic, docs, or CI)
- [ ] Possible threat-model impact (describe below)
- [ ] Security-relevant — but I have redacted exploit details and
      will report the full details via the private security channel

Impact:

## Reproduction

<!-- Numbered steps. Use synthetic data only. -->

1.
2.
3.

## Expected behavior

<!-- What should have happened. -->

## Actual behavior

<!-- What happened instead. Include error messages, but scrub any
     PII or real submission content. -->

## Environment

- OS and version:
- Browser (if client):
- Node version (if client):
- Python version (if backend):
- Rust version (if CLI):
- Deployment: [ ] local [ ] staging [ ] production [ ] air-gap

## Logs / output

<!--
  Paste minimal excerpts. Use `<details>` for long blocks. Scrub
  headers, cookies, request bodies, and any identifier that could
  correlate a submission.
-->

<details>
<summary>Logs</summary>

```
paste here
```

</details>

## Checklist

- [ ] I have not included real submission content, real submitter
      data, or operator identities.
- [ ] I have read SUPPORT.md and this is a bug, not a usage question.
- [ ] I have searched existing issues for duplicates.
