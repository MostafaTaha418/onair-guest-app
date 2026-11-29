# Feature Specification: Guest Pilot Readiness (G6)

**Feature Branch**: `feature/008-guest-pilot-readiness`

**Created**: 2026-11-29

**Status**: Draft

**Input**: User description: "008-guest-pilot-readiness — G6 «التجهيز للـ Pilot» (المرحلة 3) من
docs/OnAir Guest App Plan.md: مراجعة أمان شاملة (القسم 11) + اختبارات العزل؛ قياس الأداء وإصلاح الـ Jank
(القسم 12)؛ مراجعة إمكانية الوصول (TalkBack/VoiceOver)؛ تطبيق تصميم Figma النهائي إن توفر (خصوصًا تفاصيل
الشقة)؛ تجهيز المتاجر وسياسة الخصوصية؛ Obfuscation + رفع الرموز + مراقبة الأعطال في الإنتاج."

This is the last guest-app phase before the pilot (Guest Plan §17 G6). It adds no new guest journey.
It proves that the journeys built in G0–G5 and S005 are safe, fast, accessible and shippable, fixes
what the proof finds, and produces the release and store material the pilot needs.

**Sources**: `docs/OnAir Guest App Plan.md` (§11 Security 11.1–11.8, §12 Performance 12.1–12.6, §13
accessibility block, §14.1 security/performance test rows, §14.2 AC map, §15 monitoring, §16 CI/CD and
store preparation, §17 G6, §19 open items, §20 Definition of Done), `docs/OnAir Master Plan.md`
(16.1 sessions and rate limits, 16.2 private files, 12.2 accessibility, 22 no arbitrary product numbers),
`.specify/memory/constitution.md` (Principles IV, VI, VIII, IX; TODO(CRASH_TOOL); Release gate),
`DESIGN.md`, `docs/design_reference/README.md` and its screenshots, existing measurement notes in
`docs/perf/` and `docs/qa/`, and the open server deltas recorded in specs 003–007 `contracts/`.

## Clarifications

### Session 2026-11-29

- Q: Which crash-monitoring tool (constitution TODO(CRASH_TOOL))? → A: Firebase Crashlytics, in the
  existing Firebase project of each environment.
- Q: How is the pilot build distributed? → A: Store testing tracks only (Google Play closed testing +
  TestFlight) to invited pilot guests; no public store release in G6.
- Q: Has a final Figma design been delivered? → A: No. US6 closes with a recorded note unless a final
  design arrives before the pilot freeze; `docs/design_reference/` remains the reference.
- Q: Which backend does the pilot build on the testing tracks use? → A: Production (live Supabase,
  live Kashier, production Firebase) for invited guests; Staging is used only for testing, isolation
  runs and pre-release checks.
- Q: How do store reviewers get past the WhatsApp phone confirmation on the Production build? → A: One
  dedicated reviewer account on Production, signing in with email + password, whose phone is
  pre-confirmed by the server; it cannot complete a real payment, and the app contains no reviewer
  bypass.
- Q: Which domain do Production App Links / Universal Links (payment return, notification links) use?
  → A: `on-air.website` under app paths such as `/app/*` and `/pay/return`, with `assetlinks.json` and
  `apple-app-site-association` served from `https://on-air.website/.well-known/` (resolves constitution
  TODO(DEEP_LINK_DOMAIN)).
- Q: Are scrubbed crash reports sent automatically, or only after the guest consents? → A: Sent
  automatically from first launch, disclosed in the privacy policy and Data safety, with a «إرسال تقارير
  الأعطال» switch in Account that lets the guest turn them off.
