# MMusic

A Flutter music streaming app. It talks to
[mmusic-backend](https://github.com/VanDuyN/mmusic-backend).

## Backend address

The address is compiled in with `API_BASE_URL`. A debug build needs none: it
uses `http://10.0.2.2:3000` on Android (the emulator's name for your computer)
and `http://localhost:3000` elsewhere. For anything else, copy a profile from
`env/`, put your address in it, and name it when you run or build:

```sh
cp env/dev.example.json env/dev.json      # a phone on the same network
flutter run --dart-define-from-file=env/dev.json

cp env/prod.example.json env/prod.json    # must be https
flutter build apk --release --dart-define-from-file=env/prod.json
```

Git ignores the copies. `--dart-define=API_BASE_URL=...` works as well.

The app sends passwords and login tokens to this address. A release build
without an `https` address therefore does not start; it shows a screen that
says what is wrong with the configuration.

The platforms are set up to match: the Android release manifest does not allow
cleartext traffic (only the debug and profile manifests do), and on iOS App
Transport Security is left on, with an exception for the local network only.

## Where the login token is kept

In the iOS Keychain (this device only) or, on Android, encrypted with a key
from the Android Keystore. A token that an older version left in plain text in
the shared preferences is moved on the first start. Android backups and
device-to-device copies leave the app's data out.
