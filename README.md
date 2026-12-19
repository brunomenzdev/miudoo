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

Use a separate disposable emulator for integration tests. The runner can uninstall the app. From `src/mobile` use the dedicated device serial and rebuild the standalone APK after the tests.

```sh
dart format --output=none --set-exit-if-changed lib test integration_test tool
flutter test integration_test/journey_test.dart -d emulator-5582 --no-pub -r expanded
flutter test integration_test/internal_test.dart -d emulator-5582 --no-pub -r expanded
flutter test integration_test/onboarding_test.dart -d emulator-5582 --no-pub -r expanded
flutter build apk --debug --no-pub
```

### Internal catalog on Windows

Install the debug APK on a dedicated AVD named `MiudooAstra` first. The free draft catalog opens without a service. For online checks use .NET 8 and PowerShell from the repository root. Replace the serial below with the dedicated device serial. The script starts a loopback-only HTTPS service and pairs the app through ADB reverse forwarding.

```powershell
./src/server/start.ps1 -Device emulator-5580 -Demo
Set-Location src/mobile
flutter test --no-pub tool/service_test.dart
Set-Location ../..
dotnet src/server/bin/Debug/net8.0/Miudoo.dll suspend 100
dotnet src/server/bin/Debug/net8.0/Miudoo.dll withdraw 101
dotnet src/server/bin/Debug/net8.0/Miudoo.dll restore 100
dotnet src/server/bin/Debug/net8.0/Miudoo.dll restore 101
```

Open the first 6–11 month activity before suspending it. Allow up to 15 seconds per change or resume the app. Inspect the alternative, then the gap and recovery. Use `edit 100 "New title"` to rehearse a correction. Commands only modify synthetic records under `.scratch/astra-server`. They never approve content. The installed debug build reads the public certificate from private storage. Use `-PairOnly` on the script to reconnect after reinstalling, without starting a second service. Stop only the service PID printed at startup after confirming its identity. A restart generates a new key and requires pairing again.

### Test inbox

See the [internal service guide](src/server/README.md) for Python demo setup, sign-in codes, family access, simulated subscriptions and live checks.

Use **Sinalizar esta ficha** in an activity or **Ajuda e proteção** in Hoje. Choose a category and check the receipt. Run `dotnet src/server/bin/Debug/net8.0/Miudoo.dll triage` from the root to route pending test tickets. Refresh the inbox in the app. From `src/mobile`, `flutter test --no-pub tool/help_test.dart` exercises the live service and the local triage command. The test inbox does not contact people or provide emergency response.

PostgreSQL was unavailable in the test environment. The local service uses a dedicated SQLite file under `.scratch/astra-server` and protects records with ASP.NET Core Data Protection and Windows DPAPI. Only use synthetic fixtures. The Windows build uses [Microsoft.Data.Sqlite.Core](https://www.nuget.org/packages/Microsoft.Data.Sqlite.Core/8.0.34) (MIT) and [SQLitePCLRaw.provider.winsqlite3](https://www.nuget.org/packages/SQLitePCLRaw.provider.winsqlite3/2.1.11) (Apache-2.0) with [the Windows SQLite library](https://learn.microsoft.com/en-us/dotnet/standard/data/sqlite/custom-versions).

[Current decisions](docs/project-context.md) · [Development rules](AGENTS.md) · [Attribution](skills/README.md)
