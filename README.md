# PharmaCash — mobile (Android & iOS)

Flutter app for PharmaCash staff and owners: sign in, pick the branch you're
working at today, and (for admins) manage the team and branches. It talks to
[pharma-cash-server](https://github.com/Pavantext/pharma-cash-server) in its
**mobile token mode** and has the same features, flows, look ("Apothecary
slip") and languages (English, ಕನ್ನಡ, తెలుగు) as the web client.

Customer credits ("rupees") arrive with the next server update; the Home
screen already has the slot for them.

## Stack

| Layer      | Packages                                                  |
| ---------- | --------------------------------------------------------- |
| UI         | Flutter Material 3 with a custom design system            |
| State      | `flutter_bloc` / `bloc`, `equatable`, `provider`          |
| Navigation | `go_router` (route guards in `lib/routing`)               |
| HTTP       | `dio` with an auth interceptor                            |
| Storage    | `flutter_secure_storage` (refresh token), `shared_preferences` (language) |
| i18n       | `flutter_localizations`, `intl`, `flutter gen-l10n`       |
| Other      | `google_sign_in`, `share_plus`, `url_launcher`, `package_info_plus` |

Requires Flutter 3.44+ (Dart 3.12).

## Getting started

```sh
flutter pub get          # also generates lib/l10n/generated
cp config/dev.example.json config/dev.json   # edit API_BASE_URL if needed
flutter run --dart-define-from-file=config/dev.json
```

### Build-time settings (`--dart-define`)

| Key                       | Default                                              | Meaning |
| ------------------------- | ---------------------------------------------------- | ------- |
| `API_BASE_URL`            | Android emulator `http://10.0.2.2:8000/api/v1`, everything else `http://localhost:8000/api/v1` | PharmaCash API incl. `/api/v1` |
| `GOOGLE_SERVER_CLIENT_ID` | empty (Google button hidden)                         | Google OAuth **web** client ID |

On a **real phone**, use your computer's LAN address (e.g.
`http://192.168.1.20:8000/api/v1`) and start the API with
`--host 0.0.0.0`. Plain HTTP is only allowed in debug builds
(`android/app/src/debug/AndroidManifest.xml`, iOS `NSAllowsLocalNetworking`);
release builds need HTTPS.

### Quick visual check in Chrome

```sh
flutter build web --release --dart-define=API_BASE_URL=http://localhost:8000/api/v1
cd build/web && python -m http.server 5180
```

Then open <http://localhost:5180>. The server must list
`http://localhost:5180` in `CORS_ORIGINS`. (The web build is only for QA; it
keeps the refresh token in browser storage, so don't ship it — the real web app
is pharma-cash-client.)

## How sign-in works on the phone

- `POST /auth/login` / `POST /auth/google` return an access token (15 min) and
  a refresh token. The **access token lives only in memory**; the **refresh
  token is written to the Keychain (iOS) / Keystore-backed storage (Android)**
  the moment it arrives (`lib/api/auth/token_store.dart`).
- On launch the app swaps the saved refresh token for a new session
  (`SessionController.restore`). Offline → the splash offers a retry and the
  token is kept; rejected → it's deleted and you see the login screen.
- `AuthInterceptor` adds the bearer token. On `401 token_expired` it runs **one**
  refresh for all waiting requests (`TokenRefresher`) and replays them — the
  server ends the whole session if a refresh token is ever reused. Any other
  401 (revoked, account turned off) signs out locally.
- Logout sends the refresh token to `/auth/logout` and wipes local tokens even
  if the phone is offline.

## Google sign-in setup

1. In Google Cloud Console create OAuth clients: **Web** (its ID is the
   `GOOGLE_SERVER_CLIENT_ID`), **Android** (package `com.pharmacash.app` + the
   SHA-1 of your signing key: `keytool -list -v -keystore <keystore>`), and
   **iOS** (bundle ID `com.pharmacash.app`).
2. iOS: add the iOS client's *reversed client ID* as a URL scheme in
   `ios/Runner/Info.plist` (`CFBundleURLTypes`) and `GIDClientID` per the
   `google_sign_in_ios` README.
3. Put all three client IDs in the server's `GOOGLE_CLIENT_IDS`.
4. Run with `--dart-define=GOOGLE_SERVER_CLIENT_ID=<web client id>`.

## Project structure

```
lib/
  api/            Dio client, feature APIs (auth, users, branches), interceptor, token storage
  app/            root widget, theme, AppSession (router listens), SessionController, Google
  bloc/<feature>/ one Bloc/Cubit per feature, state in part files
  l10n/           app_en.arb, app_kn.arb, app_te.arb (+ generated/)
  models/         immutable DTOs (Equatable, fromJson/toJson)
  routing/        route paths, guards (next_route.dart), go_router setup
  ui/core/        design_system (tokens), components (Slip, Ticket, SealStamp, …), scaffold
  ui/screens/     auth (splash, login, change password, branch picker), home, me, team, branches
  utils/          pure helpers: phone, validation, people, setup checklist, temp passwords, messages
test/             unit tests (helpers, l10n parity, error mapping, routing, session refresh) + widget smoke test
```

The ARB files were generated from the web client's message files
(`src/lib/i18n/messages/*.ts`); keep both in sync when adding strings.

## Checks

```sh
flutter analyze      # strict lints from analysis_options.yaml
flutter test
```

## Builds

```sh
flutter build apk --release --dart-define-from-file=config/prod.json
flutter build appbundle --release --dart-define-from-file=config/prod.json
flutter build ipa --release --dart-define-from-file=config/prod.json   # macOS + Xcode
```

Release signing isn't configured yet (Android currently signs release builds
with the debug key). Fonts (Fraunces, Anek, IBM Plex Mono) are bundled under
the SIL Open Font License — see `assets/fonts/OFL-*.txt`.
