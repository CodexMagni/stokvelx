# Running StokvelX on your computer and phone

You need **two terminals** (VS Code: Terminal → New Terminal, twice).

| Terminal | Folder | Runs |
|---|---|---|
| 1 | `stokvelx-api` | database + API + phone connection (shows the sign-up codes) |
| 2 | `stokvelx` | the app on your phone |

## First time only

Already done on this computer — skip unless you set up a new one.

```
cd "C:\Users\phath\Music\Project Potfoilo\stokvelx-api"
npm install
copy .env.example .env        (then fill in every CHANGE_ME and empty secret)
npm run db:local              (leave running, then in another terminal:)
npm run db:setup
npm run migrate
npm run seed                  (then stop db:local with Ctrl+C)
```

## Every time

1. **Plug in the phone** with USB debugging on.

2. **Terminal 1 — start the backend** (leave it running):

   ```
   cd "C:\Users\phath\Music\Project Potfoilo\stokvelx-api"
   npm run start:local
   ```

   It starts the database, updates its tables, connects the phone over USB and
   starts the API. Wait for **Ready.** If it says the phone was not found, plug
   it in: it connects by itself within a few seconds.

3. **Terminal 2 — start the app:**

   ```
   cd "C:\Users\phath\Music\Project Potfoilo\stokvelx"
   flutter run --dart-define=API_BASE_URL=http://localhost:4000/api
   ```

   Always include the `--dart-define=API_BASE_URL=…` part. While it runs: `r` reloads code
   changes, `R` restarts the app, `q` quits.

**Android emulator instead of a phone:** use `API_BASE_URL=http://10.0.2.2:4000/api`.

## Using it

- **Create an account:** Welcome → Create an account → fill in the form → Create account.
  The 6-digit code appears in **Terminal 1**, e.g.
  `[dev SMS to +2772*****11] Your StokvelX code is 106035.` Type it into the app.
  (No real SMS is sent until an SMS provider is set up.)
- **Demo account** (has a [DEMO] group with data): `082 456 7890` / `Phathutshedzo@23`.

## Stopping

Press `q` in Terminal 2, then `Ctrl+C` in Terminal 1 (it stops the API and the database). Your data is kept for next time.

## When something goes wrong

| You see | Do this |
|---|---|
| "You're offline or the connection dropped" | Terminal 1 must still be running and show **Ready.** — check http://localhost:4000/api/health in a browser. Make sure you started the app with `API_BASE_URL=http://localhost:4000/api` (quit with `q` and run it again if not). |
| Login says the number or password is wrong | The account may not exist yet: if Create account never got past "You're offline", nothing was saved. Create the account again while Terminal 1 is running. |
| "Port 4000 is already in use" | Another copy of the backend is running (another terminal). Close it, then run `npm run start:local` again. |
| "PostgreSQL did not start" | Close every terminal and run `npm run start:local` again; the log printed under the message says why. |
| `flutter devices` doesn't list the phone | Re-plug the cable, accept "Allow USB debugging" on the phone, choose "File transfer" mode. |
| "That code is not right" | Use the newest code in Terminal 1. After 5 wrong tries ask for a new code (wait for the 60 s countdown). |
| "Too many attempts" | Wait a few minutes; this protects real users from guessing. |
| Demo password refused | `npm run demo:password` in `stokvelx-api` (development database only). |

## Checks before committing

```
cd stokvelx-api  →  npm run lint   and   npm test
cd stokvelx      →  flutter analyze   and   flutter test
```

The tests use their own throwaway database, so Terminals 1 and 2 are not needed for them.
