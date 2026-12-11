# Miudoo

Miudoo English helps adults prepare short English activities they can share with children away from the screen. This repository contains a local Flutter prototype and the project records for a family EdTech platform.

Start with [project context](docs/project-context.md) for the current decision and [project records](docs/README.md) for product and design guidance. Read [AGENTS.md](AGENTS.md) before making changes.

## Local prototype

Use synthetic data. Progress lives in memory and resets when the process ends. The repository includes Android and web targets. See [pubspec.yaml](src/miudoo_english/pubspec.yaml) for Flutter and Dart constraints.

From the repository root, with Flutter and a supported target configured, run the following commands. Select an Android device or Chrome when prompted.

```sh
cd src/miudoo_english
flutter pub get
flutter analyze
flutter test
flutter run
```

## Development method

Miudoo uses the AI Product Engineering Framework. Choose a [workflow](workflows/README.md) for the current task, consult the relevant [methodology](methodology/README.md) and use [templates](templates/README.md) only where a decision needs a record. [External skills](skills/README.md) are optional and require review and approval before installation.

See [framework provenance and license](third-party/ai-product-engineering-framework/README.md) for the pinned source and local adaptations.
