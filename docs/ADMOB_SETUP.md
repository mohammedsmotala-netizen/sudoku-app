# AdMob Setup Guide — swapping test IDs for real ones

The app currently uses Google's shared **test** IDs everywhere. Ads work in
development, but earn nothing. Before release, create your own AdMob account
and replace the IDs in the four places below.

**Important:** keep the test IDs while developing and testing. Clicking or
even repeatedly loading your own *real* ads violates AdMob policy and can get
the account suspended before you ever launch. Swap in real IDs only when
building the release version.

## Part 1 — Create the AdMob account (once)

1. Go to <https://admob.google.com> and sign in with your Google account.
2. Complete the sign-up (country: Canada, accept the terms).
3. Later (before payouts) AdMob will ask you to verify your address and add
   payment details — you don't need this to get the IDs.

## Part 2 — Register the Android app

1. In AdMob: **Apps → Add app → Android**.
2. "Is the app listed on a supported app store?" → **No** (it isn't published
   yet). Enter app name: `Sudoku`.
3. AdMob shows the **App ID** — looks like `ca-app-pub-1234567890123456~1234567890`
   (note the `~`). Copy it.
4. Paste it in [android/app/src/main/AndroidManifest.xml](../android/app/src/main/AndroidManifest.xml),
   replacing the value marked with the `TEST App ID` comment:
   `com.google.android.gms.ads.APPLICATION_ID`.
5. Still in AdMob, open the app → **Ad units → Add ad unit → Banner**.
   Name it e.g. `sudoku-banner-android`. Copy the **ad unit ID** — looks like
   `ca-app-pub-1234567890123456/9876543210` (note the `/`).
6. Paste it in [lib/widgets/ad_banner.dart](../lib/widgets/ad_banner.dart) as
   `androidBannerAdUnitId`.

## Part 3 — Register the iOS app

Repeat Part 2 choosing **iOS**:

1. The iOS **App ID** (`~`) goes in [ios/Runner/Info.plist](../ios/Runner/Info.plist)
   under the key `GADApplicationIdentifier` (marked with a TEST comment).
2. The iOS banner **ad unit ID** (`/`) goes in
   [lib/widgets/ad_banner.dart](../lib/widgets/ad_banner.dart) as
   `iosBannerAdUnitId`.

## The four places, at a glance

| # | File | What goes there | ID shape |
|---|------|-----------------|----------|
| 1 | `android/.../AndroidManifest.xml` | Android **App ID** | `ca-app-pub-…~…` |
| 2 | `ios/Runner/Info.plist` | iOS **App ID** | `ca-app-pub-…~…` |
| 3 | `lib/widgets/ad_banner.dart` | Android **banner unit ID** | `ca-app-pub-…/…` |
| 4 | `lib/widgets/ad_banner.dart` | iOS **banner unit ID** | `ca-app-pub-…/…` |

App IDs (`~`) identify the app to the AdMob SDK at startup; ad unit IDs (`/`)
identify the specific banner slot. Mixing them up is the most common cause of
"ads don't load".

## After swapping

- New ad units can take a few hours (up to ~24h) to start serving real ads —
  blank banners at first are normal.
- To keep testing safely with real IDs in place, add your phone as a test
  device: run the app once, find the `Use RequestConfiguration...` line with
  your device ID in the logs, and register it in AdMob → Settings → Test
  devices.
- The privacy policy (docs/privacy_policy.html) must be hosted at a public
  URL and linked in both store listings — GitHub Pages is a free option.
