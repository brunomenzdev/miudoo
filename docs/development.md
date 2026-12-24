# Development

How to build, test and operate the rehearsal. Architecture and boundaries
are in [architecture.md](architecture.md); current status is in
[roadmap.md](roadmap.md).

## Reference emulator

One reference device for everything: AVD **`MiudooAstra`** at serial
**`emulator-5580`**.

Historical documents cited `emulator-5582`, `emulator-5584`, `Pixel_9` and
`DeliveryTest`; those references are retired. The pairing script
([`src/server/start.ps1`](../src/server/start.ps1)) defaults to
`emulator-5580` and accepts only a booted AVD named `MiudooAstra` or
`MiudooAcceptance` — `MiudooAcceptance` exists for acceptance runs, but
`MiudooAstra`/`emulator-5580` is the documented default. If your serial
differs, pass `-Device` explicitly and treat the difference as local, not
canonical.

Use a dedicated, disposable emulator: integration tests can uninstall the
app (`br.com.miudoo.caderno`), and all data must stay synthetic.

## Prerequisites

- Flutter with Dart 3.14.3 or compatible 3.x, plus the Android toolchain.
- For the internal service: Windows, .NET 8, PowerShell and Python 3.11+.
  The service is Windows-only by design (DPAPI-bound storage); there is no
  supported way to run it elsewhere.
- A dedicated Android account/emulator. Never use real child data,
  transactions or provider evaluation in this environment.

## Mobile: build and test

```sh
cd src/mobile
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --debug
```

Format check (CI runs the same):

```sh
dart format --output=none --set-exit-if-changed lib test integration_test tool
```

Integration tests run against the reference emulator. The runner can
uninstall the app, so rebuild the standalone debug APK afterwards:

```sh
flutter test integration_test/journey_test.dart -d emulator-5580 --no-pub -r expanded
flutter test integration_test/internal_test.dart -d emulator-5580 --no-pub -r expanded
flutter test integration_test/onboarding_test.dart -d emulator-5580 --no-pub -r expanded
flutter build apk --debug --no-pub
```

Catalog validation without a device (exit 2 = invalid input, 1 = missing
coverage, 0 = passing simulated coverage audit; drafts contribute zero):

```sh
dart tool/validate.dart assets/catalog.json
dart tool/validate.dart assets/catalog.json --free-only
```

