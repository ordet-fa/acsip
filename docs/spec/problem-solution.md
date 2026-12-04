# Problem / Solution Analysis

**Status:** Draft for T1.10 workshop with NoH
**Date:** 2026-12-02
**Author:** Developer team
**Reviewer (pending):** NoH

## 1. Problem statement

NoH needs a secure, high-usability channel for individuals in Iran
and Afghanistan to submit sensitive information (testimonies,
documents, voice recordings) without exposing their identity to
state surveillance, ISP interception, infrastructure seizure, or
legal coercion.

Key constraints:

- Submitters include low-literacy and non-technical users.
- Mobile browsers are the dominant access method.
- Submitters may share devices with family members or be subject to
  device inspection.
- The state has DPI, SNI filtering, TLS interception capability, and
  a history of targeting activists.
- NoH is a small organization without dedicated security engineering
  staff.

Non-goals (for the initial deployment):

- A public-facing platform with accounts.
- A whistleblowing portal with structured forms.
- A two-way messaging system (deferred, ADR-0013).

## 2. Alternatives considered

### 2.1 GlobaLeaks

**What it is:** Open-source whistleblowing framework, widely deployed
by investigative journalists and anti-corruption organizations.
Tor-based by default, with a web interface for submitters and an
admin dashboard for recipients.

**Strengths:**

- Mature, battle-tested in hostile environments.
- Full lifecycle: submission, review, dialogue, publication.
- Active community, ongoing maintenance.
- Free (AGPL-3.0).

**Weaknesses for our use case:**

1. **Form-heavy UI.** GlobaLeaks revolves around structured forms,
   multi-field questionnaires, and tracking codes. For low-literacy
   submitters, this is intimidating and unusable.
2. **Clear "whistleblowing" footprint.** Visiting a GlobaLeaks
   instance on a monitored device is a signal. Domain-level traffic
   (SNI/DNS) reveals purpose; browser history reveals visits.
3. **Tor-dependent for anonymity guarantees.** Submitters must
   install Tor, which is a non-trivial barrier in the target
   population. Without Tor, GlobaLeaks' threat model degrades.
4. **Coupled architecture.** The intake server and admin dashboard
   are the same application. Seizing the server compromises both
   ciphertext and admin session state.
5. **No multimodal-first UX.** Voice submission is possible but not
   the primary interaction model.
6. **No panic button.** Instant-exit functionality is not built-in.

**Verdict:** Well-suited to investigative journalism outlets with
literate, security-aware submitters. Poor fit for the low-literacy,
high-surveillance population NoH serves.

### 2.2 SecureDrop

**What it is:** Open-source whistleblowing platform developed by
Freedom of the Press Foundation. Tor-based. Used by major newsrooms.

**Strengths:**

- Strong security posture, air-gapped architecture (the _app_ server
  and _monitor_ server are separate).
- Well-audited, widely reviewed.
- Active community.

**Weaknesses for our use case:**

1. **Requires Tor.** Tor Browser is mandatory; the client cannot use
   a standard browser. This is a hard barrier for our population.
2. **Requires an instance-specific flow.** Submitters must obtain
   the `.onion` address securely; this is a step that requires
   security awareness we cannot assume.
3. **Terminal-based admin workflow.** Operators must be comfortable
   with a CLI-heavy process. NoH's operators are not.
4. **Design does not target low-literacy multimodal UX.** The form
   is a text interface.
5. **Scope mismatch.** SecureDrop targets newspapers with
   substantial technical capacity. NoH is smaller.

**Verdict:** Excellent for large newsrooms. Over-engineered and
under-usable for our population.

### 2.3 Hybrid: embed a custom intake into an existing site

**What it is:** Use a plausible-looking public site (news, culture,
education) as the entry point. The intake form is one feature among
many; a casual observer sees a normal site. Crypto is client-side.
Backend is stateless. Operator review is air-gapped.

**Strengths:**

- No obvious "whistleblowing" signal.
- Standard browser works.
- Full UX control for low-literacy design.
- Crypto guarantees are preserved.

**Weaknesses:**

- We build and maintain the whole stack.
- No community audit trail behind our crypto.

