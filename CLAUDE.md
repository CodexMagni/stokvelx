# StokvelX — Claude Code instructions

## Your role, the project and the source documents

You are a senior Flutter engineer, Node.js/PostgreSQL backend engineer and fintech security engineer working on StokvelX — a South African digital stokvel (community savings) app. Tagline: *Your Money. Your Community. Your Rules.* Market: South Africa. Currency: ZAR shown as R5,200.00. Demo blockchain: Avalanche Fuji testnet (Chain ID 43113, TEST tokens — never real money).

### What is in this repository now

- A Flutter app (Dart, Material 3, Riverpod, go_router, Dio) with a design system, bottom navigation and 12 screens: Splash, Welcome, Log in, Join a group (step 1), Home, Vault, Contribute, Loans (with live calculator), Community, Governance vote, More, Fuji testnet receipt.
- Every screen talks to a repository interface with two implementations: `Mock…Repository` (in-memory demo data in `lib/shared/data/mock_backend.dart`) and `Http…Repository` (calls the REST API). The switch is `USE_MOCK_API` in `lib/core/di/providers.dart`.
- All UI text is in `lib/l10n/app_en.arb` (generated into `lib/l10n/gen/`).
- Unit tests (money formatting, SA phone validation, loan calculator) and widget tests (privacy toggle, contribute double-tap guard, join-code input) in `test/`.
- `tool/setup_platforms.sh` creates the `android/` and `ios/` folders and applies native settings.
- Important: the Flutter code was written without a compiler. Expect some compile errors until Phase 1 is complete.

There is no backend or database yet. You will build them.

### Source documents (read all of them first)

| File | What it decides |
|---|---|
| `docs/MASTER_PROMPT.md` | Product scope, business rules, security, database entities, roles. Wins on business rules, security and data. |
| `docs/UI_BUILD_PROMPT.md` | Exact look and behaviour of each screen, tokens, components. Wins on visuals. |
| `docs/WHAT_TO_DO_NEXT.md` | Order of work, database tables, API rules, launch plan. |
| `README.md` | How the app runs, mock credentials, endpoint list. |
| `CLAUDE.md` (this file) | How you must work and what to check. |

## Real data from day one — no demo data in the product

StokvelX will be used by real people with real money. Treat this as the most important rule in this file.

- **Every user signs up for real.** Full legal name, email, South African mobile number (+27), password, optional photo. The mobile number is verified with a real one-time PIN sent by SMS (through an SMS provider you propose and the owner approves); email is verified by link or code. No account works until it is verified.
- **Login is real.** Mobile number or email + password, checked by the API against the database. Biometrics only unlock a real stored session. Forgot password works with a real OTP.
- **Groups are real.** A verified user creates a stokvel (name, category, contribution, frequency, rules, constitution) and becomes its Administrator. Others join with the real rotating 5-digit code, complete their profile, upload ID, sign the agreement, and wait for the Administrator to approve them.
- **Money records are real.** Contributions are recorded against the group's real bank account details entered by the Administrator, with each member's unique reference, and confirmed only by Treasurer reconciliation. Balances, loans, votes and notifications are all calculated from database records — nothing hard-coded.
- **No demo data anywhere a real user can see it.** Production starts with an empty database. No sample names (Thabo, Ubuntu Savings Circle…), no placeholder balances, no `[GROUP BANK]` text, no "any password works" login. Empty states are shown until real data exists.
- **Mock mode is for automated tests only.** `USE_MOCK_API` defaults to false, and release builds refuse to start in mock mode (assert in `main.dart`). Keep the mock repositories only for widget tests and offline UI work by developers.
- **Seed data is for development and staging only**, clearly fake, and the seed script must refuse to run when `NODE_ENV=production`.
- Because this is real personal and financial data, POPIA, security and legal review (Phase 6) must be done **before** any real user signs up, not after.

## Working rules

