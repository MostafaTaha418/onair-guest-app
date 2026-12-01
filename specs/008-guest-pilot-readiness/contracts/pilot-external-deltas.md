# External Deltas for the Pilot (outside this repository)

AGENTS.md: no migrations, SQL or server work in the guest repo. The items below are owned by
`onair-backend`, the website/Cloudflare owner or the store-account owners. Each one is needed before
the **Production pilot build goes to invited guests** (FR-033a). In-repo G6 work does not wait on them.
The security review (`docs/security/g6-review.md`) marks dependent rows `blocked` with the P-number.

| # | Owner | Delta | Needed by |
|---|---|---|---|
| **P1** | Backend owner | **Production Supabase project** with every migration from G0–G5 + S005 applied (including the 003–007 deltas S1–S8, A1–A9, U1–U10, V1–V4 already listed in those specs), RLS on, `app_config` filled (support, legal URLs, upload limits, `english_enabled`, minimum version) | Production build at all |
| **P2** | Backend owner | `onair-api` Worker production routes and secrets (Kashier live, WhatsApp Cloud API production template, App Check enforcement against the production Firebase projects, Resend) | Sign-in, OTP, payment |
| **P3** | Backend owner | **Reviewer account** on Production: email + password, profile `active` with phone pre-confirmed server-side, no real data, and **payment start refused** for that account (server-side, for example `guest_quote_booking`/`guest_start_booking` returning a refusal code the app already maps). The password is rotated per review cycle and the account can be suspended | Store review (FR-031) |
| **P4** | Backend owner | Staging seed for the new isolation suites: guests A and B (`STAGING_TEST_PHONE_A/B`) each with a payment, a review, a favorite and a notification, plus guest C left `incomplete` | US1 isolation tests on staging |
| **P5** | Website / Cloudflare owner | Publish `/.well-known/assetlinks.json` and `/.well-known/apple-app-site-association` on `on-air.website` exactly as in [app-links.md](app-links.md), with Play app-signing + upload SHA-256 values and the Apple Team ID | Verified payment-return links |
| **P6** | Backend owner | Kashier **live** return URL set to `https://on-air.website/payment/return` | Real payments |
| **P7** | Store-account owner | Play Console app `com.onair.guest` with the closed-testing track `pilot` and a service account. App Store Connect app, distribution certificate, profile, API key and the TestFlight external group `pilot`. Data safety and App Privacy answers entered from `docs/release/` | Distribution |
| **P8** | Project owner / legal | Privacy policy text (ar + en) hosted at the URLs in `app_config.legal.privacy_url_*`, matching `docs/release/data-inventory.md` (Meta/WhatsApp phone use, hashed device ID, crash data with opt-out, no location, no ad tracking) and the retention text still open in Guest Plan §19 item 7 | Store submission (FR-030) |

When an item lands, record the date and the evidence in the review doc, then rerun the dependent
quickstart section.

## Server parts missing on Staging (checked 2026-12-01)

Every server function and route the app calls was compared with Staging. These do not work yet, and P1
needs them too:

| Missing | Guest feature | Spec delta |
|---|---|---|
| `guest_preview_cancellation`, `guest_cancel_booking` | Cancellation and refund | 004 |
| `guest_start_cash_confirmation`, `guest_confirm_cash_payment` | Cash payment | 004 |
| `guest_get_damage_claim`, `guest_respond_damage_claim` | Damage claim | 004 |
| `guest_respond_replacement_offer` | Replacement offer | 004 |
| `common_request_account_deletion`, `common_confirm_account_deletion` | Account deletion | 006 U5 |
| `common_update_profile` accepting either parameter alone (Staging requires name and language together) | Change name, language of emails and push | 006 U7 |
| `POST /v1/account/password` (404) | Change password | 006 U8 |
