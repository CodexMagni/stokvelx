# StokvelX — What To Do Next

*Nov 26, 2026*

## Where things stand

You have the StokvelX Flutter app (12 screens, running on built-in demo data). The next job is to give it a real backend: a PostgreSQL database and a Node.js + Express API, then connect the app to it. The app is already built for this: every screen talks to a repository with a demo version and an HTTP version, so switching to the real API is one setting.

### What exists today

| Piece | Status |
|---|---|
| Brand, logo, design canvas | Done |
| Flutter app (stokvelx.zip) | Written, not yet compiled. Run it first (Step 1) |
| PostgreSQL database | Not started (Step 2) |
| Node.js API | Not started (Step 3) |
| Payments, WhatsApp, Fuji | Not started (Step 5) |
| Registration, ID upload, contracts | Not built in the app yet |

### Work in this order

1. Install the tools and get the app running on your phone or emulator.
2. Create the database and its tables.
3. Build the API, one feature at a time, matching the endpoints the app already calls.
4. Switch the app from demo data to the API and test each screen.
5. Add payments, WhatsApp and the Fuji testnet.
6. Lock down security, POPIA and legal review.
7. Test properly, host it, and launch to a small pilot group first.

The rest of this document explains each step and ends with a checklist of rules to remember.

## Step 1 — Install tools and run the app

### Install once

| Tool | Why |
|---|---|
| Flutter SDK (3.27 or newer) | Builds the app |
| Android Studio (and Xcode on a Mac for iPhone) | Emulators, SDKs, signing |
| Git + a private GitHub repository | Version control and backups of the code |
| Node.js (current LTS) | Runs the backend API |
| PostgreSQL (current stable) | The database |
| Docker Desktop (optional) | Runs PostgreSQL locally without a manual install |
| VS Code or Android Studio | Code editor |

### Run the app

1. Unzip stokvelx.zip and open the folder in your editor.
2. Run `flutter doctor` and fix anything it marks red.
3. Run `bash tool/setup_platforms.sh` (creates the Android and iOS folders and adds fingerprint and Face ID settings).
4. Run `flutter analyze`, then `flutter test`.
5. Run `flutter run` on an emulator or a phone with USB debugging on.
6. Log in with any SA number (e.g. 082 456 7890) and an 8+ character password. Join code: 48217.

The code was written without a compiler, so expect a few small errors on the first run.

**Then**

- Commit the working app to Git before changing anything.
- Try every screen on a small, cheap Android phone, not just an emulator.

## Step 2 — Set up the PostgreSQL database

Use PostgreSQL for both development and production. No JSON files as a database. Manage every table change with a migration tool (Prisma Migrate or Knex migrations), so the database can be rebuilt exactly from code.

### Set it up

1. Start PostgreSQL locally (Docker: one postgres container with a volume) and create a database `stokvelx_dev`.
2. Create a separate database user for the app with only the rights it needs (not the superuser).
3. Keep the connection string in a `.env` file that is never committed to Git.
4. Write the first migration with the core tables below, run it, and add a seed script with test data that mirrors the app's demo data.

### Core tables (build first)

| Table | Holds | Key columns |
|---|---|---|
| users | Login identity | id, phone (unique, +27…), email (unique), password_hash, status, created_at |
| user_profiles | Personal details | user_id, full_name, photo_url, id_verified |
| groups | Each stokvel | id, name, category, area, contribution_cents, frequency, member_limit, goal_cents, goal_date, constitution_id |
| group_members | Who is in which group | group_id, user_id, role, status, joined_at, missed_count |
| join_code_history | The rotating 5-digit codes | group_id, code_hash, issued_at, expires_at, rotated_by, reason |
| membership_applications | People asking to join | group_id, user_id, status, submitted_at, decided_by, decided_at |
| contributions / payments | Money members say they paid | id, group_id, member_id, amount_cents, method, reference, status (pending, confirmed, rejected), proof_file_id |
| payment_reconciliations | Treasurer matching to bank | payment_id, matched_by, bank_reference, notes, decided_at |
| transactions | The confirmed ZAR ledger | id, group_id, kind, amount_cents (+ in, − out), reference, created_at |
| loans / loan_repayments | Loans and their schedule | principal_cents, rate, method, months, status, approved_by |
| guarantors | Who guarantees which loan | loan_id, member_id, amount_cents |
| proposals / votes | Governance | proposal type, closes_at, rule; vote choice (one per member per proposal) |
| payouts / payout_proposals | Money out, needing approvals | amount_cents, approvals (admin + treasurer), status |
| notifications | In-app inbox | user_id, type, title, body, read_at |
| audit_logs | Every sensitive action | actor_id, action, entity, entity_id, before, after, created_at (append-only) |
| idempotency_keys | Stops duplicate money actions | key (unique), user_id, request_hash, response, created_at |
| blockchain_transactions | Fuji testnet records only | group_id, tx_hash, amount_test, from, to, block, confirmations |