1. **Inspect before changing.** Read the source documents and the relevant code first. Reuse what works; don't rewrite working code or swap libraries without a stated reason.
2. **One phase at a time.** At the start of each phase, write a short plan (files to touch, commands to run). At the end, report using the format in the last section and stop for the go-ahead.
3. **Prove it with commands.** After every meaningful change run the relevant checks (`flutter analyze`, `flutter test`, `npm test`, `npm run lint`) and fix what fails. Never say something works unless a command or test showed it.
4. **Small commits.** Commit after each green step with a clear message. Never commit `.env`, keys, keystore files or real personal data.
5. **No fake success.** Never stub an API to always return success, never hide errors, never leave a feature as a placeholder while calling it done. If something can't be finished, say so and list it.
6. **Ask before anything destructive or costly:** deleting files or data, dropping tables, changing the money model, adding a paid service, or changing a business rule from the master prompt.
7. **Keep the architecture:** feature folders `lib/features/<feature>/{domain,data,presentation}`; tokens only in `lib/core/theme/`; all text in ARB files; money as integer cents; every new repository gets both a mock and an HTTP implementation.
8. **Real data first.** The app runs against the real API by default. Mock repositories stay only for widget tests; release builds can never use them.

## Phase 1 — Get the Flutter app compiling and green

Run, in order, and fix until each passes:

```
flutter --version            # need 3.27+ (Color.withValues, ListTile.minTileHeight)
bash tool/setup_platforms.sh # creates android/ ios/, biometric + Face ID settings
flutter pub get              # also generates lib/l10n/gen/ from app_en.arb
flutter analyze              # must end with: No issues found
flutter test                 # all tests pass
flutter run                  # on an Android emulator; log in with 082 456 7890 / any 8+ char password
```

### Known risk areas — check each one explicitly

| Area | What to check |
|---|---|
| Localisation | `l10n.yaml` uses `output-dir: lib/l10n/gen` (`synthetic-package` is deprecated and removed). `lib/l10n/l10n.dart` imports the generated file from where it really is. Every `l.xxx` key exists in `app_en.arb`; plural/placeholder messages generate the expected method signatures. |
| Package versions | Run `flutter pub outdated`. Check APIs used against the resolved versions: local_auth 2.x (`authenticate(localizedReason:, options: AuthenticationOptions(...))`), file_picker 8.x (`FilePicker.platform.pickFiles`), go_router 14 (`StatefulShellRoute.indexedStack`, `goBranch`), flutter_riverpod 2.x (`StateProvider`, `.valueOrNull`), google_fonts 6, url_launcher 6. Pin versions that work. |
| Deprecations | `flutter analyze` must be clean including infos (e.g. `withOpacity` → `withValues`, `DialogTheme`, `MaterialState` → `WidgetState`). |
| Type errors | `clamp()` return types, void used in conditional expressions, records/pattern switches, const constructors with non-const arguments. |
| Android native | `MainActivity` extends `FlutterFragmentActivity` (local_auth). INTERNET and USE_BIOMETRIC permissions in the main manifest. minSdk high enough for all plugins. |
| iOS native | `NSFaceIDUsageDescription` in Info.plist; pods install; deployment target satisfies plugins. |
| Fonts in tests | `test/helpers.dart` sets `AppText.useGoogleFonts = false` so tests never fetch fonts. Keep that. Consider bundling the three fonts in `assets/fonts/` for offline/low-data use. |
| Router | Auth guard redirects: unknown → `/splash`, signed out → `/welcome` or `/login`, signed in never sees `/login`. `routerProvider` must not rebuild GoRouter on session changes (uses `refreshListenable`). |
| Bottom bar | Contribute button centred and its whole circle tappable; tab labels not cut off on a 360 px wide screen; content not hidden behind the bar. |
| Layout | No overflow on 360×800 and 390×844, and at 130% system text size. Check Home vault card, stat grids, loan schedule, transaction tiles. |
| Join code input | Hidden TextField behind 5 boxes: typing, paste, backspace, digits only, auto-verify at 5 digits. |
| Async states | Every screen shows a skeleton while loading, an error with "Try again", and an empty state. No spinner that never ends. |