- Q: Which physical mid-range Android phone is the performance reference device? → A: Infinix Note 50s
  (the team's connected test phone); all §12.1 measurements are taken on it in Profile mode.

## User Scenarios & Testing *(mandatory)*

The "users" of this phase are the guests who will use the pilot build, the team that releases and
supports it, and the store reviewers who must approve it. Each story below can be finished, verified
and signed off on its own.

### User Story 1 - Prove a guest can only ever see and change their own data (Priority: P1)

Before any real guest uses the pilot, the team runs a full security review of the guest app against
Guest Plan §11 and a set of isolation tests. A reviewer works through every item of §11.1–§11.8 and
records each one as passing, fixed, or accepted with a reason. Isolation tests then try, as one guest,
to read or act on another guest's bookings, reviews, favorites, support cases, payments and
notifications by changing IDs in requests and deep links, and confirm that every attempt is refused and
that the app shows a neutral "not available" screen that does not reveal whether the record exists.
The release build itself is scanned to confirm it carries no forbidden secrets and that its logs and
crash reports carry no personal data.

**Why this priority**: Real money and real identities enter the system at the pilot. A single
cross-guest leak or a forged state change is a legal and trust failure that no later fix undoes; this
is the gate the constitution sets for the pilot (Principles II, IV, IX).

**Independent Test**: With two staging guest accounts (A and B), sign in as A and attempt every
isolation case in the review checklist using B's record IDs (crafted requests and crafted deep links);
all must be refused with no data returned and no state changed. Scan the release artifact for forbidden
key patterns and capture release-mode logs across the core journey; both must come back clean. The
signed-off review checklist is the deliverable.

**Acceptance Scenarios**:

1. **Given** guest A is signed in and knows the ID of guest B's booking, **When** A opens a deep link or
   sends a request for that booking, **Then** nothing of B's booking is returned and the app shows the
   neutral "not available" screen.
2. **Given** a payment-return or notification link with a forged status or a malformed ID, **When** the
   app opens it, **Then** no state changes, the ID is rejected before use if malformed, and the screen
   shows only what the server returns.
3. **Given** a guest taps "pay" repeatedly or retries after a network drop, **When** the attempts reach
   the server, **Then** exactly one payment session exists for that attempt (AC-023).
4. **Given** an account whose phone is not yet confirmed, **When** a crafted request tries any account
   action other than confirming the phone, signing out or deleting the account, **Then** the server
   refuses it.
5. **Given** a release build, **When** it is scanned for forbidden secrets and its logs and crash
   reports are captured through sign-in, booking, payment and support, **Then** no forbidden secret,
   token, phone number, email or name appears.
6. **Given** a guest signs out, **When** the app is inspected afterwards, **Then** the session, device
   push registration, cached bookings and notifications and all personal state are gone.
7. **Given** a review item that cannot pass because the server side is not ready, **When** the review is
   signed off, **Then** the item is recorded as blocked with the server delta it waits on, and it is not
   marked as passing.

---

### User Story 2 - Read and act on production crashes without exposing guests (Priority: P1)

The pilot build ships obfuscated and hardened, and every crash, error and app-not-responding event in
the pilot reaches one crash-monitoring tool as a readable report. The team can open a crash from a pilot
device and see the real file, function and line, together with the request reference and, for booking
crashes, the booking reference only — never a name, phone number, email or token. The basic diagnostic
events for the payment journey (payment started, return received, verified, verification timeout,
cancellation requested) are recorded without personal data so delays in payment confirmation can be
spotted.

**Why this priority**: Obfuscation without uploaded symbols makes pilot crashes unreadable; crash
reports with personal data break the privacy promise. The pilot is only useful if the team can see and
fix what breaks, safely.

**Independent Test**: Produce the pilot release build through the release pipeline, trigger a test
crash and a test non-fatal error on a device, and confirm both arrive in the crash tool de-obfuscated,
with request reference attached and no personal data; confirm the payment diagnostic events arrive for
one mock or staging payment.

**Acceptance Scenarios**:

1. **Given** the release pipeline builds the pilot version, **When** the build finishes, **Then** the app
   is obfuscated, its symbol files are stored and uploaded to the crash tool for that exact version, and
   the build fails if the upload fails.
2. **Given** a pilot device crashes, **When** the team opens the report, **Then** the stack trace is
   readable and contains the app version, request reference and (if relevant) booking reference only.
3. **Given** a crash happens on a screen showing a guest's name or phone, **When** the report is sent,
   **Then** neither value appears anywhere in the report, its breadcrumbs or its attached logs.
4. **Given** a release build, **When** it is inspected, **Then** debug-only screens and tools are absent,
   the app is not debuggable, app backup excludes secure storage, and only warning and error logs are
   emitted.
5. **Given** the app freezes long enough to be reported as not responding, **When** the event happens,
   **Then** it appears in the crash tool for that version.
6. **Given** the guest turns «إرسال تقارير الأعطال» off in Account, **When** a crash or error happens
   afterwards (including after an app restart), **Then** nothing is sent to the crash tool.

---

### User Story 3 - A guest using a screen reader can complete the core journey (Priority: P1)

A guest who relies on TalkBack (Android) or VoiceOver (iOS) can search for an apartment, open its
details, start a booking, review the summary and reach payment — in Arabic (RTL) and in English (LTR),
with enlarged text — hearing a meaningful label for every control, in a logical order, with field
errors and status changes announced. The same pass covers the other high-traffic screens built in
G3–G5 and S005 (sign-in and phone confirmation, booking details and its actions, support, favorites,
writing a review). Every problem found is fixed or recorded with a reason.

**Why this priority**: The constitution requires the core journey to be tested with TalkBack and
VoiceOver before the pilot (Principle VI). Earlier phases ran automated semantics checks; the manual
screen-reader pass on real devices has never been done end to end (it is still open from G4/G5).

**Independent Test**: On one Android and one iOS device, with the screen reader on, complete search →
details → booking → payment in Arabic and in English at the largest supported text size, following the
written accessibility checklist; every step is reachable and understandable without sight. The filled
checklist with findings and fixes is the deliverable.

**Acceptance Scenarios**:

1. **Given** TalkBack or VoiceOver is on, **When** the guest moves through each screen of the core
   journey, **Then** every interactive element announces a meaningful label and role, and icon-only
   controls (heart, share, close, back) are named.
2. **Given** the app is in Arabic, **When** focus moves through a screen, **Then** the order follows the
   visual RTL reading order; in English it follows LTR.
3. **Given** a form field has an error, **When** the guest submits, **Then** the error is shown as text
   and announced by the screen reader.
4. **Given** a status changes on screen (payment verifying → confirmed, a countdown, a snackbar),
   **When** it changes, **Then** the change is announced without the guest moving focus.
5. **Given** the largest supported text size, **When** the guest walks the core journey, **Then** no
   text is cut off, overlapping or unreachable, and all touch targets remain at least 48×48.

---

### User Story 4 - The app opens fast and scrolls smoothly on a mid-range phone (Priority: P2)

On a mid-range Android phone (reference: Infinix Note 50s), in a production-like build, the app reaches the home skeleton quickly,
long lists (search results, bookings, notifications, reviews, favorites) scroll without visible jank,
the first photo on an apartment's details appears instantly from the card that was tapped, and the
installed size stays within budget. The team measures each target, records the numbers next to the
earlier G0/G1 baselines, fixes every screen that misses a target, and re-measures.

**Why this priority**: Guests book on mid-range phones over mobile networks; jank at the moment money is
involved reads as a broken app. It ranks below P1 because a slow pilot is recoverable, while a leak is
not.

**Independent Test**: Run the existing measurement procedures (cold start, results-scroll timeline,
size) plus new ones for the other long lists on the reference device (Infinix Note 50s) in Profile mode;
record results in `docs/perf/`; every target in §12.1 is met or has a recorded reason and owner.

**Acceptance Scenarios**:

1. **Given** a cold launch on the reference device, **When** the app starts, **Then** the home skeleton
   appears within the cold-start target.
2. **Given** a long results, bookings, notifications, reviews or favorites list, **When** the guest
   scrolls quickly through it, **Then** frame timings stay within the 60 fps budget with no visible
   stutter.
3. **Given** a guest taps an apartment card, **When** the details open, **Then** the first photo is
   already visible from cache with no blank frame.
4. **Given** a release build per ABI, **When** its size is measured, **Then** it is under the size
   target and its growth since the G1 measurement is recorded.
5. **Given** the guest leaves a screen while its data is loading, **When** they navigate away, **Then**
   the pending requests stop and no live subscription stays open.

---

### User Story 5 - The app passes store review and its privacy disclosures are true (Priority: P2)

The team has everything Google Play and the App Store need to accept the pilot build: app icons, Arabic
store screenshots taken from the real app, store descriptions, a privacy policy reachable from the store
listing and from inside the app, a Google Play Data safety form and an iOS privacy manifest that match
what the app actually does, and a reviewer test account that lets Apple's and Google's reviewers sign
in and reach the main screens. The disclosures state, among the rest, that the phone number is sent to
Meta (WhatsApp) to deliver the confirmation code and that a hashed device identifier is kept only to
prevent abuse; that the app asks for no location; and that there is no ad tracking.

**Why this priority**: Without store approval there is no pilot distribution to real guests; untrue
disclosures are a store-policy and legal risk. Most of the material is documentation and configuration,
so it can proceed in parallel with US4.

**Independent Test**: Walk the store-readiness checklist: every item exists and is reviewed; compare the
Data safety answers and the privacy manifest line by line against an inventory of what the app collects
and sends (built from the code and network capture); sign in with the reviewer account on a fresh
install of the release build and reach home, details, bookings and account.

**Acceptance Scenarios**:

1. **Given** the data inventory of the release build, **When** it is compared with the Data safety form
   and the privacy manifest, **Then** every collected or shared data type appears in both, and nothing
   is declared that the app does not do.
2. **Given** a guest opens Account → legal, **When** they open the privacy policy, **Then** it opens the
   same policy linked from the store listing, in the guest's language.
3. **Given** a store reviewer installs the build, **When** they sign in with the reviewer account,
   **Then** they reach the main screens without needing a real WhatsApp number, a real payment, or
   contact with the team.
4. **Given** the store screenshots, **When** they are reviewed, **Then** they are taken from the real
   app in Arabic, show no real guest's personal data, and show only features that exist.
5. **Given** the app's permission list, **When** it is inspected, **Then** it requests no location
   permission and no permission it does not use.

---

### User Story 6 - Apply the final design where it has been delivered (Priority: P3)

If the designer delivers final designs for the apartment details screen (and any other screen) before
the pilot freeze, the guest app is brought in line with them, keeping every existing behaviour, state,
Arabic copy, EGP pricing, light and dark modes, RTL/LTR and accessibility fix from US3. If no final
design is delivered, this story closes with a short note that the current `docs/design_reference/`
direction remains the reference for the pilot.

**Why this priority**: The constitution says missing final design does not block functional delivery
(Guest Plan §19 item 9). It is the only optional part of G6.

**Independent Test**: Compare the updated screen side by side with the delivered design in light and
dark, Arabic and English; rerun that screen's widget and golden tests and the US3 accessibility steps
for it; all pass.

**Acceptance Scenarios**:

1. **Given** a final design for apartment details is delivered, **When** the screen is updated, **Then**
   it matches the design while all existing states (loading, empty, error, offline, success) and actions
   still work.
2. **Given** the update, **When** it is reviewed in both themes, both languages and enlarged text,
   **Then** nothing is broken and the US3 accessibility results still hold.
3. **Given** no final design is delivered by the pilot freeze, **When** the story is closed, **Then** a
   recorded note says so and no screen is changed for this story.

---

### Edge Cases

- A review item depends on a server change that is not yet live (for example a 006/007 server delta):
  the item is recorded as blocked with that delta, the isolation test is written against the contract
  and runs against staging once the server lands; it is never marked passing on mock alone.
- The symbol upload fails in the release pipeline: the build is treated as failed, so no unreadable
  build reaches the pilot.
- A crash happens before sign-in or on first launch: the report is still sent (crash reporting is on by
  default), still without personal data. If the guest has turned the «إرسال تقارير الأعطال» switch off,
  nothing is sent, including crashes queued before the switch was turned off.
- A crash report or breadcrumb would contain a value typed by the guest (search text, review comment,
  support message): free text the guest typed is never attached.
- The reference measurement device misses a target only on first launch after install: both first and
  later cold starts are recorded, and the target applies to the later one, with the first noted.
- The screen reader announces a price or date: money is read as an EGP amount and dates as dates in the
  current language, not as raw digits or codes.
- A store requires a disclosure the team cannot yet confirm (for example the exact retention window
  after account deletion, Guest Plan §19 item 7): the disclosure uses the current approved app text, and
  the open item is listed for the project owner before submission.
- The reviewer account is used outside review: it is a dedicated Production account with no real guest
  data and no ability to complete a real payment; its password is rotated after each review cycle and
  it can be suspended by the server at any time.
- Fixing a performance or accessibility finding would change a business rule or a design token: the fix
  stops, and the finding is recorded for the product owner or designer instead.

## Requirements *(mandatory)*

### Functional Requirements

**Security review and isolation (US1)**

- **FR-001**: The team MUST produce a written security review checklist covering every item of Guest
  Plan §11.1–§11.8, each recorded as passing, fixed, blocked (with the server delta it waits on) or
  accepted (with a reason and the approver).
- **FR-002**: Isolation tests MUST prove, for bookings, payments, reviews, favorites, support cases and
  notifications, that one guest cannot read, change or learn the existence of another guest's records by
  changing IDs in requests or deep links.
- **FR-003**: Tests MUST prove that a deep link or push payload with a forged status, a foreign ID or a
  malformed ID changes no state and that malformed IDs are rejected before any request.
- **FR-004**: Tests MUST prove that repeated payment taps and retries create exactly one payment session
  per attempt (AC-023), and that an action missing from the server's allowed actions is refused even
  when sent by hand (AC-007).
- **FR-005**: Tests MUST prove that an account with an unconfirmed phone is refused every account action
  except confirming the phone, signing out and deleting the account, even with crafted requests.
- **FR-006**: The release pipeline MUST scan the built app (not only the source) for forbidden secrets
  and fail the build if any is found.
- **FR-007**: Release-mode logs and crash reports captured across sign-in, booking, payment, stay,
  support and account flows MUST contain no tokens, phone numbers, emails, names or guest free text.
- **FR-008**: Sign-out MUST be verified to remove the session, the device push registration, cached
  bookings and notifications, and all personal in-memory state.
- **FR-008a**: Production App Links (Android) and Universal Links (iOS) MUST use the domain
  `on-air.website` on the app's own linkable paths only (property, booking, support-case, search-results
  and payment-return links — never the whole website; plan R7 keeps the existing paths such as
  `/payment/return` instead of renaming them under `/app/*`); the Production build MUST
  verify against `https://on-air.website/.well-known/assetlinks.json` and
  `https://on-air.website/.well-known/apple-app-site-association` for the Production app IDs and signing
  certificates, and a payment return from Kashier on a real device MUST open the app on the verification
  screen. Publishing those two files is a web/backend task outside this repository.
