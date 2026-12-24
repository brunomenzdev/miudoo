# Miudoo English

Caregivers guide children through screen-free English activities in everyday
routines. The caregiver uses the app; the child learns off screen, and only
confirmed experiences with the child earn progress.

## Status

**Internal Android rehearsal — not a product release.** Version `0.2.0+2`
([`src/mobile/pubspec.yaml`](src/mobile/pubspec.yaml)). All content is
synthetic draft material with no author or qualified human review, and the
account, family-sharing, support and subscription flows run only against a
local Windows test service with invented data.

Real family use, real personal data and distribution are **not authorized**.
There is no production backend, no real sales channel and no project
`LICENSE` yet — only [`LICENSE.framework`](LICENSE.framework), which covers
material adapted from the AI Product Engineering Framework. Do not treat this
repository as licensed for reuse until the owner adds a project license.

Known release risk: the complete notebook currently exists only in debug
builds; a release build runs a smaller legacy path. See
[architecture](docs/architecture.md#known-risk-release--debug).

## Repository map

- [`src/mobile`](src/mobile) — Flutter Android app (Dart, pt-BR copy).
- [`src/server`](src/server) — internal .NET test service (Windows, loopback
  only, synthetic data only). Not a production backend.
- [`docs/`](docs/README.md) — product, scope, requirements, design,
  architecture, development and roadmap.

## Development

Setup, emulators, tests, the internal service and CI commands live in
[docs/development.md](docs/development.md). Short version:

```sh
cd src/mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

## Documentation

Start at [docs/README.md](docs/README.md). Current status lives only in
[docs/roadmap.md](docs/roadmap.md); the v1.0 cut lives in
[docs/scope-v1.md](docs/scope-v1.md). Working rules for contributors and
agents are in [AGENTS.md](AGENTS.md).