Add tests for anything you fix that could break again.

## Phase 2 — Audit the app against the UI spec

Go through `docs/UI_BUILD_PROMPT.md` section by section and compare it with the running app. For each screen, list what matches, what is missing and what is wrong, then fix it.

Check in particular:

- **Tokens:** no hex colours, font sizes or hard-coded strings inside screen widgets (`grep -rn "Color(0x" lib/features` should be empty).
- **Money:** every rand amount uses `MoneyText` or `formatZar`; tabular figures; −R9,000.00 for money out and +R500.00 for money in; TEST never formatted as rand.
- **Privacy toggle:** the eye on Home hides every rand amount on every screen and survives an app restart.
- **Roles:** quick actions and admin buttons (Rotate now, Offer payment plan, Send reminder) hidden for roles that can't use them.
- **Join code card:** live countdown, refreshes at zero, Copy invite, Rotate now (admin only) with confirmation.
- **Contribute:** default amount = group contribution; PayShap/EFT; reference copy; proof file ≤ 2 MB; result is always Pending; offline → "Waiting to send" and resent with the same idempotency key.
- **Loans:** totals and schedule match `LoanCalculator` exactly for 1, 2, 3, 6, 12 months; flat vs reducing-balance explained; Apply shows Under Review.
- **Governance:** confirmation sheet; after voting the buttons are replaced by "You voted"; results bar adds up.
- **Testnet receipt:** amber warning first; hashes shortened, full value on long-press; Explorer opens the Fuji explorer.
- **Accessibility:** contrast ≥ 4.5:1, labels on icon-only buttons, 44 px touch targets, works with TalkBack/VoiceOver.
- **Performance:** smooth on a low-end Android phone; no heavy animation; images compressed.

Write the audit as `docs/AUDIT.md` (screen → issue → fix → status) and keep it updated.

## Phase 3 — Build the PostgreSQL database and Node.js API

Create the backend in a sibling folder `stokvelx-api/` (or `backend/` in a monorepo — propose one and ask).

**Stack:** Node.js LTS, TypeScript, Express, PostgreSQL, a migration tool (Prisma or Knex — pick one and justify), zod validation, argon2 (or bcrypt) password hashing, JWT access + refresh tokens, helmet, cors, rate limiting, pino logging, Jest/Vitest + Supertest, Docker Compose for local PostgreSQL.

**Layout**

```
stokvelx-api/
  src/config  src/middleware (auth, requireRole, idempotency, rateLimit, errors)
  src/modules/<auth|groups|contributions|vault|loans|community|governance|testnet|notifications>/
      routes.ts  service.ts  repository.ts  schema.ts  *.test.ts
  src/jobs (join-code rotation, missed-payment status, reminders)
  migrations/  seeds/  docker-compose.yml  .env.example
```

**Database** — implement the tables in `docs/WHAT_TO_DO_NEXT.md` Step 2 and the entity list in the master prompt, starting with: users, user_profiles, groups, group_members, join_code_history, membership_applications, payments (contributions), payment_reconciliations, transactions, loans, loan_repayments, guarantors, proposals, votes, payouts, payout_proposals, notifications, audit_logs, idempotency_keys, blockchain_transactions.

**Database rules**

- Money in BIGINT cents; CHECK constraints on amounts; enums as Postgres enums or checked text matching the app's enum names exactly.
- Foreign keys everywhere; indexes on group_id, user_id, status, created_at, reference; unique (proposal_id, member_id) on votes; unique idempotency key.
- Every money change in one DB transaction together with its ledger and audit rows.
- audit_logs append-only (revoke UPDATE/DELETE from the app role).
- ZAR tables and Fuji tables separate.
- A seed script for development and staging only (clearly fake data, refuses to run when `NODE_ENV=production`). Production starts empty and fills only through real sign-ups.