- **FR-009**: Network security MUST be verified: secure connections only on both platforms, no cleartext
  exceptions, and a request reference on every request. Certificate pinning stays off for the pilot as
  decided in §11.3.

**Release hardening and crash monitoring (US2)**

- **FR-010**: The production release build MUST be obfuscated, with its symbol files kept by the
  pipeline and uploaded to the crash tool for the exact version and build number.
- **FR-011**: A release build MUST NOT be produced if the symbol upload fails.
- **FR-012**: The app MUST report fatal crashes, non-fatal errors and app-not-responding events from
  release builds to exactly one crash-monitoring tool, tagged with app version, environment and request
  reference, and booking reference only where relevant.
- **FR-012a**: Crash reporting MUST be on by default from first launch (no consent prompt) and MUST be
  disclosed in the privacy policy, the Data safety form and the privacy manifest. Account settings MUST
  offer a «إرسال تقارير الأعطال» / "Send crash reports" switch, on by default, stored as a non-sensitive
  device preference; when off, no crash, error or diagnostic event leaves the device, starting
  immediately and surviving restarts. The switch follows the Definition of Done (both themes and
  languages, enlarged text, screen-reader label and state).
- **FR-013**: Crash reports MUST be scrubbed of personal data before they leave the device, including
  breadcrumbs and attached log lines.
