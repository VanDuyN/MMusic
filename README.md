# MMusic

A Flutter music streaming app. It talks to
[mmusic-backend](https://github.com/VanDuyN/mmusic-backend).

## Backend address

The address is compiled in with `API_BASE_URL`.

```sh
# Debug and profile: optional, plain HTTP allowed.
# Default: http://10.0.2.2:3000 on Android (the emulator's name for your
# computer), http://localhost:3000 elsewhere.
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000

# Release: required, and it must be https.
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com
```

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