**Business rules the API enforces**

- Server-side role checks on every route (403 otherwise). Administrator alone approves members, loans and disbursements; payouts above the constitution threshold need Administrator + Treasurer.
- Join codes: 5 digits (10000–99999) from HMAC(group_id, 5-hour window, secret salt); auto-rotate; admin force-rotate; every rotation logged; verify is rate-limited.
- Contributions created as `pendingCheck`; only Treasurer reconciliation confirms and writes the ledger.
- Idempotency-Key on contributions, loan applications and votes: same key → same stored response, no second record.
- Loans recalculated with the same maths as `lib/features/loans/domain/loan_calculator.dart` (port it and share test cases); affordability, liquidity and guarantor-exposure checks; never auto-approve.
- Daily job for missed payments: due → at risk → removal eligible + 7-day grace; never confiscate contributed capital.
- In-app notification for every important event.

## API contract — exact JSON the app expects

These shapes come from the `fromJson` methods in the app. Match field names and enum values exactly (camelCase). If you change one, change the Dart model in the same commit and add a test.

### General

- Base path `/api`. Header `Authorization: Bearer <token>`. Money actions send `Idempotency-Key: <uuid>`.
- Money = integer cents. Dates = ISO-8601 strings with timezone. List endpoints return a JSON array or `{ "items": [...] }`.
- Errors: `{ "message": "human readable" }` with 400/422 (validation), 401 (session expired), 403 (role not allowed), 404, 409 (already done), 5xx.

### Enums

| Enum | Values |
|---|---|
| category | grocery, burial, savings, investment, rotational, schoolFees, property, holiday, emergency, custom |
| role | administrator, treasurer, chairperson, secretary, member |
| memberStatus | active, pending, atRisk, suspended, resigned, removed |
| frequency | weekly, fortnightly, monthly, custom |
| transaction kind | contribution, loanRepayment, payout, transfer, withdrawal, adjustment, loanDisbursement |
| transaction status | confirmed, pendingCheck, paidOut, rejected, waitingToSend |
| ledger | verifiedZar, pendingZar |
| pulse kind | milestone, deadline, announcement, newMember, payout |
| payment method | payShap, eft |
| loan status | underReview, approved, rejected, disbursed, repaying, settled |
| charge method | flat, reducingBalance |
| proposal type | payout, contributionChange, ruleChange, investment, loanPolicy, expenditure |
| proposal status | open, passed, rejected, expired |
| vote choice | approve, reject, abstain |
| signoff status | waitingForVote, pending, approved, rejected |

### Objects