- **FR-014**: The app MUST record the diagnostic events of Guest Plan §15 (payment started, payment
  return received, payment verified, payment verification timeout, booking cancellation requested)
  without personal data.
- **FR-015**: Release builds MUST be non-debuggable, MUST exclude debug-only screens, tools and mock
  scenario pickers, MUST keep code shrinking enabled, and MUST keep secure storage out of device backups.
- **FR-016**: Production builds MUST be signed and produced only by the release pipeline, with signing
  keys and environment files held only in pipeline secrets, and with version and build numbers
  increasing automatically.
- **FR-017**: The crash-monitoring tool MUST be Firebase Crashlytics, in the existing Firebase projects
  of each environment (resolves constitution TODO(CRASH_TOOL)); personal-data scrubbing happens in the
  app before a report is sent.

**Accessibility review (US3)**

- **FR-018**: The team MUST run a manual TalkBack pass and a manual VoiceOver pass on real devices
  through the core journey (search → details → booking → payment), in Arabic and English and at the
  largest supported text size, following a written checklist.
- **FR-019**: The same pass MUST cover sign-in and phone confirmation, booking details and its actions,
  cancellation, support, favorites and writing a review.
- **FR-020**: Every interactive element on those screens MUST announce a meaningful label and role;
  focus order MUST follow the reading direction; field errors and on-screen status changes MUST be
  announced; touch targets MUST be at least 48×48.
