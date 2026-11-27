# StokvelX — Create Account Prompt

*Nov 27, 2026*

## Goal and what already exists

**Goal:** a real person can open the app, tap Create an account, enter their own details, verify their mobile number with a 6-digit code, and land on Home, logged in. Their account is stored in PostgreSQL. They can then log out and log in again with the same details. It must fully work against the real API and database — no mock data, no fake success.

### Already in stokvelx-api/ (read the code; don't rebuild what works)

| Piece | Where | Behaviour |
|---|---|---|
| POST /api/auth/register | src/modules/auth/routes.ts, service.ts | Body `{ fullName, email, phone, password }` → 201 `{ userId, otpSentTo }`. Creates user (status pendingVerification) + profile, issues a verifyPhone OTP, audits. Re-registering an unverified number updates it; an active number or email → 409. |
| POST /api/auth/otp/verify | same | `{ phone, code }` (6 digits) → activates the user and returns a session `{ token, expiresAt, refreshToken, user }`. Wrong code → 422; 5 wrong tries locks the code. |
| POST /api/auth/otp/resend | same | `{ phone }` → `{}`; rate-limited. |
| POST /api/auth/login | same | Unverified users get 403 "Verify your mobile number first". |
| Validation | schema.ts | fullName 2–120, email lower-cased, SA mobile normalised to +27…, password 8–128. |
| Tables | migrations/…_core.ts | users, user_profiles, OTP table, auth_sessions, audit_logs. |
| SMS | provider interface | SMS_PROVIDER=console prints the code in the API terminal (development only). |

**Already in stokvelx/ (the app):** Welcome screen with a "Create an account" button that currently only shows a "next release" message; Login screen; HttpAuthRepository; SessionController and router auth guard; design system widgets; normaliseSaMobile in lib/core/formatting/phone.dart.

## The full sign-up flow

1. Welcome → Create an account.
2. Create account screen: full legal name, email, SA mobile number, password, confirm password, optional profile photo, tick to accept the Terms of Use and Privacy Policy.
3. Tap Create account → the app validates on the device, then calls POST /auth/register.
4. Success → Verify your number screen: "We sent a 6-digit code to +27 82…". The code arrives by SMS (in development: printed in the API terminal).
5. The user types the code → the app calls POST /auth/otp/verify automatically when 6 digits are in.
6. Success → the app stores the session securely, uploads the profile photo if one was chosen, and goes to Home (empty state: "Create a stokvel" / "Join with a code").
7. If the user leaves before verifying and later tries to log in, the login screen shows "Verify your mobile number first" with a button that resends the code and opens the Verify screen.
8. If the number already has an account → "An account with this mobile number already exists" with buttons Log in and Forgot password?.

Every step writes to PostgreSQL through the API; nothing is kept only on the phone except the session token (in secure storage).

## App screens to build (stokvelx/)

Use the StokvelX design system (dark theme, SxTopBar, SxTextField, SxButton, SxNoticeBanner, violet primary, lime accents), the feature folder lib/features/auth/, and put every piece of text in lib/l10n/app_en.arb.

### 1. Create account screen — register_screen.dart, route /register

| Field | Rules shown on the device (must match the API) |
|---|---|
| Full legal name | Required, 2–120 characters after trimming. |
| Email | Required, valid email, saved lower-case. |
| SA mobile number | +27 prefix shown; accepts 082 456 7890, 0824567890, +27 82 456 7890; must start with 6, 7 or 8 after the code; uses normaliseSaMobile. |
| Password | 8–128 characters, at least one letter and one number; show/hide toggle; a simple strength hint. |
| Confirm password | Must match. |
| Profile photo | Optional; camera or gallery; JPG/PNG/WEBP ≤ 2 MB; round preview; can remove. |
| Terms + Privacy | Required tick box with links to the two documents (placeholder URLs from config until the real pages exist — say so in the report). |

- Create account button shows a spinner and ignores extra taps while the request runs.
- Map API errors to clear messages under the form: 409 (number or email already used, with Log in / Forgot password? buttons), 422 (field errors next to the field), 429 ("Too many attempts, try again in a few minutes"), network error ("You're offline… Try again").
- Link at the bottom: "Already have an account? Log in".

### 2. Verify your number screen — verify_phone_screen.dart, route /verify-phone

- Shows the masked number from otpSentTo, and a "Change number" link back to the form (details kept).
- Six code boxes like the join-code input (one hidden numeric field, paste and SMS autofill via AutofillHints.oneTimeCode), auto-submit at 6 digits.
- Resend code disabled for 60 seconds with a countdown, then calls /auth/otp/resend.
- Messages for wrong code (with attempts left if the API returns it), expired code, locked code ("Ask for a new code"), and network errors.
- On success: save the session (token and refresh token) in secure storage via SessionController, upload the photo if chosen (PUT /me/photo), then the router takes the user to Home.

