# G6 Accessibility Pass — TalkBack and VoiceOver

Spec 008 FR-018 to FR-021. **Status (2026-11-30): the automated checks pass; both manual passes are
still to be run** (T043 TalkBack, T044 VoiceOver). No row below is filled until someone has heard it.

## How to run

1. Install the staging mock build, so no real data or payment is involved. Copy `env/staging.json` to
   `env/staging-mock.json` (git-ignored), set `BACKEND_MODE` to `mock`, then:

   ```powershell
   flutter run --release --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging-mock.json
   ```

2. Sign in as `legacy@onair.test` with `MockAuthRepository.legacyPassword`. For the WhatsApp step,
   register a new email account; every code is `MockBackend.verificationCode`. The mock payment page
   offers success, failure and no answer.
3. Turn on TalkBack (Infinix Note 50s) or VoiceOver (iPhone). Walk each screen by swiping.
4. Repeat in Arabic and English (Account → اللغة), with the phone's text size at its default and at its
   largest (the app stops at 1.3×).

## Checks

| Id | Pass when |
|---|---|
| C1 | Every control says a meaningful name and role, icon-only ones too |
| C2 | Focus follows the reading direction: right to left in Arabic, left to right in English |
| C3 | A field error is shown as text and announced |
| C4 | A status change is announced without moving focus |
| C5 | Nothing is cut off, overlapping or unreachable |
| C6 | Every target is at least 48×48 |

## Checklist

Write `pass`, `n/a` or a finding id in each cell.

### Search

- The location field, its suggestions and «كل الأماكن» are named and tappable.
- The dates field says its hint, then the chosen dates as dates.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Results

- A card reads as title, place, price in EGP; the favorite button says add or remove.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Property details

- The photo says «افتح الصور»; the dots say the photo number.
- Back, share and favorite are named; the price is read as an EGP amount.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Dates

- Calendar days say the date and whether they are open; the chosen range is announced.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Summary

- Amounts read in order with their labels; a changed amount is announced.
- Errors are announced without moving focus.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Payment return and verify

- Going from «جاري التأكيد» to the result is announced without a touch.
- The owner deadline is said once, never every second.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Booking details and actions

- The status, payments and actions read in order; copying the code is announced.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Cancel booking

- Refund amounts read as EGP; the confirmation and its errors are announced.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Sign-in

- Field errors are announced; the password visibility button is named.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Complete profile

- Each field and the terms checkbox are named; errors are announced.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### WhatsApp code

- The code field takes focus and says what it is; a wrong code is announced.
- Check: when the resend wait ends, is «resend» announced? (also account deletion and cash confirmation)

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Support case

- Messages read with sender and time; a new staff reply is announced.
- Check: is the attach button said once, not twice?

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Favorites

- Each card names its remove button; removing is announced.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

### Review

- Each star says its value and whether it is chosen; sending is announced.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max |  |  |  |  |  |  |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

## Findings

### Manual passes

`platform` is `talkback` or `voiceover`; `status` is `open`, `fixed` or `accepted`.

| id | screen | platform | locale | textScale | problem | fix or reason | guardTest | status |
|---|---|---|---|---|---|---|---|---|

### Automated checks (2026-11-30)

`test/a11y/core_journey_guidelines_test.dart` runs the screens above (without cancel and complete
profile) on the mock app at 1.3×, in Arabic and English, light and dark, against the target size, label
and contrast guidelines. `test/a11y/live_announcements_test.dart` pins the announcements.

| id | screen | where | problem | fix or reason | guardTest | status |
|---|---|---|---|---|---|---|
| A11Y-01 | Search | ar, en | Location rows 42 dp high | At least 48 dp | `core_journey_guidelines_test.dart` search to payment | fixed |
| A11Y-02 | Search | ar, en, light | Dates hint 3.6:1 in the placeholder color | Secondary text color | same | fixed |
| A11Y-03 | Property details | all | The tappable photo has no name | Button named «افتح الصور» | same | fixed |
| A11Y-04 | Support case | all | The title offers a long press (a debug-only tool), 36 dp high | Hidden from screen readers | same file, bookings and support | fixed |
| A11Y-05 | Support case | ar, en, dark | Attach button 2.4:1 | Accent color in dark | same | fixed |
| A11Y-06 | Payment return, countdowns | all | A result or an ended countdown is not announced | Live region on the result and on the countdown at zero | `live_announcements_test.dart` | fixed |
| A11Y-07 | Sign-in | ar, en, light | «إنشاء حساب» is 4.4:1 once scrolled up into the blue gradient (4.5 needed); passes at rest | Changing the gradient or the link color is a design change (FR-036); owner to confirm | accepted in the same test, by name | accepted |
| A11Y-08 | Any screen, dark | not covered above | A text or outlined button left on the theme color is 2.4:1 on dark surfaces. Only the one found by the checks is fixed | Owner: a dark-theme button color for the whole app | none | open |

Measurement notes. The contrast guideline reads the screen at one pixel per point, so thin 12 sp text
blurs into gray. These two are checked by their colors instead, and the test names them:

| id | text | colors | real contrast |
|---|---|---|---|
| A11Y-M1 | Chosen stay under the price (property details) | secondary text on white | 4.8:1 |
| A11Y-M2 | Upload hint (support case) | primary text on white | above 15:1 |
