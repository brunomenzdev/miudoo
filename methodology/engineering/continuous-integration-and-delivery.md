# Continuous integration and delivery

Start with documented local commands. When automation is warranted, run formatting, static checks, fast tests and relevant contract or migration checks in a clean environment. Restrict untrusted contributions to isolated runners without privileged credentials. Review and pin external automation.

Build a traceable artifact once. Promote the same identity through available environments with environment-specific configuration. Gate high-impact operations on authorization and verification. Stop promotion on failure, preserve diagnostics and follow the release plan. A successful build alone does not authorize release.

## Lean Flutter verification

For documentation and agent changes inspect tracked and new files, run `git diff --check`, parse changed TOML and verify role discovery in a fresh local Codex session. Test delegation with a bounded synthetic task. Record discovery and execution separately.

Once an authorized Flutter package exists, use its actual commands and approved SDK from the package root. Adapt these defaults to existing targets. Record revision, SDK, device, fixture and results. Explain exclusions and flag missing required coverage.

| Check | Execution and evidence |
| --- | --- |
| Static | Resolve reviewed dependencies with `flutter pub get`, inspect lockfile changes, then run `dart format -o none --set-exit-if-changed .` and `flutter analyze`. |
| Tests | Run `flutter test`. Identify unit, widget, accessibility guideline and golden coverage separately. Fix fonts, viewport, time and synthetic state. Review image differences before any baseline change. |
| Device | Select an approved target with `flutter devices`. Run `flutter test integration_test -d <device-id>` for available scenarios. Exercise interruption, denial and recovery. Verify enlarged text, reduced motion and screen reader behavior manually. |
| Visual | Run the app with the selected fixture, capture each affected state with `flutter screenshot -d <device-id>` or device tools and follow [visual QA](../design/visual-quality-assurance.md). Link sanitized captures by state and revision. |
| Android | When targeted run `flutter build apk --debug`. Record the emitted artifact path and verify launch on target separately. Keep debug artifacts private. |

If GitHub Actions is approved, mirror applicable commands on pull requests with minimal read permissions, a fixed SDK and reviewed actions pinned by commit. Separate device jobs from host checks. Retain only authorized sanitized reports, diffs, captures and builds with revision, restricted access and short retention. Report skipped device coverage explicitly. Keep release credentials and deployment out of verification.
