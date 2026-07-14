# Google Play Store Submission Guide

Everything code-side is already prepared:

- App ID: `ca.realmarketco.sudoku` (permanent once published — must never change)
- Release signing wired into `android/app/build.gradle.kts`, reading from
  `android/key.properties` (gitignored)
- Store graphics in `store_assets/`: 512 icon + 1024x500 feature graphic
- Privacy policy at `docs/privacy_policy.html` (needs a public URL)

## Step 1 — Create the signing key (once, ~2 minutes)

The keystore proves every future update comes from you. **If you lose it or
its password, you can still recover via Play App Signing, but keep it backed
up anyway** (e.g. a copy in your password manager or a USB drive — never in
git).

In PowerShell, from the project folder:

```powershell
keytool -genkey -v -keystore $env:USERPROFILE\sudoku-release.jks `
  -keyalg RSA -keysize 2048 -validity 10000 -alias sudoku
```

It asks for a password (pick one and save it) and some name/city questions
(answers don't matter much). Then create `android/key.properties`:

```properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=sudoku
storeFile=C:\\Users\\ballk\\sudoku-release.jks
```

## Step 2 — Swap in real AdMob IDs

Follow `docs/ADMOB_SETUP.md` (4 places: two App IDs, two banner unit IDs).
Do this right before the release build — keep test IDs during development.

## Step 3 — Build the App Bundle

```powershell
flutter build appbundle --release
```

Output: `build\app\outputs\bundle\release\app-release.aab` — this is the
file you upload to Play (not an APK).

## Step 4 — Play Console account ($25 one-time)

1. Go to <https://play.google.com/console> and sign up.
2. Choose **personal** or **organization** account. Personal is simpler;
   organization requires a D-U-N-S business number.
3. Identity verification can take a few days.
4. **Important for personal accounts created after Nov 2023:** Google
   requires your app to run a **closed test with at least 12 testers for 14
   days** before you're allowed to publish to production. Plan for this —
   friends/family with Android phones count.

## Step 5 — Create the app and fill in the listing

Play Console → Create app → name "Sudoku", app (not game category-wise it's
Game > Puzzle), free.

Dashboard tasks to complete:

| Task | What to enter |
|------|---------------|
| App access | All functionality available without login |
| Ads | **Yes, contains ads** (banner) |
| Content rating | Fill questionnaire honestly → rated Everyone |
| Target audience | 13+ (avoids extra child-directed requirements) |
| News app | No |
| Data safety | Data collected by third party (AdMob): Device/other IDs and App interactions, for Advertising; not shared by you; can't be deleted by user request. Mirror what the privacy policy says. |
| Privacy policy | The public URL of privacy_policy.html |
| Store listing | Short + full description, 512 icon, feature graphic, at least 2 phone screenshots |

Screenshots: run the app on a phone/emulator and screenshot the home screen,
a game in progress (with notes showing), and the stats page. Play accepts
16:9 or 9:16, 320-3840px.

## Step 6 — Upload and roll out

1. Testing → Internal testing → Create release → upload the .aab.
2. When prompted, accept **Play App Signing** (Google keeps a re-signing
   key — this is the safety net if the local keystore is ever lost).
3. Add testers (their Gmail addresses), share the opt-in link.
4. After the 14-day closed test requirement is met → Production → Create
   release → roll out. First review typically takes 1-7 days.

## Version bumps for updates

Each upload needs a higher build number. In `pubspec.yaml`:
`version: 1.0.0+1` → `1.0.1+2` (the number after `+` must always increase).
