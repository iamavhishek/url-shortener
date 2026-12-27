# Snip for iOS and Android

The Snip app, with the same design and the same server as the web app.

## Run it

You need Flutter 3.50 or newer, Xcode for iOS, and Android Studio with its SDK and Java 17 for Android. `flutter doctor` tells you what is missing.

Start the server first: see the README one folder up. Then open a simulator or emulator and run, in this folder:

```sh
flutter pub get
flutter devices
flutter run -d <device id>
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

## Build it

Every build needs the address of your server. Without it, the app looks for one on your own computer. Raise `version` in `pubspec.yaml` before each store upload.

### Android

Create your signing key once, outside this repository. Keep the file and its password safe: without them you can't update the app outside Google Play's own key service.

```sh
keytool -genkeypair -v -keystore ~/snip-upload.jks -keyalg RSA -keysize 4096 -validity 10000 -alias upload
```

Then create `android/key.properties`. Git ignores it.

```properties
storeFile=/full/path/to/snip-upload.jks
storePassword=<password>
keyAlias=upload
keyPassword=<password>
```

```sh
# To install on a phone
flutter build apk --release --dart-define=SNIP_SERVER=https://snip.example.com
# For Google Play
flutter build appbundle --release --dart-define=SNIP_SERVER=https://snip.example.com
```

The files are `build/app/outputs/flutter-apk/app-release.apk` and `build/app/outputs/bundle/release/app-release.aab`. Without `key.properties` they are signed with the debug key, which Google Play refuses.

### iOS

You need a Mac and an Apple developer account. Open `ios/Runner.xcworkspace` in Xcode once, select Runner, and choose your team and your own bundle identifier under Signing & Capabilities. Then:

```sh
flutter build ipa --release --dart-define=SNIP_SERVER=https://snip.example.com
```

The file is in `build/ios/ipa`. Upload it with Apple's Transporter app. To check that the app compiles without an account, run `flutter build ios --release --no-codesign`.

If you publish your own version, change the Android `applicationId` in `android/app/build.gradle.kts` too.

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
