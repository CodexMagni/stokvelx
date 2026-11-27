# StokvelX (Flutter)

**Your Money. Your Community. Your Rules.**

The StokvelX mobile app for Android and iOS, built from the *StokvelX — UI Build Prompt* and the approved design canvas. This release covers the design system, navigation and 12 screens, all wired to repository interfaces with a mock backend. A live Node.js API can be plugged in without changing any widget.

## Run it

You need Flutter 3.27 or newer (`flutter --version`).

```bash
# 1. Generate the android/ and ios/ folders and apply native settings
#    (fingerprint permission, FragmentActivity, Face ID text)
bash tool/setup_platforms.sh

# 2. Run with demo data (developers only — no API needed)
flutter run --dart-define=USE_MOCK_API=true

# 3. Checks
flutter analyze
flutter test
```

`flutter pub get` generates the localisation code into `lib/l10n/gen/` from `lib/l10n/app_en.arb`.

### Backend

The API and database live in the sibling folder `../stokvelx-api` (see its
README: `npm run db:local`, `db:setup`, `migrate`, `seed`, `dev`). With the dev
seed loaded, log in with 082 456 7890 / Phathutshedzo@23 (local demo account only).

### Mock vs live API

| Mode | Command |
| --- | --- |
| Live API (default) | `flutter run --dart-define=API_BASE_URL=https://api.yourdomain.co.za/api` (defaults to `http://10.0.2.2:4000/api`, your computer as seen from the Android emulator) |
| Mock (developers/tests only) | `flutter run --dart-define=USE_MOCK_API=true` |

Release builds refuse to start in mock mode (check in `lib/main.dart`), so real users can never see demo data. The switch lives in `lib/core/di/providers.dart`. Every repository has a `Mock…` and an `Http…` implementation behind one interface. In tests you can swap any of them with a single `overrideWithValue`.

**Mock login:** any valid SA mobile number (e.g. `082 456 7890`) and any password of 8+ characters. The password `wrongpass` shows the rejected-login state. **Mock join code:** `48217`.

## What's in the box

```
lib/
  core/
    theme/        colours, type scale, spacing, ThemeData (no hex/sizes in screens)
    formatting/   formatZar (R5,200.00 / −R9,000.00 / +R500.00), formatTest, SA phone validation, dates
    widgets/      SxButton, SxCard, SxPill, SxAvatar, SxSectionHeader, SxTransactionTile,
                  SxStatTile, SxTextField, SxSegmentedTabs, SxChipGroup, SxProgressBar,
                  SxTopBar, SxNoticeBanner, SxIconButton, MoneyText, brand assets, async states
    router/       go_router with StatefulShellRoute + bottom bar with the centred Contribute button
    state/        session (auth guard), selected group, privacy toggle, offline contribution queue
    network/      Dio client, error mapping, idempotency keys
    di/           repository providers (mock ↔ HTTP switch)
  features/<feature>/{domain,data,presentation}
    auth          Splash, Welcome, Log in, Join a group (step 1)
    home          Home dashboard
    vault         Vault + rotating join code
    contribute    Contribute (PayShap / EFT, reference, proof upload)
    loans         Loans + live calculator (pure Dart LoanCalculator)
    community     Members, accountability, meeting
    governance    Vote on a proposal
    more          Profile + menu + log out
    testnet       Avalanche Fuji testnet receipt
  l10n/           app_en.arb (all UI text), labels for enums and errors
test/
  unit/           formatZar, LoanCalculator, SA phone validation
  widget/         privacy toggle, contribute double-tap guard, join-code input
```

## Rules the code enforces

- **Money is integer cents** everywhere; all rand on screen goes through `MoneyText`, so the eye button on Home hides every amount app-wide (persisted).
- **ZAR and TEST never mix.** Fuji TEST balances are separate fields, amber-labelled, formatted with `formatTest`, and the Vault has separate Verified / Pending / Testnet tabs.
- **Pending means pending.** Submitting a contribution always creates a *Pending* record; uploading proof never changes status on the device.
- **Double-tap safe.** Money actions disable while running and send an `Idempotency-Key`; the mock backend honours it the same way the API should.
- **Offline-safe contributions.** If the network drops, the submission is stored on the device and resent with the same key (pull to refresh on Home, or tap *Try again*).
- **Roles:** the UI hides actions a role can't use (e.g. *Rotate now* for non-admins), but the backend is the authority. A 403 shows “Only the administrator can do this.”
- **No fake success:** every action shows loading → success or an error with *Try again*.

## Not built yet (shown honestly in the app)

These open a short “opens in the next release” message rather than pretending to work:

- Registration, forgot-password/OTP, join step 2 (profile, ID upload, agreement signing)
- Notification centre, send money, request payout, reports, statements download, settle early, guarantor picker, member search, meeting agenda, public stokvel marketplace, testnet receipt PDF
- More-menu destinations (profile, payment history, documents, settings, security, help)
- isiZulu, isiXhosa, Sesotho, Setswana, Tshivenda and Afrikaans translations (strings are ready in ARB; add `app_zu.arb` etc.)
- Offline caching of Home/Vault data for viewing without signal (contribution queueing *is* done)

## Notes for the backend team

Endpoints the HTTP repositories call (all JSON, money in cents, ISO-8601 dates):

| Method | Path |
| --- | --- |
| POST | `/auth/login` · `/auth/logout` · GET `/auth/session` |
| GET | `/groups/mine` · `/groups/{id}/dashboard` · `/groups/{id}/vault` · `/groups/{id}/transactions?ledger=verifiedZar\|pendingZar` |
| POST | `/groups/join-code/verify` · `/groups/{id}/join-code/rotate` · GET `/groups/{id}/join-code` |
| GET/POST | `/groups/{id}/contributions/instructions` · `/groups/{id}/contributions` (multipart, `Idempotency-Key`) |
| GET/POST | `/groups/{id}/loans` · `/groups/{id}/loans/applications` (`Idempotency-Key`) |
| GET/POST | `/groups/{id}/community` · `/groups/{id}/members/{mid}/reminders` · `/payment-plans` · `/groups/{id}/meetings/{mtid}/rsvp` |
| GET/POST | `/proposals/{id}` · `/proposals/{id}/votes` (`Idempotency-Key`) · `/groups/{id}/proposals?status=closed` |
| GET | `/groups/{id}/testnet/transactions` · `/testnet/transactions/{hash}` |
| POST | `/groups/{id}/pulse/{pid}/react` · `/encourage` · `/groups/{id}/statements` |

The loan calculator in `features/loans/domain/loan_calculator.dart` documents the flat and reducing-balance maths; the backend must recalculate and stay the source of truth.

## App icon

`assets/brand/app_icon_1024.png` is the launcher icon (V/X mark on surface2). Use it with `flutter_launcher_icons` or Xcode / Android Studio's asset tools.
