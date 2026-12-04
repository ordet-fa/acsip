# Public Vulnerability Disclosure

**Audience:** Maintainer
**Source:** T7.5, ADR-0008 control #8, `bounty-plan.md`
**Purpose:** Coordinate public disclosure of a security finding.

## 1. Scope

This runbook covers:

- Coordinated disclosure of a bug found by an external researcher.
- Public disclosure of an internally-discovered bug.
- Public disclosure of an incident from
  `incident-response.md`.

The bug bounty plan (`bounty-plan.md`) is separate — it defines
payouts and scope. This runbook defines the **disclosure process**.

## 2. Timeline

Standard:

- **Day 0:** Report received / incident detected.
- **Day 0–2:** Acknowledgment to the reporter (external) or internal
  notification.
- **Day 2–7:** Triage.
- **Day 7–90:** Fix development, test, deploy.
- **Day 90:** Public disclosure (coordinated with the reporter).

Extended:

- **Up to Day 180** if the fix requires a coordinated re-release
  across all three modules and the release must be co-timed with
  outreach to operators.

Accelerated:

- **Immediate** if the bug is being exploited in the wild. Fix
  first, disclose the same day.

## 3. Steps for an external report

### 3.1 Receive

Reports arrive at `security@noh` (PGP). See `SECURITY.md`.

### 3.2 Acknowledge

Within 48 hours:

- Thank the reporter.
- Confirm scope (in scope per `bounty-plan.md` §2).
- Assign a `CVE`-style internal tracking ID (`ACSIP-YYYY-NNN`).
- Give an expected timeline for triage.

### 3.3 Triage

Within 5 business days:

- Reproduce the bug.
- Classify severity (critical / high / medium / low per
  `bounty-plan.md` §3).
- Decide if intake must be disabled (per
  `incident-response.md` §9.1).
- Notify NoH ops lead of any operational impact.

### 3.4 Fix

- Implement fix on a private branch.
- Coordinate with reporter: they may want to review the fix, or
  contribute it directly.
- Run red-team checklist (`red-team-checklist.md`) on the fix
  branch, not just the release branch.
- Update the tests to cover the bug.
- Update `HANDOFF.md` deviations if the fix changes behavior.

### 3.5 Deploy

- Deploy fix to production per `T5.6`.
- Confirm with intake operators that fix is live.

### 3.6 Disclose

When the fix is deployed (or 90 days after report, whichever is
first, unless extended by mutual agreement):

1. Create a GitHub Security Advisory in the NoH org.
2. Assign a CVE via GitHub's CNA (free for public repos).
3. Publish a blog post or entry in `docs/spec/security-advisories.md`.
4. Thank the reporter by name (with their permission).
5. Provide enough detail for other implementers to update.

## 4. Steps for an internally-discovered bug

Same as §3, except:

- No reporter to acknowledge.
- Assign a reporter-internally: the person who found it is credited
  if they wish.
- Triage is still 5 business days. Discipline matters for
  internally-found bugs — the temptation to fix quietly is real,
  and quiet fixes erode trust.

## 5. Steps for an incident

Incidents from `incident-response.md` may require public disclosure
if:

- Submitters could be affected (e.g., key compromise).
- The breach is likely to become public through other channels
  (e.g., the hosting provider).
- NoH's integrity is best served by proactive disclosure.

In these cases:

1. Follow `incident-response.md` for containment first.
2. Draft a disclosure statement with NoH ops lead.
3. Include: what happened, what was affected, what was done, what
   submitters should do.
4. Publish at the same time as the coordinated notification to
   affected submitters.
5. Do **not** reveal submitter identities or submission contents.

## 6. Coordination with other implementers

ACSIP is modular. Other organizations may run their own intake
servers or CLIs. When a bug is disclosed:

1. Notify known adopters (private mailing list) at least 30 days
   before public disclosure.
2. Provide a patch and upgrade instructions.
3. In the public disclosure, include a "what to do if you run
   ACSIP" section.

## 7. What never goes in a public disclosure

- Submitter identities.
- Submitter submission contents.
- Operator identities (use role descriptions).
- Hosting details (server IPs, cloud provider names) — say
  "the intake server" not "our Linode instance."
- Exploit code that is trivially weaponizable against an unpatched
  deployment. Provide enough to verify a fix, not enough to exploit
  at scale.
- Speculation about attackers.

## 8. What always goes in a public disclosure

- Timeline (dates).
- Affected versions.
- Severity (CVSS score + description).
- Root cause (in general terms).
- Fix (in general terms).
- Recommended actions for operators.
- Credit to the reporter (with permission).
- Link to the fixed release.

## 9. Template

```
# ACSIP-YYYY-NNN

## Summary

<One paragraph: what was affected, what the impact was, when
disclosed.>

## Severity

CVSS 3.1: X.X (<vector>)
Classification: critical | high | medium | low
Rationale: <why this severity for the ACSIP threat model>

## Affected versions

- react-zero-knowledge-intake: >= vX.Y.Z, < vX.Y.Z+1
- stateless-intake-fastapi: >= vX.Y.Z, < vX.Y.Z+1
- airgap-review-cli: >= vX.Y.Z, < vX.Y.Z+1

## Timeline

- YYYY-MM-DD: Report received
- YYYY-MM-DD: Triage complete
- YYYY-MM-DD: Fix deployed
- YYYY-MM-DD: Public disclosure

## Description

<What the bug is, in enough detail that another implementer can
confirm they are affected and fix it.>

## Mitigation

<What operators should do right now.>

## Fix

<Which release contains the fix.>

## Credit

<Reporter name/handle, with permission.>

## References

- CVE: <CVE-YYYY-NNNNN>
- Fixed release: <link>
- Advisory: <link>
```

## 10. Post-disclosure

1. Update `bounty-plan.md` scope if the bug reveals a gap.
2. Update `audit-prep.md` if the bug would have been found by an
   audit, or if it reveals a control gap.
3. Update `red-team-checklist.md` so future reviews cover the bug
   class.
4. Add to `docs/spec/security-advisories.md` as a historical
   record.
5. In the next `HANDOFF.md` session log, note the advisory and any
   process changes.