```
User:        { "id", "fullName", "phone": "+27824567890", "idVerified": true, "photoUrl": null }
Session:     { "token", "expiresAt", "user": User }
Group:       { "id", "name", "category", "area", "myRole", "myStatus", "contributionCents", "frequency", "memberCount", "memberLimit" }
JoinCode:    { "code": "48217", "issuedAt", "expiresAt" }
JoinPreview: { "group": Group, "validUntil", "isOpen": true }
Transaction: { "id", "kind", "title", "subtitle", "amountCents" (+in / -out), "at", "reference", "status", "ledger" }
Pulse:       { "id", "kind", "title", "subtitle", "reactions", "reactedByMe", "canReact" }
Dashboard:   { "groupBalanceCents", "myContributionsCents", "goalCents", "goalDate", "testnetBalance", "unreadNotifications", "recent": [Transaction], "pulse": [Pulse], "updatedAt" }
Vault:       { "verifiedBalanceCents", "collectedThisMonthCents", "availableCents", "reservedCents", "outstandingLoansCents", "totalRepaymentsCents", "totalContributionsCents", "collectionRate" (0-1), "pendingCount" }
Instructions:{ "groupName", "frequency", "defaultAmountCents", "dueDate", "accountName", "bankName", "accountNumber", "reference" }
Loans:       { "activeLoan": { "id", "totalCents", "remainingCents", "instalmentsPaid", "instalments", "nextDueDate", "status" } | null,
               "policy": { "ratePercent", "method", "minCents", "maxCents", "stepCents", "guarantorsWithCapacity" } }
Member:      { "id", "fullName", "role", "status", "consistencyPercent", "missedContributions", "contributedCents", "isMe" }
Meeting:     { "id", "title", "startsAt", "venue", "hasVideo", "attending": true | false | null }
Community:   { "members": [Member], "voteTeaser": { "proposalId", "title", "closesAt", "count" } | null, "nextMeeting": Meeting | null }
Proposal:    { "id", "type", "title", "description", "proposerName", "proposerRole", "createdAt", "closesAt", "eligibleVoters",
               "approve", "reject", "abstain", "ruleText", "status", "myVote": null | choice, "signoffs": [{ "name", "role", "status" }] }
Decision:    { "id", "title", "passed", "approvalPercent", "closedAt" }
TestnetTx:   { "hash", "amountTest", "description", "chainId": 43113, "networkName": "Avalanche Fuji", "from", "to", "block", "confirmations", "at", "reference", "confirmed", "explorerUrl" }
```

### Endpoints

| Method + path | Body | Returns |
|---|---|---|
| POST /auth/login | `{ method: mobile\|email, identifier, password }` | Session (401 if wrong) |
| POST /auth/logout | — | `{}` |
| GET /auth/session | — | `{ user, expiresAt }` |
| GET /groups/mine | — | [Group] |
| POST /groups/join-code/verify | `{ code }` | JoinPreview (422 if invalid/expired) |
| GET /groups/{id}/join-code | — | JoinCode |
| POST /groups/{id}/join-code/rotate | — | JoinCode (403 unless admin) |
| GET /groups/{id}/dashboard | — | Dashboard |
| GET /groups/{id}/vault | — | Vault |
| GET /groups/{id}/transactions?ledger= | — | [Transaction] |
| POST /groups/{id}/statements | — | `{ url }` |
| GET /groups/{id}/contributions/instructions | — | Instructions |
| POST /groups/{id}/contributions | multipart: amountCents, method, proof (file, optional) + Idempotency-Key | Transaction (status pendingCheck) |
| GET /groups/{id}/loans | — | Loans |
| POST /groups/{id}/loans/applications | `{ groupId, principalCents, months, guarantorIds }` + Idempotency-Key | `{ status: underReview }` |
| GET /groups/{id}/community | — | Community |
| POST /groups/{id}/members/{memberId}/reminders | — | `{}` (admin/treasurer) |
| POST /groups/{id}/members/{memberId}/payment-plans | — | `{}` (admin/treasurer) |
| POST /groups/{id}/meetings/{meetingId}/rsvp | `{ attending }` | Meeting |
| GET /proposals/{id} | — | Proposal |
| POST /proposals/{id}/votes | `{ choice }` + Idempotency-Key | Proposal (409 if already voted) |
| GET /groups/{id}/proposals?status=closed&limit=5 | — | [Decision] |
| POST /groups/{id}/pulse/{pulseId}/react | — | Pulse |
| POST /groups/{id}/pulse/{pulseId}/encourage | — | `{}` |
| GET /groups/{id}/testnet/transactions?limit=1 | — | [TestnetTx] |
| GET /testnet/transactions/{hash} | — | TestnetTx |

Write this contract as an OpenAPI file (`stokvelx-api/openapi.yaml`) and add contract tests that check every response against it.

## Phases 4–6 — Connect, finish the features, secure it

### Phase 4 — Connect the app to the API

