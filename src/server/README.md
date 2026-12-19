# Internal Android service

Use synthetic data only on a dedicated Windows account and a disposable Android virtual device. Never use this test channel for real children, transactions or provider evaluation. It has no SMTP, push or payment gateway. Start from the repository root after installing the debug build.

```powershell
dotnet restore src/server
./src/server/start.ps1 -Device emulator-5580 -Demo
python -B src/server/check.py
python -B src/server/billing_check.py
python -B src/server/cohorts.py
dotnet src/server/bin/Debug/net8.0/Miudoo.dll retention-check
dotnet src/server/bin/Debug/net8.0/Miudoo.dll commercial-check
Set-Location src/mobile
flutter test --no-pub tool/service_test.dart tool/help_test.dart tool/family_test.dart
Set-Location ../..
```

The loopback server pairs a new certificate after every process restart. Run `./src/server/start.ps1 -Device emulator-5580 -PairOnly` to reconnect an existing service. Never install the certificate globally. The pairing script requires the dedicated AVD named MiudooAstra. The account session and family queue are stored in Android private no-backup storage using Android Keystore AES-GCM. The local-only notebook stays separate. The host service stores protected records under `.scratch/astra-server` using SQLite and Windows user-bound Data Protection. SQLite serializes local write transactions. This rehearsal does not prove distributed locking or production backup recovery.

Use Python 3.11+ for the demo and live checks. Each `-Demo` creates a fresh synthetic administrator, ten practices for Lua, an empty Estrela profile and an invitation limited to Lua. Sign in using either printed test address and the inbox dialog below. The setup session closes automatically. Use `-PairOnly -Demo` with a running service. Omit `-Demo` for an empty new account. Restore any suspended or withdrawn entries before running the suites.

## Identity and family

In **Família e conta**, enter an invented address under `@example.test`. Request a code. On the computer run `./src/server/inbox.ps1 -Address adulto@example.test` with the same address. The code appears in a local dialog for the evaluator. Never copy it into a terminal command, screenshot or report. Check the declarations and sign in. Review the local profile before copying it. In **Participantes e convites**, grant a second fictitious contact access to a selected profile. The recipient signs in independently and accepts or declines. Use the live tests for an independent second client with its own stored session.

**Privacidade e sessões** provides local export from Hoje and account actions from the family space. Downloads require a fresh code and the same session. Select a private destination, as completed exports are outside the app. Access changes take effect at the service. Disconnected family views expire after 24 hours. **Lembretes da conta** is an opt-in internal inbox. The server checks the last supplied time zone offset every minute. No external notification is dispatched.

The `retention-check` command uses a new database per run in the ignored checks directory and synthetic times. The service applies retention at startup and hourly using actual elapsed time. The `maintenance` command runs the same sweep on demand. Only use disposable fixtures. A recovery copy can restore a missing current row if its active marker still agrees. There is no external backup, legal retention certification or human dispute resolution.

## Simulated subscription

Choose a family and open **Assinatura familiar**. The default simulated price is 1,990 centavos per month. A local `MIUDOO_TEST_CENTS` environment value can change the displayed test price before starting the service. The structural gate checks the synthetic batch. Drafts remain unapproved. No real sales channel exists. To exercise a lost reply, choose **Perder resposta após confirmação**, confirm and then restore. Manual pending, failure, renewal, cancellation, refund and expiry controls operate through the test service. The original payer can open **Minhas compras de teste** after leaving the family. The simulator stops automatic renewal on departure while preserving the paid period. A real store policy is undecided. Offline cohort checks use invented rows and never record live purchases.
