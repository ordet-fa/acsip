# Accessibility report

**Status:** Stub — populated at T2.7 (Accessibility + low-literacy
UX review)
**Last updated:** 2026-12-02 (pre-implementation)

## Purpose

This page reports the accessibility status of the client package
(`react-zero-knowledge-intake`) against the ADR-0015 baseline. It is
a living document, updated at every release.

Accessibility is treated as a **bug class**, not an enhancement.
A regression here blocks a release.

## Baseline

Per [ADR-0015](../../adr/0015-rtl-low-literacy-ux.md):

- WCAG 2.1 Level AA minimum.
- WCAG 2.1 Level AAA for safety-critical text (panic button,
  submit).
- RTL layout for Persian and Dari.
- Minimum body font size 16px.
- Icon + label for all primary actions.
- Keyboard navigation for every flow.
- Screen reader labels for every control.

## Current status

**Pre-implementation.** The client package is scaffolded (T2.1) but
the accessibility audit has not run. The table below is filled in at
T2.7.

| Area                                   | Status | Notes                  |
| -------------------------------------- | ------ | ---------------------- |
| Color contrast (body text ≥ 4.5:1)     | —      | Pending T2.7           |
| Color contrast (safety-critical ≥ 7:1) | —      | Pending T2.7           |
| Keyboard navigation (submit flow)      | —      | Pending T2.7           |
| Keyboard navigation (panic button)     | —      | Pending T2.7           |
| Screen reader (NVDA)                   | —      | Pending T2.7           |
| Screen reader (VoiceOver)              | —      | Pending T2.7           |
| Focus management (error states)        | —      | Pending T2.7           |
| RTL layout (fa, prs)                   | —      | Pending T2.7           |
| Icon-only controls                     | —      | Should be zero; verify |
| Automated axe check (AA)               | —      | Pending T2.7           |

## Known gaps

None yet. This section will list gaps discovered during the audit
and the plan for closing them.

## How to report an accessibility issue

Accessibility issues are bugs. Use the
[bug report template](https://github.com/ordet-fa/acsip/issues/new?template=bug_report.md)
and tag the report with `a11y`. If the issue affects someone's
ability to safely submit, say so in the report — it raises the
severity.

## Testing tools used

When the audit runs at T2.7:

- **Automated:** `@axe-core/playwright` on the demo page.
- **Manual:** keyboard-only walkthrough, NVDA or VoiceOver
  walkthrough, contrast checker.
- **User testing:** at least five participants, including at least
  one low-literacy user, as part of T6.1 / T7.6.

## Update cadence

This page is updated:

- At every release (pre-release audit).
- When a new user-facing component is added.
- When a reported accessibility issue is fixed.

A stale report is a warning sign. If this page has not been updated
in the last 90 days, open an issue.
