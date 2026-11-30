# G6 Accessibility Pass — TalkBack and VoiceOver

Spec 008 FR-018 to FR-021. **Status (2026-11-30): the automated checks pass, and a scripted run on the
Infinix found defects that are now fixed. Both listening passes are still to be run** (T043 TalkBack, T044
VoiceOver). No checklist cell below is filled until someone has heard it.

## How to run

1. Install the staging mock build, so no real data or payment is involved. Copy `env/staging.json` to
   `env/staging-mock.json` (git-ignored), set `BACKEND_MODE` to `mock`, then:

   ```powershell
   flutter run --release --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging-mock.json
   ```

2. Sign in as `legacy@onair.test` with `MockAuthRepository.legacyPassword`. For the WhatsApp step,
   register a new email account; every code is `MockBackend.verificationCode`. The mock payment page
   offers success, failure and no answer.
3. Silence notifications (Do Not Disturb): a screen reader reads them aloud. Turn on TalkBack (Infinix
   Note 50s) or VoiceOver (iPhone) and walk each screen by swiping.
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

### Scripted device run (2026-11-30)

Infinix Note 50s, Android 16, TalkBack 17.1, staging mock release of commit `0880bb4`, Arabic, dark, text
at 1.3×. Names, roles, order and sizes were read from the accessibility tree (`uiautomator dump`).
Announcements were read from TalkBack's «Display speech output» overlay: the payment success was spoken
without a touch, and the errors of an empty registration form were spoken. The phone's settings were put
back afterwards.

**Not covered:** listening to the audio (pronunciation, how «EGP» is said), swipe navigation (injected
gestures do not reach TalkBack), English, light theme, default text size, VoiceOver, cancellation, complete
profile, account deletion, the failure and timeout announcements, and the end of a countdown.

**Re-run the same day on the fixed build (commit `3bfda64`), same method:** A11Y-13, 14 and 16 to 23 are
gone from the phone's tree; the booking days carry a press action. A11Y-15 (this booking had no cash
receipt) and A11Y-24 (a color) are checked by the widget test only. A11Y-29 to 32 came from this re-run and
the wider test; 29 and 30 were fixed afterwards and are checked by the widget test only.

| id | screen | problem | fix or reason | guardTest | status |
|---|---|---|---|---|---|
| A11Y-13 | Booking dates | **Calendar days had no press action: a screen reader guest could not book** | The day's semantics carries the tap | `core_journey_guidelines_test.dart`, button without a press | fixed |
| A11Y-14 | Booking details | Damage claim cards had no press action | Same | same | fixed |
| A11Y-15 | Booking details | Receipt rows had no press action (found in the code, same cause) | Same | same | fixed |
| A11Y-16 | Property, results, support case | Share, attach and send were each offered twice, one copy dead; send did not say disabled | One button, named by itself | same | fixed |
| A11Y-17 | Navigation, home, search, calendars, status chips | Names said twice; the unread count was a bare number | Said once; the count says what it counts | same, said twice | fixed |
| A11Y-18 | Home | The filter button had no name | Named «الفلاتر» | same file, labeled targets | fixed |
| A11Y-19 | Email code | The code field had no name; its boxes were read as digits | One named field | same file, field without a name | fixed |
| A11Y-20 | Confirm phone, WhatsApp code | The field was named with the screen's titles | The field is its own node | same file, field named with other text | fixed |
| A11Y-21 | My bookings | A card did not say its dates | Dates added to the card's name | same file, bookings | fixed |
| A11Y-22 | Payment return | The title still said «جارٍ التحقق» after the result | Title only while waiting | `live_announcements_test.dart` | fixed |
| A11Y-23 | Sign-in | The Google button's name began with the «أو» divider | The button is its own node | `core_journey_guidelines_test.dart`, sign-in | fixed |
| A11Y-24 | Navigation, dark | The selected tab's label was 1.8:1 (found by the widened test) | Accent color in dark | same file, text contrast | fixed |
| A11Y-25 | Booking dates | Nights between check-in and check-out are not marked as chosen | To judge by ear in T043 | none | open |
| A11Y-26 | Forms | A field error is heard more than once | To judge by ear in T043 | none | open |
| A11Y-27 | Home, payment return | At the largest text the search hint and the «verifying» title are cut off (the body repeats the latter) | Design decision for the owner | none | open |
| A11Y-28 | Payment success | The owner deadline sentence repeats «payment done» | Copy decision for the owner | none | open |
| A11Y-29 | Support questions | The call button said its title twice | Said once | `core_journey_guidelines_test.dart`, support questions | fixed |
| A11Y-30 | Booking details, during a stay | Arrival instructions: a field without a name, 31 dp high | Named by its heading, at least 48 dp | same file, booking with a receipt | fixed |
| A11Y-31 | Support questions | Before each question a separate item says only «مصغَّر» | The framework's expansion tile; to judge by ear in T043 | none | open |
| A11Y-32 | Navigation | The unread count says «4 إشعار غير مقروء» | Copy decision for the owner (Arabic plural) | none | open |