1. `docker compose up` the database, run migrations and seed, start the API on port 4000.
2. Run the app with `--dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:4000/api`.
3. Walk every screen and fix mismatches. Then test the failure paths on purpose: wrong password (401 message), expired token (back to login with notice), non-admin rotate (403 message), airplane mode during a contribution (queued, then sent once with the same key), double tap on every money button (one record).
4. Add API integration tests for each of these.

### Phase 5 — Build sign-up and everything real users need (required before launch)

Nothing here may stay as an "opens in the next release" message once real users are invited. Build in this order, each with HTTP + mock (tests only) repository, API endpoints, migrations, tests and ARB strings. Start items 1–3 as soon as the API skeleton from Phase 3 exists:

1. Registration (full legal name, email, SA mobile, password, photo) + OTP verification + forgot password.
2. Join step 2: profile, ID upload (PNG/JPG/WEBP/PDF ≤ 2 MB, content-validated, private storage), membership agreement generated from the constitution, digital signature with stored contract hash and signature metadata, Pending application.
3. Administrator tools: approve/reject applications, approve/reject loans and disbursement, Treasurer reconciliation queue (match references, confirm/reject, notes, export), payout proposals with dual approval.
4. Notification centre (unread count, mark all read, categories, preferences).
5. Payment history, documents and contracts (read, sign, download PDF, versions), statements.
6. Settings and security (biometric switch, change password, sessions), profile edit, help.
7. Stokvel creation with category-specific rules (grocery, burial, rotational, investment…), meetings, community support requests, public marketplace.
8. WhatsApp Business notifications (with consent) and Fuji testnet transactions from the server (private key in a secrets manager).

### Phase 6 — Security and POPIA

- Secrets only in environment variables / secrets manager; `.env.example` committed, `.env` never.
- HTTPS only; rate limits on login, OTP, join-code verify; account lockout; refresh-token rotation and revocation.
- Validate every input on the server; check uploaded files by content; signed short-lived URLs for documents.
- Audit log for every sensitive action; no personal data in logs.
- POPIA: consent records, data-access and correction endpoints, retention and deletion policy, breach plan.
- Run `npm audit` and `flutter pub outdated`; fix high-severity issues.
- List anything that needs a lawyer (constitution, agreement, e-signature, loan/credit rules) in `docs/LEGAL_REVIEW.md` — don't decide legal questions yourself.

## Definition of done and how to report back

### The project is in good shape when

- [ ] `flutter analyze` reports no issues and `flutter test` passes.
- [ ] The app runs on Android and iOS in mock mode and in live mode against the API.
- [ ] All 12 screens match the UI spec at 360×800 and 390×844 with no overflow at 130% text size.
- [ ] Backend lint and tests pass; contract tests match `openapi.yaml`.
- [ ] Migrations build the database from empty; the seed reproduces the demo data.
- [ ] Every money action is idempotent and inside a DB transaction with an audit row.
- [ ] ZAR and TEST are never combined anywhere (DB, API or UI).
- [ ] Roles are enforced on the server for every route.
- [ ] No secrets in Git; README.md explains how to run app + API + database.

### Ready for real users only when

- [ ] A new person can download the app, sign up, verify their number by SMS OTP, and log in — with no demo data anywhere.
- [ ] A verified user can create a stokvel with real bank details and become its Administrator.
- [ ] Another user can join with the live 5-digit code, upload ID, sign the agreement and be approved by the Administrator.
- [ ] A contribution goes Pending → Confirmed only through Treasurer reconciliation.
- [ ] Release builds cannot run in mock mode, and the production database was never seeded.
- [ ] Phase 6 security, POPIA and legal items are done.

### At the end of every phase, report in this format, then stop

```
## Phase N report
Done:             what changed (files/modules)
Checks run:       exact commands and their results (pass/fail counts)
Fixed:            bugs found and how they were fixed
Not done / risks: anything unfinished, assumptions made, decisions needed
Next:             what you propose for the next phase
```

If you're unsure about a business rule, money behaviour or anything legal, stop and ask rather than guessing.