### 3. Wiring

- Welcome: "Create an account" → /register. Login: "Create an account" link → /register.
- Login: when the API answers 403 "Verify your mobile number first", show a Verify now button that calls resend and opens /verify-phone.
- Router: /register and /verify-phone are public routes; a signed-in user who opens them is sent to Home.
- AuthRepository gets register(...), verifyPhone(...), resendCode(...), uploadPhoto(...); implement them in HttpAuthRepository and (for widget tests only) MockAuthRepository.
- Session.fromJson must read and store refreshToken; the API client should refresh the access token on 401 once before logging the user out.

## API and PostgreSQL changes (stokvelx-api/)

Add these with a new Knex migration (never edit the existing core migration), tests and openapi.yaml updates.

1. **Password rule:** require at least one letter and one number in registerSchema and resetSchema (keep 8–128). Same message in the app.
2. **Consent:** registration body gets acceptedTermsVersion and acceptedPrivacyVersion (strings, required). Store them in user_consents (user_id, kind, version, accepted_at, ip, user_agent) in the same transaction as the user. Reject registration without them (422).
3. **Profile photo:** PUT /api/me/photo (auth required, multipart photo): JPG/PNG/WEBP checked by real content, ≤ 2 MB, stored privately, saves user_profiles.photo_url as an internal key; served only through short-lived signed URLs in user.photoUrl. DELETE /api/me/photo removes it.
4. **Attempts left:** /auth/otp/verify errors include `{ message, attemptsLeft }` when known.
5. **Login for unverified users:** keep 403, and add `code: "phoneNotVerified"` plus the masked phone.
6. **Stale sign-ups:** a daily job deletes pendingVerification users older than 7 days (and their profile and OTPs), audited.
7. **Rate limits:** register, verify and resend limited per IP and per phone number; 429 with a clear message.
8. Never log passwords, OTP codes (outside the dev console provider), tokens or full phone numbers.

Check the database after a sign-up and show: one users row with an argon2id hash, status active after verification, phone_verified_at set, one user_profiles row, consent rows, and audit rows user.registered and user.phoneVerified.

## Change the demo password

The development demo account (082 456 7890) must use the password **Phathutshedzo@23** instead of the previous demo password.

1. In the dev seed, change the default to Phathutshedzo@23. SEED_PASSWORD in .env still overrides it.
2. `npm run demo:password`: only when NODE_ENV is development and the database name ends in _dev, re-hashes Phathutshedzo@23 with argon2id, updates the demo user's password_hash, clears lockout, revokes old sessions, writes an audit row.
3. Update every place the old password is written: both READMEs, docs/, tests, the seed's console message.
4. Confirm the new password passes the new rule (letters + numbers).
5. Prove the old one is gone with a grep across both projects (excluding node_modules).

This password is for the local demo account only. It must never exist in staging or production.

## Tests, real run-through and report

### Automated tests (all must pass)

- **API:** register → verify → session; duplicate active phone (409) and email (409); re-register unverified number; weak password (422); missing consent (422); wrong code with attemptsLeft; 5 wrong codes lock; resend rate limit (429); login before verifying (403 phoneNotVerified); photo upload type/size checks; stale sign-up cleanup job; consent rows written; demo-password script refuses outside _dev.
- **App widget tests (mock repository):** every field's validation message; confirm-password mismatch; terms box required; button disabled while loading (double tap = one call); 409 shows Log in / Forgot password buttons; OTP auto-submit, resend countdown, wrong-code message; Login → Verify now.
- **Commands:** npm run lint, npm test, flutter analyze, flutter test.

### Real run-through with PostgreSQL

1. Terminal 1 `npm run db:local`; terminal 2 `npm run migrate` then `npm run dev`; terminal 3 `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api` on an emulator.
2. Create an account with a new number (e.g. 073 000 0001), read the code from the API terminal, verify, land on Home's empty state.
3. Show the database rows listed above.
4. Log out, log in again with the same number and password. Then log in by email.
5. Try the same number again on Create account → 409 message with Log in button.
6. Log in as the demo user with 082 456 7890 / Phathutshedzo@23 → works; old password → fails.

If an emulator can't be started, run the same steps against the API with curl and say clearly that the on-device part is still to be done.

### Report

```
## Create Account report
Done:             screens, endpoints, migration, scripts
Checks run:       commands + pass/fail counts
Real run-through: what you did and what the database shows
Demo password:    script output + grep result
Not done / risks:
```

Reminder: real users only receive codes by SMS once a real SMS provider is set up; with SMS_PROVIDER=console the code only appears in the API terminal.
