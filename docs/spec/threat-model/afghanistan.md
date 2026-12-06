# Threat Model — Afghanistan

**Status:** v0.1 (drafted; to be finalized at T1.10)
**Date:** 2026-12-06
**Parent:** `../threat-model.md` §8
**Confidence:** Medium. Afghanistan's post-2021 environment is
rapidly changing and less documented by outside researchers than
Iran's. T1.10 is the primary source of field knowledge.

## 1. Why Afghanistan is in scope

NoH serves submitters inside Afghanistan who face Taliban-directed
surveillance, gender-based persecution under Taliban edicts,
political violence, and statelessness risk. The threat model assumes
a state adversary with rapidly consolidating capability and a
primary emphasis on physical enforcement alongside network-level
surveillance.

## 2. Network topology and ISP landscape

**Fragmented ISP landscape.** Afghanistan's ISPs are less centralized
than Iran's. Major providers include Afghan Wireless, Roshan, Etisalat
Afghanistan, MTN Afghanistan, and various local ISPs. Filtering is
per-provider rather than systematic national-level, but this is
changing as the Taliban consolidates telecom oversight (Ministry of
Communications and Information Technology).

**DPI and SNI filtering.** Less systematic than Iran but present.
Blocking patterns depend on which provider the submitter uses.
Encrypted Client Hello (ECH), where the browser and CDN support it,
evades SNI inspection.

**TLS interception.** Less documented than in Iran. Do not assume
absent; certificate transparency monitoring is still the defense.

**Mobile carriers.** SIM registration is required and tightened under
Taliban oversight. Mobile numbers are correlators. Carrier
cooperation with the current authorities is the assumed posture.

**Internet shutdowns.** Historically localized and provincial-level.
National shutdowns less frequent than Iran's but not absent.

## 3. Tor accessibility

**Less systematically blocked than Iran.** Tor may work without
bridges in some regions and ISPs. Pluggable transports help where
blocked. Physical device inspection at checkpoints is the bigger
threat than network-level blocking.

**Recommendation.** ACSIP does not require Tor. Afghan submitters
for whom network-level correlation is a risk SHOULD use Tor; if
direct access works, no bridge is required. Bridge distribution via
NoH community channels as in the Iran case.

## 4. Legal framework

- **Taliban decrees and sharia-influenced law.** Legal protections
  available to submitters are limited and dependent on the specific
  Taliban office and locality.
- **No functioning independent judiciary.** Legal recourse is
  unreliable; legal coercion is more like ad-hoc enforcement than
  formal legal process.
- **Gender-based edicts.** Taliban edicts since 2021 have curtailed
  women's education, work, movement, and dress. Documented at scale
  by UN and international press.
- **Criminalization of contact with foreign organizations.**
  Submitting to NoH itself may be framed as contact with an "enemy"
  or "foreign-backed" entity.

In-country legal warnings are mandatory (§3.3 of the parent doc).
The specific warning text is a T2.7 / T7.6 decision, and MUST be
reviewed with NoH field knowledge because the risk to women is
materially higher than to men.

## 5. Adversary specifics

- **Taliban General Directorate of Intelligence (GDI)** — primary
  intelligence adversary. Capabilities in flux as the current
  government consolidates.
- **Ministry for the Propagation of Virtue and the Prevention of
  Vice (MPVPV)** — moral enforcement; directly relevant to gendered
  surveillance.
- **Provincial governors and local commanders** — enforcement
  varies by locality; some are more aggressive than others.
- **Domestic ISPs** — required to cooperate with Taliban telecom
  oversight.
- **Informants in communities** — social-engineering risk to
  submitters and to NoH staff.

## 6. Physical and social

- **Checkpoint device inspection.** Documented at checkpoints,
  roadways, and in some urban areas. Forced unlock is likely where
  enforcement is active.
- **House-to-house searches.** Documented during specific periods.
- **Gendered household surveillance is extremely high.** Taliban
  edicts formalize restrictions on women's movement and contact.
  Household surveillance is compounded by state-level enforcement.
  Women submitters face the highest risk in the target population.
  ACSIP's panic button and no-persistent-state design reduce risk
  but do not eliminate it.
- **Language:** Dari and Pashto. Both RTL. See parent §3.4 for the
  Pashto coverage risk; a submitter who reads Pashto but not Dari
  may be unable to use the UI safely.

## 7. Deferrals to T1.10

The following claims need NoH field knowledge:

- Current state of ISP-level filtering per provider.
- Tor accessibility per region.
- Current checkpoint and device-inspection patterns.
- Risk to specific sub-populations (women, Hazara, religious
  minorities, LGBTQ+ individuals, former government employees).
- Legal warning language that NoH has used operationally.
- Whether Pashto is a launch requirement (tracked in HANDOFF §5).
- Whether in-country partners are implicated and need their own
  analysis.
