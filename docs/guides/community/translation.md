# Translation guidance

ACSIP's submitter-facing UI supports three locales at launch:
English (`en`), Persian (`fa`), and Dari (`prs`). Arabic (`ar`) is
deferred to 1.1.

This page is for community members who want to help translate, review,
or improve the UI strings.

## Current status

| Locale         | Status          | Native reviewer |
| -------------- | --------------- | --------------- |
| English (`en`) | Baseline        | —               |
| Persian (`fa`) | In progress     | Needed          |
| Dari (`prs`)   | In progress     | Needed          |
| Arabic (`ar`)  | Deferred to 1.1 | —               |

Safety-critical strings (panic button, submit confirmation,
error messages related to submission success or failure) require a
native-speaker review before they are used in production. A
mistranslation there can cause real harm.

## Where the strings live

All user-facing strings live in the client package:

```
packages/react-zero-knowledge-intake/src/locales/
├── en.json
├── fa.json
├── prs.json
└── ar.json   (stub, not loaded)
```

Strings are JSON key-value pairs. Keys are stable identifiers; values
are the user-facing text.

## How to contribute a translation

1. Open the English file first. Read every string in context.
2. Open the target language file. Translate each value.
3. Preserve the key exactly.
4. Do not translate:
   - Placeholders like `{count}` or `{name}` — keep them as-is.
   - Technical terms that are internationally used ("Tor", "PIN",
     "YubiKey", "WASM").
   - HTML tags if present (they are rare in this package).
5. Use the register you would use with someone you respect but do
   not know well — formal for Persian/Dari unless the string is
   deliberately informal.
6. Test the result in a running browser (see "Testing" below).

If you are not a native speaker, do not submit a translation.
Instead, review an existing translation.

## Safety-critical strings

These require extra care. A mistranslation here could cause real harm:

- The panic button label and tooltip.
- The "your submission was received" text (and any variant).
- Error messages that indicate submission failure.
- The first-run warning about what ACSIP does not do.
- Any text about how to reach local help or emergency services.

For each of these:

- Get a second native speaker to review.
- Explain the translation choice in the PR description.
- If you are not sure, mark the PR as "needs review" and wait.

## Testing

```bash
cd packages/react-zero-knowledge-intake
pnpm test
pnpm dev     # opens the demo page with a locale switcher
```

- Check the string renders without breaking the layout.
- For Persian and Dari, verify the RTL layout works (text aligns
  right, icons are mirrored where appropriate).
- For Persian and Dari, verify Persian digits render for numbers
  (e.g., `۱۲۳۴` not `1234`).

## Register and style

- **Persian (`fa`):** formal register (`شما`, not `تو`) except where
  the English is deliberately informal.
- **Dari (`prs`):** formal register, similar to `fa` but with Afghan
  vocabulary preferences. Note that `fa` and `prs` share most of the
  alphabet but differ in vocabulary, idiom, and sometimes number
  formatting.
- **English (`en`):** plain English. Short sentences. Active voice.
  No jargon.

## What not to do

- Do not machine-translate and submit without review. Machine
  translation may pass a syntax check and still say the wrong thing.
- Do not change the key structure. If a string needs splitting,
  open a PR against the English file first.
- Do not translate numbers in contexts where the number is a
  technical value (e.g., "TLS 1.3" stays "TLS 1.3", not "TLS ۱.۳").
- Do not add new strings. If a string is missing, open an issue.

## Review process

1. Open a PR with the translation.
2. A native-speaker maintainer reviews.
3. A second native speaker signs off on safety-critical strings.
4. Merged to `main`; included in the next release.

Review SLA is 5 business days per CONTRIBUTING.

## Acknowledgments

Translators are credited in the package's `CONTRIBUTORS.md` (with
permission) and in the release notes. If you prefer to remain
anonymous, we will not credit you — just say so in the PR.

## Questions

Open a discussion in the repository or reach out through the
community channel. Do not post operational details in public.