Note the [release ≠ debug](architecture.md#known-risk-release--debug) gap:
a debug build is the full notebook; a release build is the legacy path.
Never sign off behavior or visuals from debug alone once a release artifact
exists.

## Internal service on Windows

Install the debug APK on `MiudooAstra` first and open the app once. The free
draft catalog opens without a service; the steps below are for online
checks. From the repository root:

```powershell
dotnet restore src/server
./src/server/start.ps1 -Device emulator-5580 -Demo
```

The script builds the service, starts it loopback-only on
`https://127.0.0.1:17843`, prints its PID, sets up ADB reverse forwarding
and pairs the app by writing the public certificate into private storage.
Each `-Demo` creates a fresh synthetic administrator, ten practices for Lua,
an empty Estrela profile and an invitation limited to Lua; omit `-Demo` for
an empty new account. A restart generates a new key and requires pairing
again; use `-PairOnly` to reconnect an existing service after reinstalling
the app, without starting a second one. Stop only the PID printed at
startup, after confirming its identity. Never install the certificate
globally.

Live checks against the running service:

```powershell
python -B src/server/check.py
python -B src/server/billing_check.py
python -B src/server/cohorts.py
dotnet src/server/bin/Debug/net8.0/Miudoo.dll retention-check
dotnet src/server/bin/Debug/net8.0/Miudoo.dll commercial-check
Set-Location src/mobile
flutter test --no-pub tool/service_test.dart tool/help_test.dart tool/family_test.dart
Set-Location ../..
```

Restore any suspended or withdrawn catalog entries before running the
suites.

### Catalog rehearsal commands

```powershell
dotnet src/server/bin/Debug/net8.0/Miudoo.dll suspend 100
dotnet src/server/bin/Debug/net8.0/Miudoo.dll withdraw 101
dotnet src/server/bin/Debug/net8.0/Miudoo.dll restore 100
dotnet src/server/bin/Debug/net8.0/Miudoo.dll restore 101
dotnet src/server/bin/Debug/net8.0/Miudoo.dll edit 100 "New title"
```

Open the first 6–11 month activity before suspending it. Allow up to 15
seconds per change or resume the app; inspect the alternative, then the gap
and recovery. Commands only modify synthetic records under
`.scratch/astra-server` and never approve content.

### Identity, family and test inbox

In **Família e conta**, enter an invented `@example.test` address and
request a code. On the computer, read it with
`./src/server/inbox.ps1 -Address adulto@example.test` (same address); the
code appears in a local dialog. Never copy a code into a terminal command,
screenshot or report. Check the declarations, sign in, and review the local
profile before copying it. In **Participantes e convites**, grant a second
fictitious contact access to a selected profile; the recipient signs in
independently and accepts or declines.

**Privacidade e sessões** provides local export and account actions;
downloads require a fresh code and the same session, and completed exports
live outside the app — choose a private destination. Access changes take
effect at the service; disconnected family views expire after 24 hours.
**Lembretes da conta** is an opt-in internal inbox checked every minute; no
external notification is dispatched.

For support rehearsal, use **Sinalizar atividade** in an activity or
**Ajuda e proteção** in Hoje, choose a category and check the receipt, then
route pending tickets and refresh the inbox in the app:

```powershell
dotnet src/server/bin/Debug/net8.0/Miudoo.dll triage
```

The test inbox does not contact people and provides no emergency response.

### Retention and simulated subscription

`retention-check` uses a new database per run with synthetic times; the
service applies retention at startup and hourly, and `maintenance` runs the
same sweep on demand. Disposable fixtures only — there is no external
backup, legal retention certification or human dispute resolution.

In **Assinatura familiar**, the default simulated price is 1,990 centavos
per month; `MIUDOO_TEST_CENTS` can change the displayed test price before
starting the service. Drafts remain unapproved and no real sales channel
exists. Manual pending, failure, renewal, cancellation, refund and expiry
controls operate through the test service; the original payer can open
**Minhas compras de teste** after leaving the family. Offline cohort checks
use invented rows and never record live purchases.

### Storage notes

PostgreSQL was unavailable in the test environment, so the service uses a
dedicated SQLite file under `.scratch/astra-server`, protected with ASP.NET
Core Data Protection and Windows DPAPI. The Windows build uses
[Microsoft.Data.Sqlite.Core](https://www.nuget.org/packages/Microsoft.Data.Sqlite.Core/8.0.34)
(MIT) and
[SQLitePCLRaw.provider.winsqlite3](https://www.nuget.org/packages/SQLitePCLRaw.provider.winsqlite3/2.1.11)
(Apache-2.0) with the
[Windows SQLite library](https://learn.microsoft.com/en-us/dotnet/standard/data/sqlite/custom-versions).
This rehearsal proves neither distributed locking nor production backup
recovery. Only use synthetic fixtures.

## CI

CI must prove, on a clean machine, the same checks developers run locally.
The canonical command set is:

```sh
cd src/mobile
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test tool
flutter analyze
flutter test
flutter build apk --debug
```

Rules:

- `flutter analyze` must report zero issues; format drift fails the build.
- Unit/widget/golden tests run in CI; integration tests and the live
  `tool/*_test.dart` suites need the reference emulator and the Windows
  service, so they stay manual until a device farm exists — say so in the
  PR instead of silently skipping them.
- The server builds with warnings as errors
  ([`src/server/Miudoo.csproj`](../src/server/Miudoo.csproj)); a CI job that
  touches `src/server` must at least run `dotnet build src/server` on
  Windows.
- A release candidate additionally requires building the release artifact
  and smoke-testing that artifact — not the debug build — before tagging.
- Never weaken or skip a test to make CI green; fix the cause or record the
  gap in [roadmap.md](roadmap.md).
