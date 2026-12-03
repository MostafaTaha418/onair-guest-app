# Feature Specification: Legal consent line on sign-in and sign-up

**Feature Branch**: `feature/009-auth-legal-consent`
**Status**: Implementation (small, single-screen-family change requested by the product owner on 2026-12-03)

## Request

At the very bottom of the sign-in page and the create-account page, a small line of text:

- Arabic: «بتسجيلك في التطبيق أنت توافق على الشروط والأحكام وسياسة الخصوصية»
- English: «By signing up, you agree to the Terms and Conditions and the Privacy Policy»

«الشروط والأحكام» and «سياسة الخصوصية» are blue links. Tapping one opens the web page:

| Link | Arabic app | English app |
|---|---|---|
| Terms | `https://on-air.website/terms/` | `https://on-air.website/en/terms/` |
| Privacy | `https://on-air.website/privacy/` | `https://on-air.website/en/privacy/` |

## Requirements

- **FR-001** The line appears on `LoginScreen` (both modes: sign in and registration) at the bottom of the page. It sits at the bottom edge when the content is short, and scrolls after the content when the content is taller than the screen or the keyboard is open.
- **FR-002** The text is small (11sp supporting style, `textSecondary`); the two links use the app's link colour (`textAccent`, the same role as «نسيت كلمة السر») and a semi-bold weight.
- **FR-003** Links open in the in-app browser (`InAppBrowser`, same as the Account screen). A tap while the browser is opening is ignored (no double open).
- **FR-004** Arabic and English copy comes from the ARB files; the URL follows the app language. The two URLs are a constant of the app (`LegalPages`); they do not depend on `app_config` being filled.
- **FR-005** The text is covered by the widget tests, the golden tests (Arabic RTL and English LTR, light and dark, 1.3x text, narrow 320dp) and an overflow test with 2.0x text and an open keyboard.
- **FR-006** The existing terms checkbox on the registration form and its terms-version gating are unchanged. This line is informational and adds no new consent record.
- **FR-007** Screen readers announce each link as a link with its label; the sentence reads in order.

## Out of scope

No change to `app_config` URLs (WEB-02/WEB-03 in the tracker), to the Account screen, or to any backend.