### Accepted, owner to confirm

Changing a design color or the page gutters is outside this work (FR-036).

| id | what | measured | why it stays |
|---|---|---|---|
| A11Y-09 | Warning colors: unfinished payment banner, «مستني ردك» | 2.6:1 to 3.8:1 | the warning design tokens |
| A11Y-10 | Home greeting and name on the header gradient, light | 2.3:1 to 2.9:1 | the header gradient |
| A11Y-11 | Weekday names on the date sheet, light | 4.4:1 | secondary text on the sheet color |
| A11Y-12 | Booking calendar days at 360 dp wide | 45.7×48 dp | seven columns inside the gutters; meets 44 pt, and 48 dp from about 390 dp |

### Automated checks (2026-11-30)

`test/a11y/core_journey_guidelines_test.dart` runs the screens above (without cancel and complete
profile), plus home, my bookings, account and support, on the mock app at 1.3×, in Arabic and English, light
and dark, against the target size, label and contrast guidelines. It also fails on a button without a press,
a name said twice and a field without its own name. `test/a11y/live_announcements_test.dart` pins the
announcements.

| id | screen | where | problem | fix or reason | guardTest | status |
|---|---|---|---|---|---|---|
| A11Y-01 | Search | ar, en | Location rows 42 dp high | At least 48 dp | `core_journey_guidelines_test.dart` search to payment | fixed |
| A11Y-02 | Search | ar, en, light | Dates hint 3.6:1 in the placeholder color | Secondary text color | same | fixed |
| A11Y-03 | Property details | all | The tappable photo has no name | Button named «افتح الصور» | same | fixed |
| A11Y-04 | Support case | all | The title offers a long press (a debug-only tool), 36 dp high | Hidden from screen readers | same file, bookings and support | fixed |
| A11Y-05 | Support case | ar, en, dark | Attach button 2.4:1 | Accent color in dark | same | fixed |
| A11Y-06 | Payment return, countdowns | all | A result or an ended countdown is not announced | Live region on the result and on the countdown at zero | `live_announcements_test.dart` | fixed |
| A11Y-07 | Sign-in | ar, en, light | «إنشاء حساب» is 4.4:1 once scrolled up into the blue gradient (4.5 needed); passes at rest | Changing the gradient or the link color is a design change (FR-036); owner to confirm | accepted in the same test, by name | accepted |
| A11Y-08 | Any screen, dark | not covered above | A text or outlined button left on the theme color is 2.4:1 on dark surfaces; the home filter icon is the same blue. Only the cases the checks failed on are fixed | Owner: a dark-theme button color for the whole app | none | open |

Measurement notes. The contrast guideline reads the screen at one pixel per point, so thin 12 sp text
blurs into gray. These two are checked by their colors instead, and the test names them:

| id | text | colors | real contrast |
|---|---|---|---|
| A11Y-M1 | Chosen stay under the price (property details) | secondary text on white | 4.8:1 |
| A11Y-M2 | Upload hint (support case) | primary text on white | above 15:1 |
| A11Y-M3 | Navigation labels, unselected, 10 sp | secondary text on the bar | 4.8:1 light, above 7:1 dark |
| A11Y-M4 | Field error, «أو» divider, support intro and count | their theme colors | 4.5:1 or more |