- **FR-021**: Every accessibility finding MUST be fixed or recorded with a reason, and fixes MUST be
  protected by automated semantics or golden checks where possible.

**Performance (US4)**

- **FR-022**: The team MUST measure, on the reference device (Infinix Note 50s, physical, Profile mode —
  never an emulator or Debug build), the cold
  start to home skeleton, scroll smoothness on every long list (results, bookings, notifications,
  reviews, favorites), the first details photo, and per-ABI release size, and record results beside the
  earlier baselines in `docs/perf/`, filling the G0/G1 rows still marked "Pending device" on the same phone.
- **FR-023**: Every screen that misses a §12.1 target MUST be fixed and re-measured, or recorded with a
  reason and owner.
- **FR-024**: Leaving a screen MUST stop its pending requests and close any live subscription it opened.
- **FR-025**: Images MUST be requested and decoded at their displayed size, with themed placeholders; no
  large image may be bundled in the app.
- **FR-026**: Scroll-performance measurement for the results list MUST run in the pipeline so a
  regression is visible.

**Store readiness and privacy (US5)**

- **FR-027**: The team MUST prepare, for both stores: app icons, Arabic store screenshots taken from the
  real app without real personal data, store descriptions in Arabic (and English if English is enabled
  at launch), and a store-readiness checklist.
