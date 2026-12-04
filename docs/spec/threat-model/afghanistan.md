# Threat Model — Afghanistan

**Status:** v0.1 (to be finalized at T1.10)
**Parent:** `threat-model.md`
**Last reviewed:** 2026-12-02
**Reviewer:** Developer team (NoH review pending)

## 1. Context

Since the Taliban's return to power in August 2021, the space for
free expression, women's rights, and minority protections in
Afghanistan has collapsed. Journalists, women seeking education,
LGBTQ+ individuals, former security personnel, and ethnic and
religious minorities face severe physical, legal, and social threats.

The internet landscape in Afghanistan differs sharply from Iran's:
less sophisticated state censorship infrastructure, but more
physical threat, more instability, and less ability to use
circumvention tools reliably.

## 2. Network-layer threats

### 2.1 Infrastructure

- Internet coverage is uneven; urban areas (Kabul, Herat, Mazar-i-
  Sharif, Kandahar) have reasonable connectivity; rural areas often
  do not.
- Mobile networks are the dominant access method. Fixed-line
  broadband is limited.
- **Electricity instability** affects device availability and
  charging; submitters may work under time pressure.
- **Cross-border reliance:** some Afghan traffic transits Iran or
  Pakistan, exposing it to those states' filtering and surveillance
  as well.

### 2.2 Censorship

- **Ministry of Communications and Information Technology** (under
  Taliban control) regulates ISPs.
- **Shutdowns** have been ordered (e.g., during protests, and in
  specific provinces).
- **Social media restrictions** targeted at content deemed against
  sharia or Taliban policy; enforcement is inconsistent but has
  included arrests for posting.
- **Women's access** has been restricted by decree; enforcement
  varies by region and household.

### 2.3 Interception

- Interception capability at the state level is less publicly
  documented than Iran's. Technical capacity is unclear.
- **Regional actors** (Pakistan, Iran, and possibly others) are
  suspected of intercepting Afghan traffic that transits their
  networks.
- **Data localization** is not enforced at Iranian scale, but
  domestic ISPs are not independent of state pressure.

### 2.4 SIM registration

- **SIM registration** requires identity documents. Anonymous SIMs
  are difficult to obtain.
- **Family-controlled SIMs** are common — a phone may be registered
  to a father or husband, giving that person visibility into the
  phone's use.

### 2.5 Implications for ACSIP

- Connectivity is a practical constraint, not a protocol one: the
  UI must tolerate slow, intermittent connections.
- Cross-border transit through Iran means Iranian filtering applies
  to some Afghan traffic; the intake domain should be resilient to
  both.
- SIM registration means the submitter cannot be anonymous to their
  ISP without an additional layer (Tor, foreign SIM, community
  access point).
- The domain-disguise strategy (ADR-0015) remains relevant but the
  threat of physical discovery often dominates the digital.

## 3. Device-level threats

- **Physical device seizure** is common. Taliban raids on homes,
  checkpoints, and border controls involve phone searches.
- **Shared devices** are more common than in Iran; a woman's phone
  may be inspected by a male family member.
- **Low device security** — older Android versions without recent
  security updates are prevalent.
- **App-level scrutiny** — WhatsApp, Telegram, and browser history
  are routinely checked.

### Implications for ACSIP

- The panic button must work reliably on older browsers.
- The intake site MUST NOT leave obvious history traces.
- Community guidance must address shared-device inspection.
- Audio submissions may be safer than text for low-literacy users
  who share a device.

## 4. Legal and coercive threats

- **Taliban decrees** restrict women's education, movement, dress,
  and access to media. Violations can result in physical
  punishment, detention, or execution.
- **Media restrictions** on journalists; foreign journalists
  expelled or barred.
- **Former government and security personnel** face targeted
  reprisals.
- **Ethnic and religious minorities** (Hazara, Sikhs, Hindus,
  Christians, Sufis, Ahmadiyya) face systematic persecution.
