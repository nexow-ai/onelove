# 002: Sign-in and consents

2026-12-21. Phase 2 of the spec.

## Decisions

| Topic | Decision |
| --- | --- |
| Sign-in | Email code, Google and Apple. Email first; Google and Apple are merged once they have worked with real keys |
| Legal texts | Drafts in `backend/supabase/legal_drafts.sql`, approved by a lawyer before anyone real signs up |
| Age | A typed birthdate for now. A real age check is required before the beta |
| Language | English for now, translated before the beta. Every legal text already has a language |

## How it works

The server decides what someone still has to do (`private.onboarding_step`): birthdate, then terms and privacy
policy, then face and voice matching, then recording. Publishing a new version of a text asks everyone again.

- **Codes, never passwords.** The email holds a 6-digit code and no link. Supabase also accepts sign-ups with a
  password and keeps that password once the owner confirms the address, so a stranger could prepare an account
  with your address. A trigger forgets the password when an address is confirmed. `make test-sign-up` tries it.
- **Under 18:** the account is locked, and the birthdate is not kept. Trying another date changes nothing. The
  check uses Barcelona's date, so people turning 18 there aren't refused until the server's midnight.
- **Production has no texts until a migration publishes approved ones.** Until then nobody gets past the terms.
- **Google and Apple** use the phone's own sheet where there is one (Google on Android and iPhone, Apple on
  iPhone) and the provider's page in the browser otherwise. Each button appears only when its IDs are in the
  build's `env/*.json`; the server's go in `backend/supabase/.env` (see `.env.example`). Only the email address is
  asked for. Supabase's nonce check stays on for both. Google on iPhone also needs its reversed client ID as a
  URL scheme in `Info.plist`, added with the ID.
- **The web page only runs scripts from its own server** (`web/index.html`). The Google package otherwise loads
  Google's script for every visitor, though the web app signs in through a redirect and never uses it.

## Differences from the spec

- **`consents` is a log**, with `decided_at` and `language` added. The latest answer counts, and every row points
  to the exact text that was shown.
- **The privacy policy is acknowledged, not consented to.** It informs; it is stored next to the consents as
  proof that it was shown.
- **A profile's name and gender may be empty until it goes live.** People sign up before recording, and the
  video fills them in (Phase 4).

## Needed before real people sign up

- A real age check. Spain's regulators (CNMC, AEPD) say a typed birthdate is generally not enough when the terms
  require 18+. Micro and small companies are exempt from the EU guidelines; a lawyer should confirm that.
- Consent for gender and who someone wants to meet, which can reveal sexual orientation. Phase 4, where the app
  asks for them.
- A CAPTCHA. Supabase's API answers differently for addresses with and without an account when asked not to
  create one, and that can't be turned off. A CAPTCHA makes asking in bulk harder.
- An email provider. The built-in one sends 2 emails an hour.
- Apple's key for web and Android sign-in expires every 6 months and must be renewed.
- Phase 8: deleting an account also revokes Sign in with Apple, and locked under-18 accounts are removed.
- Translations to Spanish and Catalan.