- **FR-028**: The team MUST produce a data inventory of everything the release build collects, stores
  and sends (and to whom), and the Google Play Data safety answers and the iOS privacy manifest MUST
  match it exactly.
- **FR-029**: The disclosures MUST state that the phone number is sent to Meta (WhatsApp) to deliver the
  confirmation code, that a hashed device identifier is kept only to prevent abuse, that no location is
  collected, and that there is no ad tracking.
- **FR-030**: The privacy policy MUST be reachable from both store listings and from inside the app, and
  the in-app link MUST be the same policy, in the guest's language.
- **FR-031**: One dedicated reviewer account on Production MUST let store reviewers sign in with email
  and password and reach home, details, bookings and account without a WhatsApp code, a real payment or
  contact with the team. Its phone MUST be pre-confirmed by the server (no code path in the app treats
  it differently), it MUST hold no real guest data, and it MUST NOT be able to complete a real payment.
  Its password MUST be rotated after each review cycle, and the server MUST be able to suspend it.
  Its credentials are kept only in the store review notes and team secrets, never in the repository.
- **FR-032**: The release build MUST request no location permission and no permission it does not use.
- **FR-033**: The pilot build MUST be distributed only through store testing tracks (Google Play closed
  testing and TestFlight) to invited pilot guests; a public store release is out of scope for G6, but
  the store listing material in FR-027–FR-031 is still prepared and reviewed so it is ready. The pilot
  build MUST be the Production build (live backend, live payments, production crash project); Staging
  builds stay internal to the team.
- **FR-033a**: Before the pilot build goes to invited guests, the isolation tests (FR-002–FR-005) MUST
  pass on Staging, and a release checklist MUST confirm the Production build points only at production
  services and carries no test or mock switches.

**Final design (US6)**

- **FR-034**: No final Figma design has been delivered (2026-11-29). Final design changes MUST be applied
  only to screens for which a final design is delivered before the pilot freeze, keeping every existing
  state, behaviour, language, theme and accessibility result; until then `docs/design_reference/` stays
  the reference.
- **FR-035**: If no final design is delivered by the design freeze, US6 MUST close with a recorded note
  and no screen change.

**Cross-cutting**

- **FR-036**: No fix made in this phase may add, remove or change a business rule, fee, status,
  allowed action or price shown; any finding that would need one is recorded for the product owner.
- **FR-037**: All changes MUST keep the Definition of Done (Guest Plan §20): both themes, both
  languages and directions, enlarged text, no hard-coded colors, sizes or strings, no double submission.