Add the rest from the master prompt as each feature is built: identity_documents, contracts, contract_signatures, constitutions, meetings, meeting_attendance, announcements, community_posts, community_reactions, emergency_requests, whatsapp_logs, user_consents, group_invitations, group_roles.

### Database rules

- Store money as whole cents in BIGINT. Never use floating-point numbers for money.
- Keep ZAR tables and Fuji TEST tables separate. Never add them together.
- Use foreign keys, NOT NULL and CHECK constraints (e.g. `amount_cents > 0` on contributions).
- Wrap every money change in a database transaction: the payment row, ledger row and audit row commit together or not at all.
- Make audit_logs append-only: the app's database user can insert but not update or delete.
- Index what screens filter on: group_id, user_id, status, created_at, reference.
- Store only a hash of join codes and passwords, never the plain value.
- Turn on daily automated backups and test restoring one.

## Step 3 — Build the Node.js + Express API

The app already calls these endpoints (see the app's README). Build the API to match them exactly, one feature at a time, testing each against the app before moving on.

### Project layout

```
stokvelx-api/src/
  config/        env loading, database pool
  middleware/    auth (JWT), role checks, rate limiting, idempotency, error handler
  modules/       auth, groups, contributions, vault, loans, community, governance, testnet, notifications
    <module>/    routes.ts, service.ts (business rules), repository.ts (SQL), schema.ts (validation)
  jobs/          join-code rotation, missed-payment checks, reminders
migrations/  seeds/  tests/
```

Use TypeScript, zod (or similar) to validate every request body, helmet and cors, and a rate limiter on login, OTP and join-code verify.

### Build order (matches the app's screens)

| # | Module | Endpoints the app calls |
|---|---|---|
| 1 | Auth | POST /auth/login, POST /auth/logout, GET /auth/session |
| 2 | Groups and join codes | GET /groups/mine, POST /groups/join-code/verify, GET /groups/{id}/join-code, POST /groups/{id}/join-code/rotate |
| 3 | Home and vault | GET /groups/{id}/dashboard, GET /groups/{id}/vault, GET /groups/{id}/transactions?ledger=, POST /groups/{id}/statements |
| 4 | Contributions | GET /groups/{id}/contributions/instructions, POST /groups/{id}/contributions (multipart, Idempotency-Key) |
| 5 | Loans | GET /groups/{id}/loans, POST /groups/{id}/loans/applications (Idempotency-Key) |
| 6 | Community | GET /groups/{id}/community, POST reminders, payment-plans, meeting RSVP |
| 7 | Governance | GET /proposals/{id}, POST /proposals/{id}/votes (Idempotency-Key), GET closed proposals |
| 8 | Pulse | POST react and encourage |
| 9 | Testnet | GET /groups/{id}/testnet/transactions, GET /testnet/transactions/{hash} |

All money in and out of the API is in cents and all dates are ISO-8601.

### Rules the API must enforce (not the app)

- **Passwords:** hash with Argon2id or bcrypt. Never log or return them.
- **Sessions:** short-lived JWT access token plus a refresh token; expire and revoke on logout. Return 401 when expired (the app then shows the login screen).
- **Roles:** check the member's role in that group on every request. Return 403 if not allowed. Only the Administrator approves members and loans; high-value payouts need Administrator + Treasurer.
- **Idempotency:** store each Idempotency-Key with its result. A repeat returns the first result instead of creating a second record.
- **Join codes:** generate on the server as a 5-digit number (10000–99999) from an HMAC of group ID + 5-hour window + a secret salt. Rotate automatically every 5 hours, allow admin rotation, log every rotation, and rate-limit verify attempts.
- **Contributions:** always create as Pending. Only the Treasurer's reconciliation turns one into Confirmed and writes the ledger row.
- **Loans:** recalculate with the same maths as the app's LoanCalculator; run affordability, liquidity and guarantor-exposure checks; never auto-approve.
- **Missed payments:** a daily job moves members through Payment Due → At Risk → Removal Eligible (+7-day grace). Removal is an admin decision; contributed capital is never confiscated automatically.
- **Audit:** write an audit row for every approval, rejection, rotation, reconciliation, payout and role change.

## Step 4 — Connect the app to the API

1. Run the API locally on port 4000.
2. Start the app in live mode: `flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:4000/api` (10.0.2.2 is your computer as seen from the Android emulator; on a real phone use your computer's local IP address.)
3. Go screen by screen: log in → Home → Vault → Contribute → Loans → Community → Vote → Testnet receipt. Fix any field names that don't match the app's models (they are listed in each `fromJson` in `lib/features/*/domain/`).
4. Test the failure cases on purpose: wrong password, expired session (should return to login), airplane mode during a contribution (should show "Waiting to send"), a non-admin trying to rotate the join code (should show "Only the administrator can do this").
5. Keep the demo mode working. It is how you test the app quickly and how widget tests run.

Then build the missing screens (the app shows "opens in the next release" for these today), in this order:

1. Registration and OTP verification
2. Join step 2: profile, ID upload, membership agreement and digital signature
3. Administrator: approve members, approve loans, treasurer reconciliation queue
4. Notification centre
5. Payment history, documents and contracts, statements
6. Settings and security (biometric switch, change password)

## Step 5 — Payments, WhatsApp and Fuji

### Payments (EFT and PayShap)

- StokvelX cannot move bank money by itself. Start with manual EFT/PayShap into the group's bank account, using each member's unique reference, and the Treasurer reconciles in the app.
- Later, sign up with an authorised South African payment provider for verified payment notifications. Build a PaymentProvider interface in the API so providers can be swapped.
- Never mark a payment Confirmed because of a screenshot or a client message. Only reconciliation or a verified provider webhook does that.

### WhatsApp

- Apply for the WhatsApp Business Platform (through Meta or an approved provider) and get message templates approved: contribution reminder, missed payment, member approved or rejected, loan decision, payout, announcement.
- Record each member's consent and preferences in user_consents; log every send in whatsapp_logs.
- Always also create an in-app notification. WhatsApp is never the only place important information appears.

### Avalanche Fuji testnet

- Fuji is a demonstration ledger only: Chain ID 43113, TEST tokens. They are not rand and have no value.
- Keep the wallet private key in a secrets manager on the server, never in the app or Git.
- The API sends and verifies transactions (e.g. with ethers) and stores them in blockchain_transactions. The app only displays them.
- Keep Fuji completely separate from real payment processing.

## Step 6 — Security, POPIA and legal

### Security

- HTTPS everywhere; secrets (database password, JWT keys, WhatsApp token, Fuji key) only in environment variables or a secrets manager.
- ID documents: accept PNG, JPG, WEBP and PDF up to 2 MB; check the real file content, not just the extension; store them in private storage and serve them only through short-lived signed links to people allowed to see them.
- Rate-limit login, OTP and join-code verification; lock accounts after repeated failures.
- Biometrics on the phone are an extra check only; the server still decides who is logged in.

### POPIA (Protection of Personal Information Act)

- Collect only what you need, say why, and get consent where required (e.g. WhatsApp messages, ID checks).
- Let members see and correct their information, and set how long data is kept and when it is deleted.
- Appoint an Information Officer and register them with the Information Regulator.
- Have a plan for reporting a data breach.

### Legal — get professional advice before launch

- Have a lawyer review the group constitution and membership agreement templates, and the digital-signature process.
- Check with an advisor whether loans, interest or service charges, or holding group funds trigger financial-services or credit rules (for example the National Credit Act, or being a registered stokvel with NASASA) for the way StokvelX will operate.
- Write clear terms of use and a privacy policy.

Claude is not a lawyer or financial advisor; treat this list as questions to take to one.

## Step 7 — Test, host and launch

### Testing

- API: automated tests for auth, roles (every 403), join-code expiry, idempotency (same key twice = one record), reconciliation, loan maths, voting and payout approvals. Run them against a real test PostgreSQL database.
- App: keep `flutter test` passing; test on a small Android phone, a standard one, and an iPhone; test with poor signal and airplane mode.
- Money: no action may ever create two records from a double tap or retry.

### Hosting

- Three environments: development (your machine), staging (copy of production with test data), production.
- Host the API and a managed PostgreSQL database in a South African cloud region where possible (personal data stays local, lower latency).
- Turn on automated database backups, point-in-time recovery, uptime monitoring and error alerts.
- Set up CI (e.g. GitHub Actions) to run analysis and tests on every push.

### Launch

1. Pilot with one or two real stokvels you know, using manual EFT and treasurer reconciliation.
2. Fix what they find, then publish to Google Play and the App Store (developer accounts, privacy policy URL, app icon `assets/brand/app_icon_1024.png`, screenshots).
3. Add the payment provider, WhatsApp and the other languages after the pilot works.

## Remember — rules that must never be broken

Tick these off as each one is enforced by the backend and tested.

- [ ] Money is stored and sent as whole cents, never decimals.
- [ ] Rand (ZAR) and Fuji TEST are never mixed in one balance or total.
- [ ] A contribution stays Pending until the Treasurer reconciles it; a screenshot never confirms a payment.
- [ ] Every money action uses an idempotency key; a double tap never creates two records.
- [ ] Roles are checked on the server for every request, not just hidden in the app.
- [ ] Only the Administrator approves members and loans; large payouts need Administrator + Treasurer.
- [ ] Loans are never approved automatically; affordability, liquidity and guarantor limits are checked.
- [ ] A member's contributed capital is never taken automatically when they miss payments.
- [ ] Join codes are 5 digits, generated on the server, rotate every 5 hours, and every rotation is logged.
- [ ] Passwords are hashed; secrets and keys are never in the app or in Git.
- [ ] ID documents are private, checked by real file content, and limited to 2 MB.
- [ ] Every sensitive decision writes an audit log that cannot be edited.
- [ ] Every important event creates an in-app notification, not only a WhatsApp message.
- [ ] No fake success: if something fails, the member sees it and can try again.
- [ ] Database backups run daily and a restore has been tested.
- [ ] Constitution, agreement and loan terms have been reviewed by a lawyer before real money is involved.
