# Mobile architecture

Flutter is the owner’s mobile choice. The following decisions apply to the [PM-02 Android rehearsal](../src/mobile) only. The stack in [vision §14](product/product-vision.md#14-direção-tecnológica) remains a proposal beyond Flutter.

## Local state and recovery

Use Flutter widgets with the template Material UI library and local page state for navigation. Keep pt-BR copy and typed fixture content apart from rendering. One writer owns a versioned JSON snapshot in Android private no-backup storage through a platform channel. Atomic replacement keeps selection and confirmed experiences consistent. Read back before acknowledging an uncertain write. Block further changes during recovery, preserve unreadable data and retry the same intent. Distinguish a new explicit confirmation by sequence number. Derive totals and completed groups from confirmed events. Save return position without support history. Optional device speech uses only synthetic English phrases and an offline voice. No network service, analytics, account or personal input.

This choice avoids a database dependency for a small single-process fixture. Revisit storage before shared writes, real content or personal data. The current experiment uses serialized conditional writes and explicit conflict recovery. Android process restarts preserved selection and confirmed totals. See [context](project-context.md) for the current checkpoint.

Keep application ID `br.com.miudoo.caderno`. The journal uses relative days in a fixed fictional session. Derive progress from the seed and confirmed events only. Stale snapshots cannot overwrite newer ones.

Use the Flutter SDK and Android toolchain. The project uses the Flutter template's [Material UI](https://pub.dev/packages/material_ui) library (BSD-3-Clause), Flutter localization and no third-party storage or speech plugin.

## Regression cases

Use the approved [synthetic cases](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/ensaio.md) and [activity sheets](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/mesa.md). Test empty history separately. Preserve the [mobile acceptance criteria](design/design-principles.md#critérios-de-revisão-móvel) and [design system](design/design-principles.md#caderno-de-campo-no-android).

The debug notebook runs six onboarding steps within one route. Its local draft uses the existing atomic book storage. A completed profile with a birth month derives its age group from the calendar on each recommendation. Skipping birth leaves age recommendations unavailable until the adult provides a month or selects a group in settings. Legacy manual profiles retain their selection. Daily minutes influence ranking, while an explicit time filter for the current visit still limits results. The optional local English level maps to the existing three presentation modes for shared preferences. Only the derived mode is included in the account copy. Existing local records without a level keep their original support mode.

Use a dedicated Pixel_9 emulator for integration. Flutter test may remove the installation of `br.com.miudoo.caderno`. The integration walkthrough injects synthetic storage and unavailable speech for predictable cases. Run the debug APK separately for native checks. Use a fresh emulator snapshot per starting phase or history. The component gallery lives in the golden test in `test/ui_test.dart`.

In Brisa choose the first suggestion, change to one minute and leave only the farewell selected. Open the shorter activity, return to the first and check the updated explanation. Repeat with Trama and rest. To check the empty state in Brisa choose only rest, visit Trama, return and defer. To test recovery close the process during a reading and relaunch offline. Resume or cancel without credit. Confirm a repeat twice in quick succession, close and relaunch. Expect two practices including the seed, one repeat and one chapter. A further practice requires a new explicit confirmation.

## PM-03 local synthetic experiment

JSON keeps the eight drafts inspectable and replaceable without rebuilding. The bundled asset seeds a separate Android private atomic cache on first use. The optional local candidate is checked at launch, resume and manual refresh. A new catalog version simulates a successful check-in. An unchanged file, parse error or replay never extends the seven-day window. At expiry the journal stays readable. Invalid updates retain the previous snapshot. An uncertain replacement requires readback and fails closed. Keep the candidate on disk until acknowledgment, since an in-memory retry cannot survive process death. The clock, file provenance and integrity have no remote authority. Offline devices can miss a suspension for up to seven days. Production distribution, shorter access limits, trust and rollback protection remain open.

Stable numeric IDs and explicit chapter bindings preserve journal v1. Corrections increment the entry version. Suspensions and withdrawals keep tombstones. Reopening a suspended identity requires a new edition. Structural changes require an explicit progress mapping before activation. The adapter accepts only the mapped English rehearsal. All reviews in this model are simulations. The family view is empty.

From `src/mobile`, run `dart tool/validate.dart assets/catalog.json` or append `--free-only`. Exit 2 indicates invalid input, 1 indicates missing coverage and 0 indicates a passing simulated coverage audit. The eight drafts contribute zero to both lots. For a dedicated debug emulator, copy the fixture to temporary storage, increment the catalog version and set entry 0 to `suspended`. Use a second revision to withdraw entry 1. Keep UTF-8 without BOM. In PowerShell, replace the device ID and candidate path as needed.

```powershell
adb -s emulator-5584 push candidate.json /data/local/tmp/fieldtest-candidate.json
adb -s emulator-5584 shell "cat /data/local/tmp/fieldtest-candidate.json | run-as br.com.miudoo.caderno tee no_backup/candidate.json > /dev/null"
```

Return to the app or use “Verificar catálogo local”. Expect a replacement in the same group, then a gap with deferral and unchanged progress. Record any risk against the entry and edition in `signals`, with triage and action, without child identifiers. Suspend first when risk is plausible.

Before expanding one journey, log actual hours and costs by edition for authorship, audio, independent age and English reviews, corrections and rechecks. Record sources, rights, reviewer qualifications, dates and change rationale. Verify sequence, equivalence, inclusion, frequency, participation, safety and all three supports against the recording and translation. Sum actual costs for the complete journey and have the owner assess capacity before scaling. No human reviews or cost measurements are represented here.