- **FR-038**: Every open point resolved in this phase (crash tool, distribution channel, pilot
  environment, reviewer account, deep-link domain, any store disclosure decision) MUST produce a short decision record and an update to the Guest App Plan,
  including ticking the G5 and G6 items in §17.

### Key Entities

- **Security review checklist**: one row per Guest Plan §11 item; status (passing / fixed / blocked /
  accepted), evidence (test name or manual check), linked server delta if blocked, approver.
- **Isolation test case**: the record type, the forged input (foreign ID, forged status, malformed ID,
  repeated tap), the expected refusal, and whether it ran on mock or staging.
- **Accessibility finding**: screen, platform, language, text size, problem, fix or reason, and the
  automated check that now protects it.
- **Performance measurement**: metric, device, build, date, value, target, previous baseline, and the
  fix or reason when missed.
- **Data inventory entry**: data type, why it is collected, where it is stored, who it is sent to,
  whether it is linked to the guest, and the matching Data safety and privacy-manifest entries.
- **Release build record**: version, build number, environment, obfuscation symbols reference, secret
  scan result, signing source.
- **Reviewer test account**: environment, the screens it can reach, and the data it holds (test only).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of Guest Plan §11 items are recorded in the signed-off security checklist, with zero
  items marked "passing" without evidence, and zero open findings rated high.
- **SC-002**: 100% of isolation test cases (all six record types, foreign/forged/malformed inputs) are
  refused on staging, and none returns another guest's data.
- **SC-003**: Zero forbidden secrets are found in the release artifact, and zero personal data values
  appear in release logs and crash reports captured across the full journey set.
- **SC-004**: 100% of test crashes and non-fatal errors from the pilot build arrive in the crash tool
  with a readable stack trace for the exact version, within 15 minutes.
- **SC-005**: A screen-reader user can complete search → details → booking → payment on both Android and
  iOS, in Arabic and English, at the largest text size, with zero unlabeled controls on the journey.
- **SC-006**: On the reference device (Infinix Note 50s, Profile mode), cold start to home skeleton is under ~2.5 s, the
  listed long lists scroll with no visible jank (frame budget for 60 fps met), and the per-ABI release
  size is under ~30 MB — or each miss has a recorded reason and owner.
- **SC-007**: The pilot build is accepted into Google Play closed testing and TestFlight external
  testing on the first submission, or any rejection is unrelated to privacy disclosures, permissions or
  reviewer access.
- **SC-008**: 100% of data types the release build collects or sends appear in both the Data safety form
  and the privacy manifest, and none is declared that the app does not do.

## Assumptions

- G0–G5 and S005 are merged to `develop` and are the scope under review; G6 builds no new guest journey.
- Security and isolation tests that depend on server behaviour run against Staging; where a server delta
  from specs 003–007 is not yet live, the case is written against the contract and marked blocked until
  it lands. Server fixes themselves are made in `onair-backend`, not in this repository.
- Certificate pinning stays off for the pilot (§11.3), root/jailbreak detection is not added (§11.7), and
  recent-apps screen hiding stays limited to the code-entry screens already protected.
- No analytics tool is added in the pilot; only crash monitoring and the §15 diagnostic events, which are
  on by default with an opt-out switch (FR-012a), so there is no consent screen in this phase.
- The §12.1 numbers are internal engineering targets, not product commitments (Master Plan 22), measured
  on the reference device (Infinix Note 50s); iOS is checked for visible jank but not separately budgeted.
- The privacy policy text and its hosting are owned by the project owner / legal; the app links to the
  URL already read from the legal links configuration introduced in G4. The team supplies the data
  inventory that the policy must reflect.
- The reviewer account (FR-031) is created on Production by the backend owner in `onair-backend`, with
  its phone pre-confirmed server-side; how it is kept from completing a real payment (for example no
  bookable dates on what it can reach, or a server-side block on payment start for that account) is
  agreed with the backend owner.
- English availability at launch stays controlled by the existing configuration switch; store listings
  include English only if it is enabled.
- The production deep-link domain is `on-air.website` (FR-008a). If the two `.well-known` files are not
  live and verified for the Production app IDs by the freeze, the security review records it as a
  blocker and the pilot build does not go to guests.
