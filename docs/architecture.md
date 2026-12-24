# Architecture

What exists today, and where the synthetic rehearsal ends. For the v1.0 cut
see [scope-v1.md](scope-v1.md); for current status see
[roadmap.md](roadmap.md); for how to run everything see
[development.md](development.md).

## System overview

Two components, both rehearsal-grade:

- **Mobile** — [`src/mobile`](../src/mobile): Flutter Android app
  (application ID `br.com.miudoo.caderno`, version `0.2.0+2`), Dart with the
  template Material UI library and Flutter localization. Almost no
  third-party dependencies: `material_ui` plus the Flutter SDK. pt-BR copy is
  kept in `*_pt.dart` files, separate from widgets. No analytics, no ads, no
  third-party storage or speech plugin; optional device speech uses only
  synthetic English phrases and an offline voice.
- **Internal test service** — [`src/server`](../src/server): ASP.NET Core
  (.NET 8) service that simulates identity, family sharing, privacy
  operations, support inbox, reminders, retention and subscriptions. It is
  **not a production backend** (see boundary below).

There is no iOS or web target, no production infrastructure and no release
pipeline yet.

## Known risk: release ≠ debug

The complete notebook — onboarding, profile, diary/history, garden, family,
privacy — is gated by `kDebugMode` in
[`src/mobile/lib/main.dart`](../src/mobile/lib/main.dart): `internal` and
`useDeviceLock` are both `kDebugMode`. Consequences:

- A **debug** build runs `LocalNotebook` over the 32-entry internal draft
  catalog (`android/app/src/debug/assets/internal.json`, ids 100–131) and can
  pair with the test service.
- A **release** build runs only the legacy `Notebook` path over the 8-entry
  bundled fixture catalog ([`assets/catalog.json`](../src/mobile/assets/catalog.json),
  ids 0–7). Device lock disappears, and the main manifest lacks the
  `INTERNET`/`POST_NOTIFICATIONS` permissions and reminder receiver that only
  the debug manifest declares — reminders would break silently.
- The release label is still “Miudoo English · Teste” and the release build
  type signs with the debug key
  ([`android/app/build.gradle.kts`](../src/mobile/android/app/build.gradle.kts)).

Anything tested or visually approved in debug is therefore **not** what a
release user would receive. Closing this gap — one canonical app behind an
explicit `prod` flavor, legacy path removed from the binary, release artifact
tested — is a v1.0 blocker, not a refactor nicety.

## Mobile structure

- `lib/` is a flat directory of ~66 Dart files: screens/views, art scenes
  (`CustomPainter`), domain logic (catalog, recommendation, progression,
  journal), local storage and the test-service client. There are no enforced
  domain/UI/infra boundaries yet; extract only what a change touches.
- Navigation and page state are local widget state (`setState`), including a
  hand-rolled history in the legacy path. Progress is derived
  deterministically from confirmed experience events; only confirmed
  experiences, including repeats, earn progress.
- Content and progression are kept independent of discipline and app
  releases: stable numeric activity IDs, explicit chapter bindings,
  corrections increment the entry version, suspensions/withdrawals keep
  tombstones, and structural catalog changes require an explicit progress
  mapping before activation.

### Catalog distribution (rehearsal model)

Catalogs are JSON, inspectable and replaceable without rebuilding the app.
The bundled asset seeds a private atomic cache on first use; an optional
local candidate (`candidate.json` in private storage, placed manually or via
the test service) is checked at launch, resume and manual refresh. Validation
is strict: schema, identity mapping, tombstones and anti-rollback, failing
closed and retaining the previous snapshot on any invalid update.

Two rehearsal constraints must not reach production as-is:

- **Seven-day expiry.** A verified catalog expires after seven days
  (`Distribution.lifetime`); expired means no entries. Re-reading a cached
  file never renews access, and an offline device can miss a suspension for
  up to seven days. A production catalog needs a signed channel, a safe
  fallback instead of an empty app, and a deliberate offline-access limit.
- **Fixed layout coupling.** Internal validation hard-codes 32 entries with
  ids 100–131 mapped to four age phases; growing the catalog currently means
  changing code.

All catalog entries today are synthetic drafts: no author, references,
reviews or rights recorded. Content gates are requirements, not code —
see [requirements/content.md](requirements/content.md).

## Local data

State lives in Android private **no-backup** storage
(`allowBackup=false`, `noBackupFilesDir`) behind a platform channel in
`MainActivity.kt`, written with atomic file replacement:

| File | Contents | Protection |
|---|---|---|
| `book-v2.json` | Local notebook snapshot (profile, selection, confirmed experiences) | Plain text |
| `journal.json` | Legacy journal snapshot | Plain text |
| `family.enc` | Account session and family queue | AES-GCM via Android Keystore (`FamilyVault.kt`) |
| `candidate.json` | Staged catalog candidate | Plain text |
| `service.pem` | Paired test-service public certificate (debug only) | Plain text |

Write discipline: one writer owns each versioned JSON snapshot; conditional
(serialized) writes with read-back before acknowledging an uncertain write;
further changes block during recovery; unreadable data is preserved, never
silently discarded; explicit confirmations are distinguished by sequence
number so retries cannot double-count. Stale snapshots cannot overwrite
newer ones.

Known limits, all open for v1.0:

- Uninstalling the app erases progress. There is manual export, but no
  tested export/import round-trip and no decided backup policy.
- The local book and journal are plain text on device; only the family
  session is encrypted.
- Snapshots are single JSON documents rewritten whole, with strict textual
  equality on read-back and no migrator between schema versions yet.
- The local model is one child; multi-child/multi-adult exists only in the
  family experiment against the test service.

## Internal test service

[`src/server`](../src/server) is a Windows-only simulator for synthetic
checks:

- Kestrel on **loopback only** (`127.0.0.1:17843`), HTTPS with a self-signed
  certificate generated per process; the private key is never persisted, and
  pairing happens through ADB reverse forwarding plus the public certificate
  in the debug app's private storage. Restarting means pairing again.
- Identity accepts only invented `@example.test` addresses; sign-in codes
  are delivered through a local mailbox dialog. No SMTP, push or payment
  gateway exists.
- Records live in a dedicated SQLite file under `.scratch/astra-server`,
  protected with ASP.NET Core Data Protection bound to the Windows user
  (DPAPI). The schema is a generic encrypted-row store; there are no domain
  migrations, no external backup and no observability. Several operations
  decrypt-scan whole tables — fine for fixtures, not for real families.
- It seeds itself from the debug internal catalog and exposes catalog
  edit/suspend/withdraw/restore commands, a support-ticket triage command,
  retention/commercial self-checks and a simulated monthly subscription
  (default test price 1,990 centavos). None of this approves content, sells
  anything or contacts people.
- Authorization, family isolation and revocation are enforced server-side in
  the simulation, and disconnected family views expire after 24 hours. These
  behaviors are rehearsal evidence, not production guarantees.

## Synthetic / production boundary

| Concern | Rehearsal today | Production requirement (open) |
|---|---|---|
| Content | 8 + 32 synthetic drafts, unreviewed | Reviewed catalog with author, independent reviewers, rights ([requirements/content.md](requirements/content.md)) |
| Identity | `@example.test` + local code dialog | Real identity, recovery, abuse controls |
| Backend | Windows loopback simulator, SQLite/DPAPI | Decided stack, migrations, rate limiting, logs/metrics, backup + restore rehearsal — or no backend at all in a local-first v1.0 |
| Billing | Simulated subscription, test price | Real channel, store policy, refunds, payer-exit rules ([requirements/commercial.md](requirements/commercial.md)) |
| Support | Local test inbox, manual triage command | Real channel, named owner, suspension/communication process |
| Distribution | Debug APK, debug signing, “· Teste” label | Final application ID, upload signing, store track, versioning/rollback |
| Data | Synthetic fixtures only; uninstall erases progress | Privacy/LGPD + ECA Digital review, retention/deletion, export/import ([requirements/family-privacy.md](requirements/family-privacy.md)) |

**Rule:** nothing from the left column may be promoted to the right by
configuration alone. The test service in particular is either left out of
the v1.0 or rewritten as a production service; it is never “turned on” for
real families.

## Open decisions

Record consequential decisions as ADRs in `decisions/` with
owner approval. Currently open:

- Canonical app and flavor strategy to close the release ≠ debug gap;
  final `applicationId`, signing and distribution channel.
- Whether v1.0 has any backend at all (local-first) or a production service,
  and if so its stack, identity and data model.
- Catalog production channel: signing, update cadence, offline lifetime and
  fallback behavior.
- Local data: backup/export-import policy, encryption of the local book,
  snapshot migration strategy.
- Supported Android range (min/target SDK are currently delegated to
  Flutter defaults) and the device matrix that proves it.
- Billing channel, price and store policy, if/when subscription ships.
