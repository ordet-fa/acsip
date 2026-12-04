# ADR-0017: CSP and SRI strategy

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High

## Context

Client-side crypto is only as trustworthy as the JavaScript that runs
it. A single successful XSS or script-injection could exfiltrate keys,
intercept plaintext before encryption, or substitute a malicious
encryption routine.

Defenses: Content Security Policy (CSP) restricting what can execute,
and Subresource Integrity (SRI) ensuring external resources have not
been modified.

Options:

1. **Default CSP (browser defaults).** Insufficient — inline scripts
   and CDN-loaded code are allowed by default.
2. **Permissive CSP with `unsafe-inline` and `unsafe-eval`.**
   Rejected — defeats the purpose.
3. **Strict CSP + SRI + no third-party resources.** Adopted.

## Decision

Adopt option 3.

**CSP (served as response header, not meta tag):**

```
default-src 'self';
script-src 'self' 'sha256-<hash-of-each-bundle>';
style-src 'self' 'sha256-<hash-of-inline-styles>';
img-src 'self' data: blob:;
font-src 'self';
media-src 'self' blob:;
connect-src 'self';
frame-ancestors 'none';
form-action 'self';
base-uri 'none';
object-src 'none';
require-trusted-types-for 'script';
upgrade-insecure-requests;
```

- `script-src 'self'` with per-bundle SHA-256 hashes; no `unsafe-inline`,
  no `unsafe-eval`.
- `connect-src 'self'` — no third-party APIs.
- `frame-ancestors 'none'` — no embedding.
- `require-trusted-types-for 'script'` — DOM sink enforcement.

**SRI (on external resources):**

- All `<script>`, `<link rel="stylesheet">`, and `<link rel="preload">`
  have `integrity="sha384-..."`.
- Since we serve everything from `'self'`, SRI is defense in depth
  against origin compromise / CDN compromise.
- Hashes are generated at build time from the emitted bundles.

**Trusted Types:**

- `require-trusted-types-for 'script'` enabled in staging and
  production.
- A minimal Trusted Types policy allows only the SDK-generated bundle
  URLs; all `innerHTML`/`document.write` paths are eliminated.

**Third-party resources:**

- None. No Google Fonts, no analytics, no CDN, no third-party JS. Fonts
  are self-hosted (ADR-0015). All JS is bundled into the same origin.

**Reporting:**

- `report-uri` to an intake endpoint (self-hosted, no third party).
- CSP violations logged with only URL and directive (no header values
  per ADR-0005).
- Report-only mode in staging for 2 weeks before enforcement.

**CI enforcement:**

- `csp-builder` (a small CI step) verifies that every inline script and
  style has a corresponding hash in the emitted CSP.
- Playwright test that loads the page and fails on any CSP violation
  reported to the console.

## Consequences

**Positive:**

- No XSS can execute. Inline injection is blocked by hash requirements.
- No third-party dependency can substitute code at runtime.
- Trusted Types prevent the most common DOM XSS patterns.
- Report-only staging allows catching regressions before enforcement.

**Negative:**

- No third-party scripts possible (limits future integrations; e.g.,
  cannot add Google Analytics — which we do not want anyway).
- Build process must emit hashes; adds complexity to `pnpm build`.
- CSP hash drift on any bundle change requires regeneration; CI catches
  this but it is a step that can be forgotten locally.
- Requires modern browser (Trusted Types is Chromium-only; Firefox
  ignores, which is acceptable).

**Neutral:**

- Fonts are larger when self-hosted; acceptable for the privacy gain.

## Alternatives considered

- **Nonce-based CSP:** requires a per-request server render; not
  compatible with static frontend deployment. Rejected.
- **No CSP:** rejected.
- **Google Fonts:** rejected — third-party requests leak referrer and
  IP to Google.

## Review triggers

- Any change in the client build pipeline.
- Any request to add a third-party script.
- Any browser CSP specification change.
