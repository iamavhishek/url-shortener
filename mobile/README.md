# Snip for iOS and Android

The Snip app, with the same design and the same server as the web app.

## Run it

Start the server first: see the README one folder up. Then open a simulator or emulator and run, in this folder:

```sh
flutter run
```

The app looks for the server on your computer: `http://127.0.0.1:8080` from the iOS simulator, `http://10.0.2.2:8080` from the Android emulator. For any other server:

```sh
flutter run --dart-define=SNIP_SERVER=https://snip.example.com
```

The server only listens on your computer, so a real phone can't reach it over Wi-Fi. An Android phone on a USB cable can:

```sh
adb reverse tcp:8080 tcp:8080
flutter run --dart-define=SNIP_SERVER=http://127.0.0.1:8080
```

## Folders

`lib` has the same layers as the web app: `ui` shows things and sends events to `state`, `state` holds the blocs and calls `repo`, and `repo` talks to the server with Dio. `models` and `core` are shared by all. A test fails if a file breaks these rules.

- `lib/ui/kit` has the reusable parts: buttons, fields, dropdowns, panels, loading and empty states.
- `lib/ui/theme.dart` has the colours and text styles, light and dark. Read them with `context.tone` and `context.styles`.
- `lib/core/setups.dart` has the MCP setup of each AI app. Keep it the same as `web/src/ui/api/setups.ts`.
- `lib/state` has one folder per bloc, with its events and state.

The files ending in `.freezed.dart` and `.g.dart` are generated. After changing a model, event or state:

```sh
dart run build_runner build
```

The refresh token is stored in the Keychain on iOS and encrypted with the Keystore on Android. The access token is only kept in memory.

## Check changes

```sh
flutter analyze
flutter test
```

`integration_test/app_test.dart` signs up, creates a link, clicks it and deletes it, makes a key and changes the settings, on a device. It leaves an account and a guest link behind, so point it at a server that uses the `snip_test` database:

```sh
flutter test integration_test/app_test.dart -d <device> --dart-define=SNIP_SERVER=<test server>
```
