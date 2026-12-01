# G6 Accessibility Pass — TalkBack and VoiceOver

Spec 008 FR-018 to FR-021. **Status (2026-11-30): phase 5 is closed for TalkBack, with the gaps listed
below. VoiceOver (T044) has not been run and stays open: it needs an iPhone, and it must be done before the
pilot.**

Gaps left open:

- **Nobody listened to the audio.** On the owner's instruction the TalkBack walk was run by script: real
  swipes, and the text TalkBack showed as it spoke. Pronunciation (how «EGP», times and booking codes sound)
  is not checked.
- Not walked on the phone: Arabic at the default text size, English at the largest, the light theme,
  complete profile (the social sign-in path), and in English: sign-in, phone code, cancellation, support
  case, favorites and review. The automated checks cover both languages and themes at 1.3×.
- VoiceOver, all of it (T044, and its half of T047).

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

Write `pass`, `n/a` or a finding id in each cell. `-` means that check was not made in that row; an empty
row was not walked. TalkBack results are from the walk below, on the fixed build.

### Search

- The location field, its suggestions and «كل الأماكن» are named and tappable.
- The dates field says its hint, then the chosen dates as dates.

| Reader | Locale | Text | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|---|---|
| TalkBack | ar | 1.0 |  |  |  |  |  |  |
| TalkBack | ar | max | pass | pass | n/a | pass | - | pass |
| TalkBack | en | 1.0 | pass | pass | n/a | - | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | n/a | - | pass |
| TalkBack | en | 1.0 | pass | pass | n/a | n/a | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | n/a | - | pass |
| TalkBack | en | 1.0 | pass | pass | n/a | n/a | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | pass | pass | pass |
| TalkBack | en | 1.0 | pass | pass | n/a | - | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | - | - | pass |
| TalkBack | en | 1.0 | pass | pass | n/a | - | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | pass | - | pass |
| TalkBack | en | 1.0 | pass | pass | n/a | pass | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | pass | - | pass |
| TalkBack | en | 1.0 | pass | pass | n/a | - | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | pass | pass | pass |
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
| TalkBack | ar | max | pass | pass | pass | pass | pass | pass |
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
| TalkBack | ar | max | pass | pass | pass | pass | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | - | - | pass |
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
| TalkBack | ar | max | pass | - | n/a | pass | - | pass |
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
| TalkBack | ar | max | pass | pass | n/a | pass | - | pass |
| TalkBack | en | 1.0 |  |  |  |  |  |  |
| TalkBack | en | max |  |  |  |  |  |  |
| VoiceOver | ar | 1.0 |  |  |  |  |  |  |
| VoiceOver | ar | max |  |  |  |  |  |  |
| VoiceOver | en | 1.0 |  |  |  |  |  |  |
| VoiceOver | en | max |  |  |  |  |  |  |

## Findings

### TalkBack walk (2026-11-30)

Infinix Note 50s, Android 16, TalkBack 17.1, staging mock release. Arabic at the largest text (1.3×) and
English at the default size, both dark.

- **Swipes**: a virtual touchscreen (`adb shell uinput`) sends events through Android's input reader, so
  TalkBack handles them as a finger's. A swipe to the right is «next» on this phone.
- **Speech**: TalkBack's «Display speech output» overlay, photographed after each step. This is the text
  sent to the voice, not the sound.
- **Tree**: names, roles, order, states and sizes from `uiautomator dump`.
- First walk on commit `0d59ba4`; the screens with findings were walked again on the fixed build.
- The phone's settings (accessibility service, TalkBack developer settings, text size, Do Not Disturb,
  volume, stay-awake) were put back afterwards.

