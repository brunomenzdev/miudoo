# Miudoo English · Caderno de campo

Internal Android rehearsal for adults using eight synthetic drafts. Keep the rehearsal separate from family use and editorial publication. No account, personal input, network service or usage gate.

Use the Flutter SDK and Android toolchain. The project uses the Flutter template's [Material UI](https://pub.dev/packages/material_ui) library (BSD-3-Clause), Flutter localization and no third-party storage or speech plugin.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter test integration_test/journey_test.dart -d emulator-5554
flutter build apk --debug
```

Use a dedicated Pixel_9 emulator for integration. Flutter test may remove the installation of `br.com.miudoo.caderno`. The integration walkthrough injects synthetic storage and unavailable speech for predictable cases. Run the debug APK separately for native checks. Use a fresh emulator snapshot per starting phase or history. The component gallery lives in the golden test in `test/ui_test.dart`.

In Brisa choose the first suggestion, change to one minute and leave only the farewell selected. Open the shorter activity, return to the first and check the updated explanation. Repeat with Trama and rest. To check the empty state in Brisa choose only rest, visit Trama, return and defer. To test recovery close the process during a reading and relaunch offline. Resume or cancel without credit. Confirm a repeat twice in quick succession, close and relaunch. Expect two practices including the seed, one repeat and one chapter. A further practice requires a new explicit confirmation.

The journal uses relative days in a fixed fictional session. Each confirmation has a stable position in the event list. The versioned snapshot uses a single serialized conditional writer in Android no-backup storage. A failed acknowledgment is resolved by reading back before retry. A stale snapshot cannot overwrite a new one. Progress is derived from the seed and confirmations. Speech is optional and uses an offline English voice when available.
