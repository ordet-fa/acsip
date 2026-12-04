# Threat Model — Iran

**Status:** v0.1 (to be finalized at T1.10)
**Parent:** `threat-model.md`
**Last reviewed:** 2026-12-02
**Reviewer:** Developer team (NoH review pending)

## 1. Context

The Islamic Republic of Iran operates one of the most extensive
internet censorship and surveillance regimes in the world. The
regime's interest in ACSIP submitters is not abstract: journalists,
women's rights activists, ethnic and religious minorities, LGBTQ+
individuals, labor organizers, and family members of dissidents are
routinely targeted.

## 2. Network-layer threats

### 2.1 Filtering and blocking

- **Deep Packet Inspection (DPI)** is deployed at national scale.
  HTTPS to unblocked domains is generally allowed; SNI to blocked
  domains is dropped or reset.
- **Domain filtering** at the DNS and SNI levels. Domains can be
  blocked within hours of being reported by the state.
- **Protocol-specific blocking:** Tor, most VPN protocols, WireGuard
  in its default form, and many circumvention tools are blocked or
  actively probed.
- **Application blocking:** Telegram, WhatsApp (intermittent),
  Instagram, Facebook, Twitter/X, and many others are filtered.
  Domestic replacements (Eitaa, Rubika, Soroush, Bale) are state-
  monitored by design.

### 2.2 Interception

- **TLS interception** has been observed at some ISPs, using forged
  certificates. Browsers reject these by default; HSTS with preload
  is a partial mitigation.
- **BGP hijacking** of specific ranges has been observed during
  politically sensitive periods.
- **DNS manipulation** at national resolvers is common; private DNS
  is itself filtered in some networks.

### 2.3 Mobile networks

- **SIM registration** requires biometric verification, tying every
  SIM to a national ID. Anonymity at the SIM level is not possible
  in Iran.
- **Mobile ISPs** (MCI, Irancell, Rightel) are closely monitored;
  Irancell has IRGC-linked ownership.
- **Mobile network metadata** (cell tower location, call records)
  is retained and accessible to security services.

### 2.4 Shutdowns

- Nationwide shutdowns occurred during the 2019 protests and 2022
  Mahsa Amini protests. Shutdowns are total (all networks) or
  selective (mobile data only, or specific regions).
- During shutdowns, only the National Information Network (NIN /
  "SHOMA") remains reachable. NIN sites are not accessible from
  outside Iran.

### 2.5 Implications for ACSIP

- The intake site MUST be reachable over HTTPS on a domain that
  does not itself signal "whistleblowing" (SNI filter risk, and
  device-history risk).
- The intake site SHOULD be reachable without Tor, but submitters
  SHOULD be advised to use Tor for high-risk submissions.
- During a shutdown, the site is unreachable from inside Iran. NoH
  must operate on the assumption that submissions stop during
  shutdowns.

## 3. Device-level threats

- **Physical device seizure** at borders, checkpoints, or during
  home raids. Devices are examined for communication apps, VPNs,
  and incriminating content.
- **Shared family devices** are common, especially among low-income
  and rural populations.
- **Compromised devices** via state-linked mobile apps (the
  "Domestic Apps" ecosystem is required for banking, etc.) and
  occasional spyware campaigns (e.g., FinFisher / FinSpy has been
  documented against Iranian activists).
- **Border control searches** of phones for outgoing Iranians
  and returning diaspora.

### Implications for ACSIP

- The panic button is a first-class feature, not a nicety.
- No local storage of any kind (ADR-0010).
- Community guidance MUST include: use a device you can wipe,
  use incognito, close the browser immediately after submission.

## 4. Legal and coercive threats

- **Computer Crimes Law (2009)** criminalizes a broad range of
  online activity. Broadly worded provisions include "spreading
  corruption" and "acting against national security."
- **Cyber Police (FATA)** and the IRGC's Cyber Command conduct
  investigations, often with broad latitude.
- **Family members as leverage.** A submitter's family in Iran may
  be pressured if the submitter is identified abroad. This is a
  documented pattern.
- **Forced confessions** and televised "confessions" of detained
  activists have been used as deterrence.
- **Exit bans** prevent journalists, activists, and academics from
  leaving; submissions made from inside Iran may be tied to an
  individual who is later detained.

### Implications for ACSIP

- NoH should assume that any submission could be linked by the
  state to an individual through non-ACSIP means (physical
  observation, family pressure, later investigation). ACSIP removes
  the digital signature; it does not remove the operational risk.
- The threat model for NoH's own operators includes Iran-linked
  pressure on family members living in Iran.

## 5. Social threats

- **Stigma** of visiting reporting sites; family members may see
  the URL in browser history.
- **Censorship circumvention** (VPNs, Tor) is itself criminalized;
  even a submitter who uses Tor risks prosecution for "using
  illegal circumvention tools."
- **Low literacy and language barriers** among the target
  population, especially rural and elderly.

### Implications for ACSIP

- Domain disguise: the site should be plausible as something else.
- No prominent "whistleblower" branding on the entry page.
- RTL, Vazirmatn, Persian digit formatting (ADR-0015).
- Community guidance must include realistic risk framing, not
  false confidence.

## 6. Adversary capability assessment

| Capability               | Present          | Notes                                                    |
| ------------------------ | ---------------- | -------------------------------------------------------- |
| DPI at national scale    | Yes              | Ongoing; updated periodically                            |
| SNI filtering            | Yes              | Adaptive                                                 |
| TLS interception         | Yes, selectively | Forged certs observed                                    |
| Tor blocking             | Yes              | Bridges needed; obfs4/meek/snowflake work intermittently |
| VPN blocking             | Yes              | Protocol fingerprinting                                  |
| DNS manipulation         | Yes              | National resolvers                                       |
| Physical surveillance    | Yes              | Disproportionate against activists                       |
| Device seizure at border | Yes              | Documented                                               |
| Spyware campaigns        | Yes              | Targeted                                                 |
| Family pressure          | Yes              | Documented pattern                                       |
| Exit bans                | Yes              | Journalists, activists                                   |

## 7. Mitigations applied by ACSIP

1. **No SNI-based detection trigger** — domain disguise (operational,
   not protocol).
2. **No plaintext on the wire** — application-layer crypto on top of
   TLS 1.3.
3. **No server-side identifiers** — seizure of the intake server
   yields nothing (ADR-0004, ADR-0005).
4. **No local state on the submitter device** — panic button clears,
   nothing persists (ADR-0010).
5. **No PII in the payload if the submitter chooses not to include
   it** — the scrubber removes image metadata (T2.3); the UI must
   warn against typing their own name/phone.
6. **Air-gapped review** — the operator's decryption is physically
   isolated (ADR-0006).

## 8. What is not mitigated by ACSIP alone

1. A submitter under active physical surveillance.
2. A submitter whose device is already compromised.
3. A submitter identified through a later investigation that is
   unrelated to their submission.
4. Family pressure applied to a submitter or to an operator.
5. Compelled decryption of the operator's YubiKey.

These are operationally real risks. NoH's community guidance MUST
address them honestly, not present ACSIP as a complete defense.

## 9. Open questions for NoH review (T1.10)

- Which regions and populations are highest priority for NoH?
- Is the operational need concentrated in Persian (inside Iran),
  Dari (Afghanistan), or both?
- Are there specific state campaigns against NoH submitters that
  should update this threat model?
- What does NoH do when a submitter reports a security incident
  that may indicate a mitigation failed?
- Does NoH have a legal team that can advise submitters who are
  later detained?

These questions shape the final v1.0 threat model at T1.10.
