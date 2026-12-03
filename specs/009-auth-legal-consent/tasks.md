---
description: "Tasks for the legal consent line on sign-in and sign-up (009)"
---

# Tasks: Legal consent line (009)

## Phase 1: Foundation

- [X] T001 Add `LegalPages` (`lib/core/config/legal_pages.dart`) with the four URLs.
- [X] T002 [P] Add `OnAirTextStyles.legalNote` (11sp) in `lib/design_system/typography/on_air_text_styles.dart`.
- [X] T003 [P] Add the ARB strings (ar, en) and regenerate l10n.

## Phase 2: Widget and placement

- [X] T004 Write the widget tests first (`test/features/auth/presentation/auth_legal_footer_test.dart`): copy ar/en, tap opens the right URL, double tap opens once, links have link semantics.
- [X] T005 Add `AuthLegalFooter` (`lib/features/auth/presentation/widgets/auth_legal_footer.dart`).
- [X] T006 Add the optional `footer` to `AuthFlowScaffold` (bottom-pinned, scrolls with long content) and pass it from the registration branch of `LoginScreen`.
- [X] T007 Same structure in `LoginScreen._buildSignIn`.
- [X] T008 Let `pumpOnAirApp` take an `InAppBrowser` (default `FakeInAppBrowser`).

## Phase 3: Coverage

- [X] T009 Golden tests: login and register in ar/en LTR/RTL, light/dark, 1.3x, 320dp; regenerate the existing login/register goldens.
- [X] T010 Overflow test: 2.0x text and an open keyboard on both screens (no RenderFlex overflow, the footer is reachable by scrolling).
- [ ] T011 `dart format`, `flutter analyze`, `flutter test` (tests and goldens) green.
- [ ] T012 Update `docs/PROJECT_TRACKER.md` if a tracked item is touched; record the change in the PR description.