How each fix was checked again: **spoken** (heard as overlay text on the fixed build), **tree** (read from
the fixed build's tree or a screenshot), **test** (widget or golden test only).

`platform` is `talkback` or `voiceover`; `status` is `open`, `fixed` or `accepted`.
`SR` = `test/a11y/screen_reader_findings_test.dart`, `CJ` = `core_journey_guidelines_test.dart`.

| id | screen | platform | locale | textScale | problem | fix or reason | guardTest | status |
|---|---|---|---|---|---|---|---|---|
| A11Y-25 | Dates, both calendars | talkback | ar | max | Nights between check-in and check-out were not said as chosen | Marked selected (tree) | SR, `range_calendar_test.dart` | fixed |
| A11Y-26 | Forms | talkback | ar | max | **A field error was said twice**, and the field became a live region | The framework's live region alone on Android; announced where announcements work (spoken) | SR, error said once | fixed |
| A11Y-27 | Home, payment return | talkback | ar | max | The search hint and the «verifying» title were cut off | Two lines; the title that repeated the body is gone (tree) | goldens, `payment_return_screen_test.dart` | fixed |
| A11Y-28 | Payment success | talkback | ar | max | The owner deadline repeated «payment done» | The deadline alone (tree, spoken) | `payment_return_screen_test.dart` | fixed |
| A11Y-31 | Support questions | talkback | ar | max | A separate «collapsed» stop before every question | Own tile: one node that says whether it is open (spoken) | SR, question is one node | fixed |
| A11Y-32 | Navigation | talkback | ar | max | «4 إشعار غير مقروء» | Arabic plural forms (tree) | SR, counts | fixed |
| A11Y-33 | Sign-in, phone, support reply | talkback | ar | max | **A filled field had no name**: only the typed text was said | The name stays (spoken) | SR, filled field | fixed |
| A11Y-34 | Search | talkback | ar | max | The guest counter said «1» twice beside «any number» | Said once, in the screen's words (tree) | SR, counter | fixed |
| A11Y-35 | Email and phone codes, deletion, cash | talkback | ar | max | The end of a resend wait was silent | Announced (email: spoken; the others: shared widget) | SR, resend wait | fixed |
| A11Y-36 | Confirmation dialogs | talkback | ar | max | Opened saying only «alert» | Says its question and amount (spoken) | SR, confirmation | fixed |
| A11Y-37 | Support case | talkback | - | - | A new staff reply was not announced (found in the code) | Live region on replies that arrive (test; the mock reply tool is debug only) | SR, staff reply | fixed |
| A11Y-38 | Notifications | talkback | ar | max | «من 4 د» read as letters | Said in words (tree) | SR, short times | fixed |
| A11Y-39 | Notifications | talkback | ar | max | Chosen filter and unread state not said; an empty stop; cards without a role | One chip node, «unread», button role (tree) | none | fixed |
| A11Y-40 | Cancel booking, damage claim | talkback | ar | max | The explanation was read before the amounts above it | Notices and headings are their own nodes (tree) | SR, notice order | fixed |
| A11Y-41 | Phone and code steps | talkback | ar | max | A wrong code re-read the whole page header first | Each message is its own live node (spoken) | none | fixed |
| A11Y-42 | Search dates | talkback | ar | max | The number of nights was not announced | Live region (spoken) | none | fixed |
| A11Y-43 | Favorites | talkback | ar | max | Adding and removing were silent | Announced (adding: spoken) | none | fixed |
| A11Y-44 | Account deletion | talkback | ar | max | The checkbox was offered twice, one copy without a name | One row (tree) | none | fixed |
| A11Y-45 | Account | talkback | ar | max | Initials read; an empty sign-in method pill; the method said twice | Hidden, shown only when known (tree) | account goldens | fixed |
| A11Y-46 | Support | talkback | ar | max | A section title merged into a case; the case summary was one button; booking tag 37 dp; unread reply silent; case title cut | Separate nodes, 48 dp, «new reply», status under the title when narrow (tree) | CJ target sizes, support goldens | fixed |
| A11Y-47 | Home, results | talkback | ar | max | Filter button and search summary without a button role | Role added (tree) | none | fixed |
| A11Y-48 | Booking and search dates | talkback | ar | max | An unpicked day read a dash; closed search days not said disabled | Fixed (tree) | none | fixed |
| A11Y-49 | Cards, property | talkback | ar, en | both | «2 تقييم»; the property page said the review count twice | Plural forms (tree); counted once (code) | SR, counts | fixed |
| A11Y-50 | Email code | talkback | - | - | A rate-limit countdown would be announced every second (found in the code) | Said once per limit (code only) | none | fixed |
| A11Y-51 | Navigation and amounts | talkback | en | 1.0 | An Arabic comma inside English spoken names | Localized separator (tree) | none | fixed |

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
| A11Y-29 | Support questions | The call button said its title twice | Said once | `core_journey_guidelines_test.dart`, support questions | fixed |
| A11Y-30 | Booking details, during a stay | Arrival instructions: a field without a name, 31 dp high | Named by its heading, at least 48 dp | same file, booking with a receipt | fixed |

### Design and copy decisions (2026-11-30)

The owner asked for these to be closed, so the recommended option was applied. **The owner approved them
on 2026-11-30.**

| id | what | decision | status |
|---|---|---|---|
| A11Y-08 | Text and outlined buttons in dark were 2.4:1, and the home filter icon | They use the accent color in dark | fixed |
| A11Y-09 | Warning colors, 2.6:1 to 3.8:1 | Light text `#9A3412`, dark container `#7C2D12` (`DESIGN.md` updated); 4.5:1 or more | fixed |
| A11Y-10 | Home greeting and name on the header gradient, light, 2.3:1 to 2.9:1 | The brand gradient stays | accepted |
| A11Y-11 | Weekday names on the date sheet, light, 4.4:1 | The darker muted text color | fixed |
| A11Y-12 | Booking calendar days 45.7×48 dp at 360 dp wide | Seven columns inside the gutters; meets 44 pt, and 48 dp from about 390 dp | accepted |
| A11Y-27, 28, 32 | Cut text and wording | See the walk's table | fixed |

Color guard: `screen_reader_findings_test.dart`, color pairs.

### Automated checks (2026-11-30)

`test/a11y/core_journey_guidelines_test.dart` runs the screens above (without cancel and complete
profile), plus home, my bookings, account and support, on the mock app at 1.3×, in Arabic and English, light
and dark, against the target size, label and contrast guidelines. It also fails on a button without a press,
a name said twice and a field without its own name. `test/a11y/live_announcements_test.dart` pins the
announcements.
`test/a11y/screen_reader_findings_test.dart` guards the findings of the TalkBack walk.

| id | screen | where | problem | fix or reason | guardTest | status |
|---|---|---|---|---|---|---|
| A11Y-01 | Search | ar, en | Location rows 42 dp high | At least 48 dp | `core_journey_guidelines_test.dart` search to payment | fixed |
| A11Y-02 | Search | ar, en, light | Dates hint 3.6:1 in the placeholder color | Secondary text color | same | fixed |
| A11Y-03 | Property details | all | The tappable photo has no name | Button named «افتح الصور» | same | fixed |
| A11Y-04 | Support case | all | The title offers a long press (a debug-only tool), 36 dp high | Hidden from screen readers | same file, bookings and support | fixed |
| A11Y-05 | Support case | ar, en, dark | Attach button 2.4:1 | Accent color in dark | same | fixed |
| A11Y-06 | Payment return, countdowns | all | A result or an ended countdown is not announced | Live region on the result and on the countdown at zero | `live_announcements_test.dart` | fixed |
| A11Y-07 | Sign-in | ar, en, light | «إنشاء حساب» is 4.4:1 once scrolled up into the blue gradient (4.5 needed); passes at rest | Changing the gradient or the link color is a design change (FR-036); owner to confirm | accepted in the same test, by name | accepted |
| A11Y-08 | Any screen, dark | all | A text or outlined button left on the theme color is 2.4:1 on dark surfaces; the home filter icon is the same blue | Accent color for the whole app in dark | `screen_reader_findings_test.dart`, color pairs | fixed |

Measurement notes. The contrast guideline reads the screen at one pixel per point, so thin 12 sp text
blurs into gray. These two are checked by their colors instead, and the test names them:

| id | text | colors | real contrast |
|---|---|---|---|
| A11Y-M1 | Chosen stay under the price (property details) | secondary text on white | 4.8:1 |
| A11Y-M2 | Upload hint (support case) | primary text on white | above 15:1 |
| A11Y-M3 | Navigation labels, unselected, 10 sp | secondary text on the bar | 4.8:1 light, above 7:1 dark |
| A11Y-M4 | Field error, «أو» divider, support intro and count | their theme colors | 4.5:1 or more |
| A11Y-M5 | Calendar weekday names | muted text on the surface | above 7:1 |

## Account and support screens (2026-12-01, 006 T101)

Walked after phase 5 with the same scripted method on account, security, preferences, delete
account, support home, new case and a case:
[006 validation](../../specs/006-guest-support-account/checklists/validation.md#talkback-t101-android).
One minor finding, fixed afterwards: a device's «خروج» did not name the device. It now says 
«خروج من» and the device (`security_screen_test.dart`); not walked again on the phone.
