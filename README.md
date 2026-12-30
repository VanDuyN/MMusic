# MMusic

[![CI](https://github.com/VanDuyN/MMusic/actions/workflows/ci.yml/badge.svg)](https://github.com/VanDuyN/MMusic/actions/workflows/ci.yml)

A music streaming app for Android and iOS, written in Flutter, with its own
REST API: [mmusic-backend](https://github.com/VanDuyN/mmusic-backend).

It started in 2024. In December 2026 it was rebuilt from the inside: one
architecture, one state-management library, a real backend, and tests, with the
original look of the screens kept.
[CHANGELOG.md](CHANGELOG.md) has the details.

## What it does

- **Listen**: streaming with background playback and controls in the
  notification and on the lock screen; seek, shuffle, repeat, lyrics that follow
  the music, a mini player on every tab. A sleep timer. A queue you can reorder, "play next" and
  "add to queue"; the last one is back, paused where it was, when the app starts
  again with a connection.
- **Browse**: popular albums, genres, suggestions by what you listen to,
  artists and all songs. Search by song or artist, with or without Vietnamese
  accents; the server searches and sends more songs as you scroll. Without a
  connection the lists from the last visit show, and are searched on the phone;
  playing a song needs the network.
- **Your library**: favourites and playlists, kept in your account; recently
  played songs, kept on the phone and shared with your other devices.
- **Share** a song or a playlist as a link; a playlist can be made private again.
- **Account**: sign up, log in, change name or password, delete the
  account. A new password logs the other devices out.
- **Vietnamese and English**, following the phone's language.
- Every screen that loads something has a loading, an empty and an error state
  with a retry button.

## Screenshots

> TODO: none have been taken yet.

## Run it

You need Flutter 3.47 or newer and, for the backend, Node 22.16 or newer.

**1. The backend**, in its own terminal:

```sh
git clone https://github.com/VanDuyN/mmusic-backend
cd mmusic-backend
npm ci
npm run dev
```

It fills itself with a demo catalogue and a demo account; the login is in its
`.env.example`, or sign up in the app.

**2. The app**, on an Android emulator or an iOS simulator:

```sh
git clone https://github.com/VanDuyN/MMusic
cd MMusic
flutter pub get
flutter run
```

### On a phone, or with another server

A debug build looks for the backend at `http://10.0.2.2:3000` on Android (the
emulator's name for your computer) and at `http://localhost:3000` elsewhere. For
anything else, copy a profile from `env/`, put your address in it, and name it
when you run or build:

```sh
cp env/dev.example.json env/dev.json      # a phone on the same network
flutter run --dart-define-from-file=env/dev.json

cp env/prod.example.json env/prod.json    # must be https
flutter build apk --release --dart-define-from-file=env/prod.json
```

Git ignores the copies. `--dart-define=API_BASE_URL=...` works as well.

A release build without an `https` address does not start; it shows a screen
that says what is wrong with the configuration. Release builds are signed with
the debug key until you add your own.

## How it is built

MVVM with repositories, as in Flutter's own architecture guide: screens are
grouped by feature, data by type.

```
lib/
  ui/features/<feature>/   view, view_model, widgets
  ui/core/                 theme, texts, shared widgets
  data/repositories/       the only source of data for view models
  data/services/           HTTP client, storage
  data/models/             immutable, generated JSON
  audio/                   background playback
  routing/                 every route, and what needs a login
```

| Concern | Choice |
|---|---|
| State and dependencies | Riverpod |
| Navigation | go_router |
| HTTP | dio, with interceptors for the token, expired sessions, retries, logs |
| Models | freezed, json_serializable |
| Playback | just_audio, audio_service |
| Storage | flutter_secure_storage for the token, shared_preferences for history and queue, JSON files for the catalogue |
| Images | cached_network_image |
| Texts | ARB files, `flutter gen-l10n` |

[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) has the rules, the options that
were compared, and the steps for a new feature. A test fails when an import
breaks the rules.

### Security

- The login token is in the iOS Keychain (this device only) or, on Android,
  encrypted with a key from the Android Keystore. A token that an older version
  left in plain text is moved on the first start. Android backups and transfers
  to another device leave the app's data out.
- Release builds talk `https` only. The Android release manifest forbids
  cleartext traffic, and iOS allows it on the local network only.

## Working on it

```sh
flutter analyze                  # must report nothing
flutter test                     # no backend or device needed
flutter test test_server --dart-define=API_BASE_URL=http://localhost:3000
                                 # the data layer against a running backend
dart run build_runner build      # after changing a model
flutter gen-l10n                 # after changing lib/ui/core/l10n/*.arb
```

CI runs the formatter, the analyzer and the tests, also against the current
backend, and checks that generated files are up to date.

## Not implemented

- Password reset and email verification: both need a mail service.
- Downloads and push notifications. The notifications screen exists and is
  empty.
- Integration tests on a device. The tests here use a fake audio player and a
  fake server.
- The `web`, `windows`, `macos` and `linux` folders come from the Flutter
  template; the app is not developed for them.

The full list, with reasons, is in [docs/ROADMAP.md](docs/ROADMAP.md)
(Vietnamese).

## Troubleshooting

| What you see | What to do |
|---|---|
| "Cannot reach the server" on an emulator | Is the backend running? `http://localhost:3000/health` must answer on the computer |
| The same on a phone | Use the profile above with the computer's address, not `localhost`; same Wi-Fi; port 3000 open in the computer's firewall |
| "The app is not configured correctly" | A release build without an `https` address in `API_BASE_URL` |
| Logged out after the backend restarts | Set `JWT_SECRET` in the backend's `.env` |
| Gradle complains about the Java version | Use JDK 17: `flutter config --jdk-dir <path>` |