### 2.4 Build ACSIP (chosen)

**What it is:** A specification and reference implementation of a
one-way zero-knowledge intake protocol, distributed as four
independent open-source modules.

**Strengths:**

- Usable by the target population on standard browsers.
- Embeddable in a plausible site.
- Air-gapped operator workflow (ADR-0006).
- Customizable, auditable, open-source.
- Modular — other organizations can adopt one module without
  adopting all.

**Weaknesses:**

- Not audited (ADR-0008 documents compensating controls).
- Requires NoH to maintain a new codebase.
- No community track record yet.

## 3. Decision matrix

| Criterion                            | GlobaLeaks       | SecureDrop | Hybrid custom | ACSIP         |
| ------------------------------------ | ---------------- | ---------- | ------------- | ------------- |
| Low-literacy usability               | ✗                | ✗          | ✓             | ✓             |
| No Tor required                      | ✓ (but degrades) | ✗          | ✓             | ✓             |
| No obvious "whistleblower" footprint | ✗                | ✗          | ✓             | ✓             |
| Client-side crypto in browser        | Partial          | ✗          | Custom        | ✓             |
| Air-gapped operator workflow         | ✗                | ✓          | Custom        | ✓             |
| Multimodal (voice-first)             | ✗                | ✗          | ✓             | ✓             |
| Panic button                         | ✗                | ✗          | Custom        | ✓             |
| Mature / audited                     | ✓                | ✓          | ✗             | ✗             |
| Modest operator skill required       | ✓                | ✗          | ✓             | ✓             |
| Open source                          | ✓                | ✓          | Custom        | ✓             |
| Maintainability for NoH              | ✓                | Partial    | Depends on us | Depends on us |
| Time to deploy                       | 2–4 weeks        | 4–8 weeks  | 12–16 weeks   | 16–20 weeks   |

## 4. Chosen solution: ACSIP v1.0

ACSIP is the right choice because:

1. It matches the target population's constraints (low literacy,
   mobile browsers, no Tor, shared devices).
2. It preserves the strong guarantees of an air-gapped operator
   workflow (borrowed from SecureDrop's insight).
3. It is embeddable in a plausible site, avoiding the stigma and
   SNI risks of a dedicated whistleblowing domain.
4. Its modular architecture lets other organizations adopt parts of
   it — a public-good contribution beyond NoH's own needs.
5. It is designed for audit-substitute rigor (ADR-0008) rather than
   implying audits we do not have.

ACSIP is _not_ claiming to be better than GlobaLeaks or SecureDrop
in their own use cases. Those tools serve a literate,
security-aware population well. ACSIP serves a different population
with different constraints.

## 5. What ACSIP does not do

- It does not replace NoH's community engagement, legal support, or
  case management. It is one channel among several.
- It does not protect submitters from themselves. A submitter who
  names themselves in the submission, or who submits from a
  compromised device, is not protected.
- It does not provide two-way communication (ADR-0013).

## 6. Open questions for T1.10

1. Does NoH agree with the choice of ACSIP over GlobaLeaks or
   SecureDrop? What aspects of those tools' functionality does NoH
   actually need?
2. Is voice-first the right primary interaction, or is text
   required for MVP?
3. What languages must the initial UI support? (Current plan:
   English, Persian, Dari.)
4. How many operators will NoH have? How many air-gapped stations
   are needed?
5. What is NoH's incident-response protocol if a submitter reports
   being identified?
6. Does NoH need a two-way channel for MVP, or can it operate on
   existing channels for now?
7. What is the legal jurisdiction of the intake server NoH wants
   to deploy?
8. What is NoH's existing infrastructure (domains, hosting, DNS)
   that the intake site must integrate with?

These questions shape the final v1.0 problem/solution document at
T1.10.

## 7. References

- `threat-model.md` — threat model that motivates the choice
- `acsip-v1.md` — normative protocol
- ADR-0003 — crypto construction
- ADR-0004 — stateless backend rationale
- ADR-0006 — air-gap workflow
- ADR-0008 — no-audit compensating controls
- ADR-0013 — two-way deferral
- ADR-0015 — RTL and low-literacy UX baseline
