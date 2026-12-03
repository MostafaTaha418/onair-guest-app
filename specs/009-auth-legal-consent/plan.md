# Plan: Legal consent line (009)

Read first (AGENTS.md): `DESIGN.md` (auth: 480dp cap, 28dp gutters, 12sp supporting labels, `accent-*` marks links), `docs/design_reference/README.md`, login reference screenshot (#5).

## Design

- `lib/core/config/legal_pages.dart`: `LegalPages.terms(languageCode)`, `LegalPages.privacy(languageCode)`.
- `lib/features/auth/presentation/widgets/auth_legal_footer.dart`: `AuthLegalFooter` (Text.rich with two tap recognizers owned by a State, in-flight guard, reads `InAppBrowser` lazily on tap).
- `OnAirTextStyles.legalNote`: 11sp, w400, height 1.5.
- ARB: `authLegalConsent(terms, privacy)`, `authLegalTerms`, `authLegalPrivacy` (ar + en); the sentence is formatted with placeholder markers and split so each link keeps its own span in RTL and LTR.
- Placement: `AuthFlowScaffold` gets an optional `footer`; the body becomes a `CustomScrollView` with `SliverFillRemaining(hasScrollBody: false)` aligned bottom-centre. `LoginScreen._buildSignIn` uses the same structure.

## Tests

Widget: copy per language, link colour/weight, tap opens the right URL, double tap opens once, semantics. Goldens: login and register, ar/en, light/dark, 1.3x, 320dp. Overflow: 2.0x with keyboard inset. Existing goldens for login/register are regenerated.
