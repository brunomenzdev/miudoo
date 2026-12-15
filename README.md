# Miudoo English

Caregivers guide children through screen-free English activities in everyday routines. The [Flutter app](src/mobile) is an internal Android rehearsal with synthetic content and local storage. Uninstalling the app can erase progress.

## Development

Use Flutter with Dart 3.14.3 or compatible 3.x, the Android toolchain and a connected Android device or emulator. From the repository root run the commands you need after fetching dependencies.

```sh
cd src/mobile
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --debug
```

For integration tests use a dedicated emulator. Replace the device ID in `flutter test integration_test/journey_test.dart -d emulator-5554` as needed. This may remove the installed app.

[Current decisions](docs/project-context.md) · [Development rules](AGENTS.md) · [Attribution](skills/README.md)
