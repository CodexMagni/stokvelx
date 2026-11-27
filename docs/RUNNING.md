# Running StokvelX on your computer and phone

You need **three terminals** open at the same time (VS Code: Terminal → New Terminal, three times).

| Terminal | Folder | Runs |
|---|---|---|
| 1 | `stokvelx-api` | the database |
| 2 | `stokvelx-api` | the API (shows the SMS codes) |
| 3 | `stokvelx` | the app on your phone |

## First time only

Already done on this computer — skip unless you set up a new one.

```
cd "C:\Users\phath\Music\Project Potfoilo\stokvelx-api"
npm install
copy .env.example .env        (then fill in every CHANGE_ME and empty secret)
npm run db:local              (leave running, then in another terminal:)
npm run db:setup
npm run migrate
npm run seed
```

## Every time

### Terminal 1 — database (leave it running)

```
cd "C:\Users\phath\Music\Project Potfoilo\stokvelx-api"
npm run db:local
```

Wait for: `PostgreSQL is running on port 5433.`

### Terminal 2 — API (leave it running)

```
cd "C:\Users\phath\Music\Project Potfoilo\stokvelx-api"
npm run migrate
npm run dev
```

`npm run migrate` only does something after an update; it is safe to run every time.
Check it works: open http://localhost:4000/api/health in your browser → `{"ok":true}`.

### Terminal 3 — app on your phone (USB cable)

1. Plug in the phone with **USB debugging** on (Settings → Developer options).
2. Connect the phone to the API through the cable:

   ```
   %LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe reverse tcp:4000 tcp:4000
   ```

   Repeat this whenever you unplug the phone or restart the computer.
3. Start the app:

   ```
   cd "C:\Users\phath\Music\Project Potfoilo\stokvelx"
   flutter run --dart-define=API_BASE_URL=http://localhost:4000/api
   ```

While it runs: `r` reloads your code changes, `R` restarts the app, `q` quits.
After changing Android settings or adding a package, quit with `q` and run it again.

**Android emulator instead of a phone:** skip step 2 and use
`flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api`.

## Using it

- **Create an account:** Welcome → Create an account → fill in the form → Create account.
  The 6-digit code appears in **Terminal 2**, e.g.
  `[dev SMS to +2772*****11] Your StokvelX code is 106035.` Type it into the app.
  (No real SMS is sent until an SMS provider is set up.)
- **Demo account** (has a [DEMO] group with data): `082 456 7890` / `Phathutshedzo@23`.

## Stopping

Press `q` in Terminal 3, then `Ctrl+C` in Terminal 2 and Terminal 1. Your data is kept for next time.

## When something goes wrong

| You see | Do this |
|---|---|
| "You're offline or the connection dropped" | Check Terminals 1 and 2 are running and http://localhost:4000/api/health works. Run the `adb reverse` command again. Make sure you started the app with `API_BASE_URL=http://localhost:4000/api`. |
| "PostgreSQL did not start" | Make sure no other Terminal 1 is already running it. Close all terminals and try again; the log printed under the message says why. |
| `flutter devices` doesn't list the phone | Re-plug the cable, accept "Allow USB debugging" on the phone, choose "File transfer" mode. |
| "That code is not right" | Use the newest code in Terminal 2. After 5 wrong tries ask for a new code (wait for the 60 s countdown). |
| "Too many attempts" | Wait a few minutes; this protects real users from guessing. |
| Demo password refused | `npm run demo:password` in `stokvelx-api` (development database only). |

## Checks before committing

```
cd stokvelx-api  →  npm run lint   and   npm test
cd stokvelx      →  flutter analyze   and   flutter test
```

The tests use their own throwaway database, so Terminals 1 and 2 are not needed for them.
