# Google Play Data Safety

The answers to enter in Play Console (P7), derived from [data-inventory.md](data-inventory.md).
`python tool/check_privacy_disclosures.py` fails when a type is missing here or declared without an
inventory row. Written 2026-12-01; not entered yet.

## Overview answers

| Question | Answer |
|---|---|
| Does the app collect or share any of the listed user data types? | Yes |
| Is all collected data encrypted in transit? | Yes. HTTPS and secure WebSockets only; cleartext is refused |
| Account creation methods | Email and password; Google sign-in (and Apple on iOS) |
| Can users request that their data is deleted? | Yes, in the app: Account → delete account. **Not true until the server part ships** (S4, 006 U5) |
| Account deletion web link (Play asks for one) | **Missing.** No web page exists yet to request deletion without the app (open item D1) |

## Data collected and shared

`shared` is **No** for every type. The companies in
[Other recipients](data-inventory.md#other-recipients) process data for OnAir (Play's service provider
exception), and the owner or office sees a booking's guest name because the guest asked for that
booking (the user-initiated exception). An approved review is public, with an abbreviated name, because
the guest submitted it. The owner confirmed these answers on 2026-12-01
([data-inventory.md](data-inventory.md#other-recipients)).

`ephemeral` is **Yes** only where nothing is kept after the request is answered.
`required` is **Required** when any inventory row of the type is not optional.

| dataType | inventory rows | collected | shared | ephemeral | required | purposes |
|---|---|---|---|---|---|---|
| Personal info / Name | Name | Yes | No | No | Required | App functionality; Account management |
| Personal info / Email address | Email address | Yes | No | No | Required | App functionality; Account management |
| Personal info / User IDs | Account ID and session | Yes | No | No | Required | App functionality; Account management |
| Personal info / Phone number | Guest phone number; Cash collector's phone number | Yes | No | No | Required | App functionality; Account management; Fraud prevention, security, and compliance |
| Personal info / Other info | Password; Language and accepted terms version; App version, OS version and device model | Yes | No | No | Required | App functionality; Account management; Fraud prevention, security, and compliance |
| Financial info / Purchase history | Bookings, payment references and receipts | Yes | No | No | Required | App functionality |
| Messages / Other in-app messages | Support messages | Yes | No | No | Optional | App functionality |
| Photos and videos / Photos | Attached photos | Yes | No | No | Optional | App functionality |
| Files and docs / Files and docs | Attached PDF files | Yes | No | No | Optional | App functionality |
| App activity / In-app search history | Search criteria | Yes | No | Yes | Required | App functionality |
| App activity / Other user-generated content | Reviews and written notes | Yes | No | No | Optional | App functionality |
| App activity / Other actions | Favorites, notification settings and stay confirmations | Yes | No | No | Required | App functionality |
| App info and performance / Crash logs | Crash logs | Yes | No | No | Optional | Analytics |
| App info and performance / Diagnostics | Diagnostic events | Yes | No | No | Optional | Analytics |
| Device or other IDs / Device or other IDs | Push token and platform; Device identifier for code sending limits; App attestation token; Crashlytics installation ID | Yes | No | No | Required | App functionality; Fraud prevention, security, and compliance; Analytics |

Play has no "diagnostics" purpose. Its **Analytics** purpose covers monitoring app health and fixing
crashes, which is the only use here: the app has no analytics SDK.

## Security practices

| Practice | Answer |
|---|---|
| Data encrypted in transit | Yes |
| Deletion request | In app (see the overview); web link missing |
| Families policy | Not a children's app |
| Independent security review | No |

## Statements that must also be true in the listing and the privacy policy

- The phone number is sent to Meta (WhatsApp) to deliver the confirmation code.
- A hashed device identifier is kept only to prevent abuse of code sending.
- No location is collected.
- There is no ad tracking and no advertising ID.
- Crash reports are on by default and can be turned off in Account.
- A crash report holds no name, phone or email, but it can be matched to a booking.
- The owner or office of a booked apartment sees the guest's name.
- Deleting the account deletes the guest's personal data, but a booking keeps the booker's name
  ([After account deletion](data-inventory.md#after-account-deletion), policy pending).

## Open items

| # | Item | Owner |
|---|---|---|
| D1 | Publish a web page where a guest can ask to delete the account and its data, and give Play its URL. The specs and P1–P8 do not cover it yet | project owner / web (with P8) |
| D2 | Account deletion must work on the server before answering Yes (S4, 006 U5) | backend owner |

D3 (the "shared: No" answers) was confirmed by the project owner on 2026-12-01.
