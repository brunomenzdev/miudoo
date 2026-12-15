# Mobile architecture

Flutter is the owner’s mobile choice. The following decisions apply to the [PM-02 Android rehearsal](../src/mobile) only. The stack in [vision §14](product/product-vision.md#14-direção-tecnológica) remains a proposal beyond Flutter.

## Local state and recovery

Use Flutter widgets with the template Material UI library and local page state for navigation. Keep pt-BR copy and typed fixture content apart from rendering. One writer owns a versioned JSON snapshot in Android private no-backup storage through a platform channel. Atomic replacement keeps selection and confirmed experiences consistent. Read back before acknowledging an uncertain write. Block further changes during recovery, preserve unreadable data and retry the same intent. Distinguish a new explicit confirmation by sequence number. Derive totals and completed groups from confirmed events. Save return position without support history. Optional device speech uses only synthetic English phrases and an offline voice. No network service, analytics, account or personal input.

This choice avoids a database dependency for a small single-process fixture. Revisit storage before shared writes, real content or personal data. The current experiment uses serialized conditional writes and explicit conflict recovery. Android process restarts preserved selection and confirmed totals. See [context](project-context.md) for the current checkpoint.

Keep application ID `br.com.miudoo.caderno`. The journal uses relative days in a fixed fictional session. Derive progress from the seed and confirmed events only. Stale snapshots cannot overwrite newer ones.

Use the Flutter SDK and Android toolchain. The project uses the Flutter template's [Material UI](https://pub.dev/packages/material_ui) library (BSD-3-Clause), Flutter localization and no third-party storage or speech plugin.

## Regression cases

Use the approved [synthetic cases](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/ensaio.md) and [activity sheets](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/mesa.md). Test empty history separately. Preserve the [mobile acceptance criteria](design/design-principles.md#critérios-de-revisão-móvel) and [design system](design/design-principles.md#caderno-de-campo-no-android).

Use a dedicated Pixel_9 emulator for integration. Flutter test may remove the installation of `br.com.miudoo.caderno`. The integration walkthrough injects synthetic storage and unavailable speech for predictable cases. Run the debug APK separately for native checks. Use a fresh emulator snapshot per starting phase or history. The component gallery lives in the golden test in `test/ui_test.dart`.

In Brisa choose the first suggestion, change to one minute and leave only the farewell selected. Open the shorter activity, return to the first and check the updated explanation. Repeat with Trama and rest. To check the empty state in Brisa choose only rest, visit Trama, return and defer. To test recovery close the process during a reading and relaunch offline. Resume or cancel without credit. Confirm a repeat twice in quick succession, close and relaunch. Expect two practices including the seed, one repeat and one chapter. A further practice requires a new explicit confirmation.
