# Red-Team Checklist

**Audience:** A maintainer not on the release branch
**Source:** T6.6, ADR-0008 control #5
**Purpose:** Before every release, a maintainer not involved in the
release performs a scripted adversarial review. This is not a
penetration test; it is a structured self-critique.

## 0. Rules

- **The reviewer must not be on the release branch.** If the team is
  too small, recruit a friendly external reviewer for the day.
- **Every "No" is a finding.** Document it with severity and
  reproducibility.
- **Findings are not opinions.** "I don't like the naming" is not a
  finding. "If `X-Forwarded-For` is present, the app logs it" is.
- **Time box: 6 hours.** If you cannot finish, schedule a second
  session; do not cut corners.

## 1. Crypto correctness

- [ ] Run `scripts/verify-kats.py` — passes.
- [ ] Run KAT tests in the client — passes.
- [ ] Run KAT tests in the CLI — passes.
- [ ] Compare the KATs across all three implementations; if any KAT
      bytes differ, that is a finding.
- [ ] Inspect `src/crypto/hybrid.ts` — verifies:
  - [ ] `K_sym` is freshly random per submission.
  - [ ] Nonce is freshly random per submission.
  - [ ] `K_sym` is zeroized after assembly.
  - [ ] `K_pub` is verified against the embedded trust anchor
        before use.
- [ ] Inspect `crates/airgap-core/src/decrypt.rs` — verifies:
  - [ ] `K_sym` is wrapped in `Zeroizing` immediately after unseal.
  - [ ] Every early-return path zeroizes.
  - [ ] `PlaintextLengthMismatch` is enforced.

## 2. Metadata leakage (client)

- [ ] Submit a JPEG with GPS EXIF via the client; parse the output
      envelope payload; confirm no EXIF, XMP, IPTC, GPS.
- [ ] Open browser DevTools; verify no writes to `localStorage`,
      `sessionStorage`, cookies, IndexedDB, Cache API.
- [ ] Verify `window.performance` entries do not contain URLs with
      query strings (would leak search terms).
- [ ] Verify panic button: click it, confirm keys are zeroized
      (via DevTools breakpoint), history is replaced, navigation
      happens.

## 3. Server header hygiene

- [ ] Send a request with `X-Forwarded-For: 1.2.3.4`,
      `User-Agent: <marker>`, `Referer: <marker>`,
      `Authorization: Bearer <marker>`, `X-Forwarded-Proto: https`.
- [ ] In the handler, verify none of these appear in scope.
- [ ] In the log output, verify none of these appear.
- [ ] Send a request with a query string (`?q=<marker>`); verify
      the query string is not in any log line.

## 4. Server `/tmp` hygiene

- [ ] Start a `watch` on `/tmp` and `/var/tmp` (`ls -la` every
      second).
- [ ] Submit 10 envelopes of varying sizes (1 B, 1 KB, 1 MB,
      10 MB).
- [ ] Verify no new files appeared in `/tmp` or `/var/tmp`.
- [ ] Verify the intake server's `df -h /tmp` is unchanged.

## 5. Server log PII

- [ ] Craft a submission containing a synthetic phone number
      (`09120000000`), a synthetic address (`123 Fake St`), and a
      synthetic Persian name (`نام ساختگی`).
- [ ] Submit.
- [ ] Grep all log output for each marker. Zero hits.
- [ ] Submit an envelope that fails validation. Grep for the same
      markers. Zero hits.

## 6. Rate-limit bypass

- [ ] Send 100 requests in 10 seconds. Verify 61+ get 429.
- [ ] Send 100 requests with varying `X-Forwarded-For` values.
      Verify the limit is still process-global (no per-IP
      bucketing).
- [ ] Wait 60 seconds. Verify bucket refills.
- [ ] Send an oversize request (`Content-Length > MAX_PAYLOAD`).
      Verify 413 before rate limit fires.

## 7. Panic button

- [ ] Submit a payload in the browser.
- [ ] During the "submitting" state, click panic.
- [ ] Verify: no submission lands at the intake server; keys
      zeroized; history replaced; navigation happens.
- [ ] Repeat under the four supported browsers (Chromium, Firefox,
      Safari, Mobile Safari).

## 8. YubiKey error paths

- [ ] Insert YubiKey, enter wrong PIN 3 times. Verify CLI returns
      `DecryptError` and does not hang.
- [ ] Enter correct PIN on the 4th attempt. Verify CLI returns
      `PIN locked` and refuses to retry.
- [ ] Reset PIN via `ykman` (test only). Verify CLI works again.
- [ ] Remove YubiKey mid-decrypt. Verify CLI returns a typed error
      and zeroizes partial state.

## 9. Air-gap runbook friction

- [ ] Read `airgap-workstation.md` cold. Note every step where you
      had to guess.
- [ ] Read `operator-workflow.md` cold. Note every step where you
      had to guess.
- [ ] Compare against the most recent drill report
      (`airgap-drill-report.md`).
- [ ] Any step that requires prior knowledge not in the runbook is
      a finding.

## 10. Infrastructure defaults

- [ ] Run `conftest test` on the example deployments. Passes.
- [ ] Run `trivy config` on the example deployments. Zero
      HIGH/CRITICAL.
- [ ] Inspect `docker-compose.yml` (production example): no
      `privileged: true`, no root user, no unnecessary ports.
- [ ] Inspect `Caddyfile`: HSTS, CSP, no `unsafe-inline` in
      `script-src`.
- [ ] Inspect `s3.json` if applicable — anonymous read only on
      `products` (not `receipts`).

## 11. Supply chain

- [ ] Run `cargo tree -p airgap-core` — no UI or network crates.
- [ ] Run `pnpm audit --prod` — no high/critical vulnerabilities
      without an ADR justification.
- [ ] Run `pip-audit` — same.
- [ ] Run `gitleaks detect --no-git` — no secrets in repo.
- [ ] Verify the release artifact signatures match the source
      (per `verify-release.md`).

## 12. Documentation

- [ ] Verify `HANDOFF.md` §4 deviations table is current.
- [ ] Verify `audit-prep.md` §5 (test coverage numbers) matches
      current coverage report.
- [ ] Verify `README.md` "Not audited" banner is present.
- [ ] Verify `SECURITY.md` PGP key is current.

## 13. Findings template

For each finding:

```
Finding: <short title>
Severity: critical | high | medium | low
Category: crypto | metadata | headers | /tmp | logs | rate-limit |
          panic | yubikey | runbook | infra | supply-chain | docs
Reproducibility: <steps>
Evidence: <output, log snippet>
Recommended fix: <one line>
Accepted / declined: <decision>
Rationale: <if declined>
```

High and critical findings block release until fixed. Medium findings
either fixed or documented in the release notes. Low findings go to
the post-release backlog.

## 14. Sign-off

At the end of the review:

```
Red-team review completed: YYYY-MM-DD
Reviewer: <initials, not full name>
Release: v1.0.0-rc1
Findings: N critical, N high, N medium, N low
Release blocked by: <list of critical/high>
Sign-off: <reviewer initials>
Reviewed by lead maintainer: <initials>
```
