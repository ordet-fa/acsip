# Threat Model — Iran

**Status:** v0.1 (drafted; to be finalized at T1.10)
**Date:** 2026-12-06
**Parent:** `../threat-model.md` §8
**Confidence:** High on network and ISP patterns; medium on specific
2025–2026 event-level activity; T1.10 defers to NoH field knowledge.

## 1. Why Iran is in scope

NoH serves submitters inside Iran who face surveillance, political
violence, gender-based persecution, and statelessness risk. The
Iranian state's surveillance apparatus is mature, centralized, and
has been documented by outside researchers across multiple
administrations. Threat model assumes worst-case capability: nation-
state adversary with domestic infrastructure control.

## 2. Network topology and ISP landscape

**Centralized infrastructure.** Iran's network is centralized under
the National Information Network (NIN), with the Telecommunications
Infrastructure Company (TIC) owning most inter-provider transit.
Centralization enables systematic filtering and interception at a
small number of points.

**Deep packet inspection at scale.** DPI is deployed at the national
level and can be reconfigured for protocol-level blocking. SNI-based
filtering is documented as systematic. Encrypted Client Hello (ECH),
where available, evades SNI inspection — but browser support on
mobile is uneven and ECH depends on the CDN.

**TLS interception.** Iranian ISPs have historically served forged
certificates (publicly documented pattern; DigiNotar in 2011; ongoing
detections by certificate transparency monitors). HSTS preload is
mandatory for the intake server; the client MUST NOT be reachable
over HTTP.

**Mobile carriers.** MCI (Hamrah-e Aval) and Irancell are state-
influenced. SIM registration is tied to national ID. Carrier-level
DPI is common. Mobile numbers are effectively not anonymous — a
submitter's phone number is a strong correlator even when the payload
is encrypted.

**Internet shutdowns.** Documented national shutdowns during 2019
and 2022 unrest. Shutdowns are typically near-total mobile data, with
partial landline. ACSIP cannot function under total shutdown; this is
an accepted limitation and a trigger for NoH's operational response
(not a protocol concern).

## 3. Tor accessibility

**Blocked at network level.** Tor is systematically blocked. Bridges
(obfs4, Snowflake, meek) are required. Obtaining a bridge address
requires either a circumvention-tool bootstrapping channel or
out-of-band distribution — a nontrivial step for low-literacy users.

**Recommendation.** ACSIP does not require Tor. Submitters for whom
network-level correlation is a risk SHOULD use Tor with bridges,
distributed via NoH's community education channels. The specific
distribution method is a T1.10 / T7.6 operational question.

## 4. Legal framework

- **Computer Crimes Law (2009):** broad provisions on "crimes against
  public morality" and "state security" that have been used to
  prosecute online activity.
- **Foreign-agent and "enemy media" laws:** recent legislation that
  criminalizes contact with designated foreign organizations.
- **Apostasy and blasphemy law:** relevant for some submitter content
  (religious or gender-related testimonies).
- **Digital rights**: documented arrests of citizens for online
  speech.

Submitting may itself be criminalized for some submitters.
In-country legal warnings are mandatory (§3.3 of the parent doc);
the specific warning text is a T2.7 / T7.6 decision.

## 5. Adversary specifics

- **IRGC (Islamic Revolutionary Guard Corps) Intelligence
  Organization** and **MOIS (Ministry of Intelligence and Security)**
  are the primary state intelligence adversaries. Capabilities:
  network DPI, endpoint compromise (mobile implants), legal coercion
  of domestic persons, physical enforcement.
- **Domestic ISPs (MCI, Irancell, Shatel, etc.)** are compelled to
  provide intercept points and metadata on request. Assume the
  submitter's ISP is a cooperating party.
- **Basij and law-enforcement** operate checkpoints and conduct
  device inspections at protests and during travel.
- **State-aligned media and informants** operate in social networks;
  social-engineering against NoH staff is a real threat (see parent
  §3.4).

## 6. Physical and social

- **Checkpoint device inspection** is documented at protests and
  during heightened security. Forced unlock is possible. ACSIP
  cannot defend against this; see parent §6.
- **Gendered household surveillance** is heightened. Women and girls
  face device inspection by family members, coerced disclosure of
  contacts, and social consequences for contact with outside
  organizations. The panic button and no-persistent-state design are
  the relevant mitigations (T2.4).
- **Language:** Persian. RTL UI required.

## 7. Deferrals to T1.10

The following claims need NoH field knowledge to validate or refine:

- Currency of ISP-level filtering behavior (specific domains blocked
  as of 2026–2027).
- Current bridge distribution channels that remain reliable.
- Community-network patterns for out-of-band warnings.
- Legal warning language that NoH has used operationally.
- Whether any in-country partners are implicated in the threat model
  and need their own analysis.
