# Irish Radio

Flutter app for **Irish Radio** — live 24/7 streaming radio (Android, iOS, web).
A port of the original Expo / React Native app.

## Features
- One-tap live stream with pulsing play button, LIVE indicator and equalizer
- Background playback with notification / lock-screen controls
- Two ad slots (top banner + bottom card) fed remotely from Vercel
- Optional analytics (installs, listens, impressions, clicks) via the API server

## Run
```
flutter pub get
flutter run
```

## Build
```
flutter build apk --release      # installable APK
flutter build appbundle          # Play Store
flutter build web
```

## Play Store release
1. Put the upload keystore in `android/` (e.g. `android/upload-keystore.jks`).
2. Copy `android/key.properties.example` to `android/key.properties` and fill in
   the alias and passwords. Both files are git-ignored — never commit them.
3. Raise `version:` in `pubspec.yaml` (the number after `+` must go up every upload).
4. `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`

Without `key.properties` the release build is signed with the debug key, which
Google Play rejects.

## Ads (no app update needed)
Ads come from `https://irish-radio-ads.vercel.app/ads.json`, maintained in
[irish-radio-ads](https://github.com/arvindverma63/irish-radio-ads).
Edit `public/ads.json` there and push — installed apps show the new ad within ~5 minutes.

## Configuration (`lib/constants/radio.dart`)
| Setting | How to change |
|---|---|
| Stream URL, station name, tagline | edit `lib/constants/radio.dart` |
| Ads feed URL | `--dart-define=ADS_URL=https://.../ads.json` (default: Vercel feed) |
| Analytics API | `--dart-define=API_DOMAIN=your-api-domain.com` (off when unset) |

## Project layout
```
lib/
  main.dart                  app start, background audio init
  screens/radio_screen.dart  the main screen
  widgets/                   play button, equalizer, ad banners
  services/                  radio player, ad feed + analytics, device id
  constants/                 colors, stream + ads config
```
