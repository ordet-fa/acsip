# ADR-0010: Client key material handling

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High

## Context

The browser is a hostile environment. XSS, malicious extensions, and
memory inspection are all possible. The client generates sensitive
key material (ephemeral X25519, symmetric `K_sym`) that must:

- Not persist beyond the submission.
- Not be recoverable from disk or browser storage.
- Be zeroized as soon as it is no longer needed.
- Not be shared across submissions.

Options:

1. **`localStorage`/`sessionStorage` for recovery.** Rejected. Any
   persistence is a leak vector. Compromised extensions read storage.
2. **IndexedDB for resilience to tab close.** Rejected. Same.
3. **In-memory only, ephemeral per submission, zeroized after use.**
   Adopted.

## Decision

Adopt option 3.

**Key generation:**

- `K_sym` is 32 bytes from `crypto.getRandomValues`.
- Ephemeral X25519 scalar is 32 bytes from `crypto.getRandomValues`.
- All randomness comes from the browser CSPRNG, never from `Math.random`.

**Key lifecycle:**

- `K_sym` and `esk` are held in `Uint8Array` in the hook's local scope.
- On upload completion (or failure), the buffers are overwritten with
  zeros using `sodium.memzero` (via `libsodium-wrappers`).
- The zeroization happens in a `try/finally` block so a thrown error
  does not skip it.

**Storage:**

- No `localStorage`, `sessionStorage`, `IndexedDB`, or cookies contain
  any key material.
- No `caches` API use.
- No `postMessage` cross-window key passing.

**Panic button:**

- `<PanicButton/>` triggers `useSessionPurge()`, which:
  1. Zeroes any in-memory key material known to the package.
  2. Calls `window.location.replace("https://neutral.example")` with
     `window.history.replaceState` to erase the intake URL from
     history.
  3. Drops the current tab's references to encrypted payloads.
- Cannot clear browser caches controlled by the browser itself; the
  package cannot delete `sessionStorage` set by other code. Documented
  limitation.

**Tab close / navigation:**

- `beforeunload` and `pagehide` handlers zero any remaining key material
  best-effort. Not guaranteed by browsers; zeroization is a best-effort
  in JavaScript.
- The intake form does not attempt to preserve state across navigation.

**No recovery:**

- There is no identity, no account, no recovery key. If the browser
  closes mid-submission, the submission is gone.
- This is intentional. Any recovery mechanism introduces persistent
  state, which is the thing we are preventing.

## Consequences

**Positive:**

- No key material survives the submission.
- XSS can still exfiltrate keys during the submission window, but
  cannot read them after.
- The panic button exits cleanly with no residual state.

**Negative:**

- Users who close the tab mid-submission lose the submission. This is
  a usability cost for a security gain.
- JavaScript cannot guarantee zeroization (the GC may copy buffers).
  We do the best we can; we do not claim hard guarantees.
- Users may expect "resume submission" — we cannot offer it.

**Neutral:**

- The hooks are small surface area, easier to audit.

## Alternatives considered

- **Session storage for resilience:** rejected.
- **Service worker for retry:** rejected — service workers persist.
- **WebCrypto `extractable: false` keys:** limited; X25519 keys can be
  nonextractable but the client only needs the public key. Considered
  for the ephemeral key but does not solve zeroization; abandoned.

## Review trigger

- Browser API changes affecting `crypto.getRandomValues`,
  `libsodium-wrappers`, or page-lifecycle events.
- Any feature request that requires persistence (rejected by default).