- **LGBTQ+ individuals** face capital punishment under Taliban
  interpretation of sharia.
- **No independent judiciary.** Legal recourse is effectively
  absent.

### Implications for ACSIP

- Any submission that could identify the submitter to the Taliban
  is life-threatening. NoH's operational security for submitters is
  therefore the dominant concern, not protocol-level improvements.
- The intake site MUST NOT require anything that could identify
  the submitter (already guaranteed by ACSIP, but NoH must not
  add out-of-band steps that undermine this).
- Submitters should be told, clearly, that no communication
  channel is fully safe in Afghanistan, and that ACSIP reduces
  risk rather than eliminating it.

## 5. Social threats

- **Gender-based risk:** A woman submitting from a family home may
  be discovered by a male relative. Audio is often safer than text
  for such users.
- **Community informants:** Local Taliban informants exist; even
  offline behavior can be reported.
- **Literacy:** adult literacy rates are low, especially among
  women. Multimodal (voice) submission is not a nice-to-have; it is
  the primary channel for many users.
- **Language diversity:** Dari and Pashto are both widely spoken;
  Hazaragi, Uzbek, Turkmen, Nuristani, and others also present.
  MVP targets Dari; Pashto is a 1.1 consideration.

### Implications for ACSIP

- Voice-first UX for MVP. Text is secondary.
- Dari translation is essential; Pashto deferred.
- The panic button must be very visible; the exit path must be
  fast.
- Community education must be delivered through trusted local
  networks, not just an online presence.

## 6. Adversary capability assessment

| Capability                | Present       | Notes                                                |
| ------------------------- | ------------- | ---------------------------------------------------- |
| DPI at national scale     | Unclear       | Less documented than Iran; capacity building ongoing |
| SNI filtering             | Selective     | Ad hoc, targeted                                     |
| TLS interception          | Unclear       | Not well-documented at scale                         |
| Tor blocking              | Partial       | Capacity varies by ISP                               |
| VPN blocking              | Partial       | Same                                                 |
| DNS manipulation          | Yes           | Regional variation                                   |
| Physical surveillance     | Yes, severe   | Dominant threat vector                               |
| Device seizure            | Yes, frequent | Raids, checkpoints, borders                          |
| SIM tracking              | Yes           | Registration required                                |
| Cross-border interception | Yes           | Via Iran, Pakistan transit                           |

## 7. Mitigations applied by ACSIP

1. **Application-layer crypto** — even if traffic is intercepted, the
   payload is sealed to the operator's key.
2. **No server-side identifiers** — the intake server cannot link a
   submission to a submitter (ADR-0004, ADR-0005).
3. **Voice-first UX** — allows low-literacy users to submit safely
   without typing (ADR-0015).
4. **No local storage** — a seized device reveals little (ADR-0010).
5. **Panic button** — fast exit in case of physical threat.
6. **Domain disguise** — the site does not advertise its purpose
   (operational, not protocol).

## 8. What is not mitigated by ACSIP alone

1. Physical surveillance by Taliban forces or informants.
2. A submitter's family member discovering the submission.
3. SIM registration linking a submission to a phone number (even
   with ACSIP, the ISP knows which SIM was used and when).
4. Cross-border interception by Iran or Pakistan (mitigated but not
   eliminated by TLS + application-layer crypto).
5. A compromised device.

These are severe. NoH's community guidance MUST be honest that ACSIP
is a tool, not a shield.

## 9. Open questions for NoH review (T1.10)

- What regions and populations inside Afghanistan is NoH prioritizing?
- Is there a specific pattern of NoH submissions being intercepted,
  that should reshape the threat model?
- Does NoH have trusted intermediaries inside Afghanistan who can
  relay submissions from high-risk submitters?
- Is Dari translation and voice-first UX sufficient, or is Pashto
  required for MVP (scope note: currently deferred to 1.1)?
- What is NoH's protocol when a submitter reports Taliban
  investigation post-submission?

These questions shape the final v1.0 threat model at T1.10.
