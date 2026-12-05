---
name: Security-adjacent design discussion
about: Propose or question a design decision that affects the threat model
labels: ["security-adjacent", "triage"]
assignees: []
---

<!--
  Use this template for:
    - "I think the header stripping strategy has a gap"
    - "Should the client use X instead of Y?"
    - "The threat model doesn't cover adversary Z"
    - "This ADR seems to have a hole"

  Do NOT use this template for:
    - Reporting an exploitable vulnerability (use the private
      security advisory path: https://github.com/ordet-fa/acsip/security/advisories/new)
    - General support questions (use Discussions)
    - Feature requests (use the feature template)

  If what you have could be exploited against a live deployment,
  do not file it here. Use the security advisory path.
-->

## Summary

<!-- One sentence. What design decision, threat-model assumption,
     or control are you questioning or proposing to change? -->

## Which ADR / spec section?

<!-- Link to the specific ADR or spec section. -->

- ADR:
- Spec section:

## What you think is wrong or missing

<!--
  Be specific. "This is insecure" is not a report. "The claim in
  ADR-0005 that headers are stripped before logging holds only if
  middleware order is X; if Y is added later, headers leak" is a
  report.
-->

## Threat-model relevance

<!-- Which adversary from docs/spec/threat-model.md §2 does this
     affect? Under what conditions? -->

## Proposed change

<!-- What would you change? What would you NOT change? -->

## Would this require a new ADR?

- [ ] Yes — supersedes or amends an existing ADR
- [ ] Yes — new decision
- [ ] No — a spec clarification
- [ ] Unsure

## Have you exploited this?

- [ ] No, this is a theoretical / design concern
- [ ] No, but I have a proof-of-concept that I will share privately
- [ ] Yes, I have exploited this. I am reporting it privately via
      the security advisory path, not here.

<!--
  If you answered "yes" to the last option, stop here and report
  privately. Continuing here risks disclosure before a fix.
-->

## Checklist

- [ ] I have not included real submission content, real submitter
      data, or operator identities.
- [ ] I have read the relevant ADR and spec section before posting.
- [ ] If this could be exploited against a live deployment, I am
      reporting privately instead.
