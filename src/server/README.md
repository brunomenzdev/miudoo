# Internal test service

Windows-only simulator for synthetic checks: identity, family sharing,
privacy operations, support inbox, reminders, retention and simulated
subscriptions. **Not a production backend.** No SMTP, push or payment
gateway; identity accepts only invented `@example.test` addresses. Never
use this channel for real children, transactions or provider evaluation.

Full operation guide — pairing, demo data, identity/family flows, catalog
rehearsal, retention, simulated subscription and live checks — lives in
[docs/development.md](../../docs/development.md#internal-service-on-windows).
Architecture and the synthetic/production boundary are in
[docs/architecture.md](../../docs/architecture.md#internal-test-service).

Essential commands, from the repository root, with the debug APK installed
on the reference emulator (`MiudooAstra`, `emulator-5580`):

```powershell
dotnet restore src/server
./src/server/start.ps1 -Device emulator-5580 -Demo
./src/server/start.ps1 -Device emulator-5580 -PairOnly   # reconnect existing service
./src/server/inbox.ps1 -Address adulto@example.test      # read a sign-in code locally
dotnet src/server/bin/Debug/net8.0/Miudoo.dll triage
dotnet src/server/bin/Debug/net8.0/Miudoo.dll retention-check
dotnet src/server/bin/Debug/net8.0/Miudoo.dll commercial-check
python -B src/server/check.py
python -B src/server/billing_check.py
python -B src/server/cohorts.py
```

Synthetic data only, on a dedicated Windows account and a disposable
emulator. Records live under `.scratch/astra-server` (SQLite + Windows
DPAPI); a service restart generates a new certificate and requires pairing
again.
