# Reviewer Account

The one Production account Apple's and Google's reviewers sign in with (specs/008 FR-031). This
repository holds **no credentials**: no email, password or phone number of the account, ever.

**Status (2026-12-01): not created.** It waits on **P3** (backend owner), and the checks below also
need a Production testing-track build (**P1, P2, P7**).

## Account record

| Field | Required value | Verified |
|---|---|---|
| `environment` | `production` | No |
| `signInMethod` | email and password | No |
| `phoneConfirmed` | yes, set by the server; no WhatsApp code is needed | No |
| `profileStatus` | `active`, with no real guest's data | No |
| `reachableScreens` | home, property details, bookings, account | No |
| `paymentStartRefused` | yes, by the server | No |
| `lastRotated` | date of the last password change | Never |
| `suspended` | no during a review; the server can set it at any time | No |

The app treats this account like any other. No code path, build flag or hidden screen recognises it.

## Request to the backend owner (P3)

> Create one reviewer account on the **Production** project:
>
> 1. Email and password sign-in, email confirmed.
> 2. Profile `active`, phone confirmed on the server (a number no real guest uses).
> 3. No real data. A sample past booking is welcome if it is clearly test data.
> 4. Payment start refused server-side for this account: `guest_quote_booking` or
>    `guest_start_booking` answers a refusal code the app already shows a message for. No money can move.
> 5. A way to rotate the password and to suspend the account.
>
> Send the credentials through the team secret store, not by chat, email, issue or pull request.

Tell us which refusal code was chosen; record it here: **not chosen yet**.

## Where the credentials live

| Place | Who reads it |
|---|---|
| Team secret store (the source) | project owner, release manager |
| App Store Connect → app version → App Review Information → sign-in required | Apple reviewers |
| Play Console → App content → App access → instructions | Google reviewers |

Never in this repository, `env/*.json`, CI logs, screenshots or the store listing.

### Review notes to paste (fill the two fields in the console only)

```text
Sign in: open the Account tab, choose sign in, then email and password.
Email: <from the team secret store>
Password: <from the team secret store>
This account's phone number is already confirmed, so no WhatsApp code is asked.
Payments are disabled for this account: starting a payment shows a message. No charge can be made.
The app is in Arabic by default; English is under Account → language.
```

## Verify before each submission

Run on a **fresh install** of the Production testing-track build.

| # | Step | Expected |
|---|---|---|
| 1 | Install from the testing track, open the app | Home loads without signing in |
| 2 | Account → sign in with the reviewer email and password | Signed in; no phone or code screen |
| 3 | Open Home, then a property | Details load |
| 4 | Open My Bookings | The list or its empty state |
| 5 | Open Account → privacy policy | The Production policy opens in the current language |
| 6 | Pick dates, go to the summary and start the payment | Refused with the app's message; no payment page opens and no booking is held |
| 7 | Sign out | Back to the visitor view |

Record each run:

| Date | Build | Steps 1–5 | Step 6 refused | Checked by |
|---|---|---|---|---|

## After each review cycle

1. Change the password in the backend, store it in the team secret store, and update both consoles
   before the next submission. Set `lastRotated`.
2. Suspend the account between cycles if no review is open; lift the suspension before submitting.
3. End the account's other sessions.

If the password may have leaked, or the account is used outside a review: suspend it first, then rotate.
