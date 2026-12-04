# ADR-0015: RTL and low-literacy UX baseline

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** Medium

## Context

The target submitter population includes Persian, Dari, and Arabic
speakers, some of whom are illiterate or low-literate. The threat model
also includes device seizure and stigma — a submitter whose device is
inspected must not have an obvious "I reported something" trail.

Options:

1. **Standard Western web form, English-first.** Rejected — hostile to
   the target population.
2. **Translation of an English UX.** Rejected — translation alone does
   not solve illiteracy.
3. **RTL-first, icon-heavy, voice-guided UX.** Adopted.

## Decision

Adopt option 3. The baseline UX is:

**Layout and type:**

- RTL layout by default when the browser locale is `fa`, `prs` (Dari),
  or `ar`.
- Vazirmatn font (OFL), self-hosted from the same origin (no CDN).
- Minimum body font size 16px; headings 20px+.
- High contrast: WCAG 2.1 AA minimum, AAA for safety-critical text
  (panic button, submit).

**Language:**

- Three locales at launch: English, Persian (`fa`), Dari (`prs`).
- Arabic deferred to 1.1 (same script, more review needed for register).
- Fallback chain: `prs` → `fa` → `en`. `fa` → `en`.

**Interaction:**

- One-tap core actions: record voice, attach photo, submit text.
- Icon + label for every control; icons alone are not acceptable for
  submit/cancel.
- Voice-guided onboarding on first visit — a short audio intro in the
  detected locale, dismissible with a visible mute button.
- No multi-page wizard. Single scroll with sticky submit button.
- Progress is a simple three-step visual: Record → Review → Submit.

**Safety:**

- Panic button visible at all times (top-right, universal icon).
- No success screen that says "we received your report." Copy is
  neutral: "Done." with a small checkmark.
- No title tag or meta description that reveals purpose to someone
  inspecting the device. Site metadata is a neutral name; see
  separate SEO guidelines in `docs/guides/community/`.

**Accessibility:**

- WCAG 2.1 AA: focus management, keyboard navigation, screen reader
  labels, form error association.
- Contrast ratio: 4.5:1 body, 7:1 for submit and panic.

**Review:**

- Native-speaker review of safety-critical copy.
- Low-literacy user testing before 1.0 (at least 5 participants).

## Consequences

**Positive:**

- Usable by the target population.
- Meets a standard (WCAG 2.1 AA) that is testable in CI.
- Safety copy is neutral.

**Negative:**

- Translation review is a bottleneck.
- Voice guidance requires audio hosting; audio files must be served
  from the same origin (no CDN).
- Low-literacy testing may surface UX changes late.

**Neutral:**

- Localization is an ongoing cost; each new locale needs native review.

## Alternatives considered

- **English-first, translate later:** rejected on accessibility.
- **Icons only:** rejected on clarity.
- **Multi-page wizard:** rejected on friction.

## Review triggers

- Adding a locale.
- Any UX change to panic button or submit flow.
- Any accessibility regression in CI.
