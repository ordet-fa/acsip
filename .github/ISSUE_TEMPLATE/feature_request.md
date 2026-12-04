---
name: Feature request
about: Propose a capability or change
labels: ["enhancement", "triage"]
assignees: []
---

## The problem

<!--
  What can't you do today? Describe the user need, not the solution.
  "I want to submit a voice memo from a browser with no JS" is a
  problem. "Add a `<VoiceInput/>` component" is a solution.
-->

## Proposed solution

<!-- Optional. If you have a specific design in mind, describe it. -->

## Alternatives considered

<!-- What did you try first? What did you reject, and why? -->

## Affected module(s)

- [ ] `react-zero-knowledge-intake`
- [ ] `stateless-intake-fastapi`
- [ ] `airgap-review-cli`
- [ ] `hardened-intake-infra`
- [ ] Spec / documentation
- [ ] Cross-cutting

## Threat-model impact

<!--
  Every feature changes the threat model, even slightly. Be honest:
  does this add a new code path, a new dependency, a new data flow,
  or a new user-visible signal?
-->

- [ ] No change to threat model
- [ ] Small change (describe)
- [ ] Requires threat-model review (a maintainer will add the
      `needs-threat-model-review` label)
- [ ] Requires an ADR (design change that future maintainers
      will need to understand)

## Does this belong in MVP (v1.0) or after?

- [ ] MVP — blocks the 1.0 release
- [ ] Post-MVP — a Phase 8+ item
- [ ] Unsure

<!--
  See docs/tickets/README.md for the current MVP scope and
  docs/adr/0013-two-way-deferred.md for explicitly deferred scope.
-->

## Alternatives in other tools

<!-- If you've used GlobaLeaks, SecureDrop, or another secure-drop
     tool, describe how they solve this. -->

## Checklist

- [ ] I have read SUPPORT.md and this is a feature, not a support
      question.
- [ ] I have searched existing issues and the ADR index for prior
      discussion.
- [ ] I have read the threat model and my feature does not weaken
      it without acknowledging the change.
