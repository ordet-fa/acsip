# Submitter guide — how to send information safely

This guide is for anyone considering submitting information through
an ACSIP-enabled site. It is written in plain language.

If you are not sure whether to submit, read the section
["Should I submit?"](#should-i-submit) first.

## What ACSIP does

When you submit through an ACSIP site:

1. **Your browser encrypts the submission before it leaves your
   device.** The server never sees the plaintext.
2. **Photo metadata is stripped.** The location, device model, and
   timestamp are removed from images before encryption.
3. **The site does not know who you are.** There are no accounts,
   no emails, no phone numbers, no cookies. The site cannot link two
   submissions to the same person.
4. **Only the intended recipient can read the submission.**
   Decryption happens on an offline computer that is not connected
   to the internet.

## What ACSIP does not do

ACSIP is one tool. It is not a shield.

- **It does not protect you if your phone or computer is
  compromised.** If someone has installed spyware, or has physical
  access to your device, they can see what you do.
- **It does not hide that you visited the site.** Your internet
  provider may see that you connected to a website, even if they
  cannot read what you sent.
- **It does not stop a shared device from being inspected.** If
  someone else uses the same phone or computer, they can see your
  browser history.
- **It does not tell you whether your submission was received.**
  There is no confirmation, no reply, no status check. This is
  by design — a reply channel would be a way to identify you.

## Should I submit?

Ask yourself:

- **Can someone get physical access to my device?** If yes, do not
  submit from that device. Use a device you can wipe, or a trusted
  community access point.
- **Is my network monitored?** If you are in a country where internet
  is filtered or monitored, consider using Tor Browser. It is slower
  but adds a layer of privacy.
- **Am I including information that identifies me?** Names, phone
  numbers, addresses, specific dates, specific locations — any of
  these can identify you. If you include them, the recipient will
  see them. If you are not sure, redact them from what you send and
  share them separately through a safer channel.
- **Is submitting safe for me right now?** ACSIP cannot answer this.
  If you are in physical danger, contact local emergency services or
  a trusted organization first.

## Before you submit

1. **Use a private browsing window.** In Chrome, Firefox, or Safari,
   open a new Incognito/Private window. This limits what is saved to
   your device after you close the window.
2. **Close other tabs.** Especially any tab where you are logged in
   to social media, email, or a work account.
3. **Check your device.** Do not use a device you think is
   compromised, and do not use a shared device if you can avoid it.
4. **Have the information ready.** Know what you are going to say
   or send before you open the site.

## While you submit

1. **Only include what is necessary.** You do not need to identify
   yourself to send information. If you do not want to be identified,
   do not include identifying details.
2. **Redact before you write.** If you must mention a person, a place,
   or a date, consider how specific you need to be. "A person in
   Tehran in March" identifies nobody. "My cousin Ali at 14 Valiasr
   St. on March 3rd" identifies everyone.
3. **Watch the panic button.** Every ACSIP site has a visible
   "Exit" button. If you feel unsafe at any moment, tap it. It will
   clear the site from your browser history and navigate you to a
   neutral page.

## After you submit

1. **Close the browser window.** Do not just close the tab — close
   the whole window.
2. **Clear your browser history.** If you did not use private
   browsing, clear the history for the site. (This is less important
   in private mode, which discards the history when the window
   closes.)
3. **Do not tell anyone about the submission** unless they are part
   of the safety plan you already trust.
4. **Assume you will not hear back.** ACSIP is one-way. If the
   organization needs to reach you, they will use a channel you
   already agreed to before submitting — not the ACSIP site.

## If something goes wrong

If you suspect your device is being watched, if someone asks what
you were doing on your phone, or if you feel unsafe after
submitting:

- **Stop using the device for anything sensitive.** Power it off if
  you can.
- **Contact a trusted organization** — one you already trust, not
  one you found online while searching for help.
- **Do not post about it publicly.**
- **Do not return to the same ACSIP site from the same device**
  until you understand what happened.

## A note on language

This guide is available in English. Persian and Dari versions are
in progress (see [translation](translation.md)). If you are
comfortable in one of those languages and would like to help
translate, please reach out through the community channel.

## More information

- [Staying safe online](staying-safe-online.md) — general digital
  safety
- [Threat model](../../spec/threat-model.md) — the technical detail,
  for readers who want it
- [ACSIP v1.0 specification](../../spec/acsip-v1.md) — the protocol,
  for readers who want the full technical account
