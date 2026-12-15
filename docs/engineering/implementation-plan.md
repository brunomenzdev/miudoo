# Miudoo English — PM-01 and PM-02 implementation plan

**Plan approved by the product owner on 2026-12-14.** [PM-01](../product/product-roadmap.md#agora) has completed its [internal paper walkthrough and retest](../design/pm-01/README.md). The owner approved visual direction A on 2026-12-15. The owner approved the interaction paths in ensaio.md and mesa.md on resumption. The PM-02 mission authorizes internal Android implementation and PR delivery. Participant research remains outside scope.

## Outcome and boundary

An adult can replace a disrupted plan with a suitable alternative or defer when none fits. Use the [approved journey and recovery cases](../product/mvp-scope.md#jornada-proposta-e-critérios-de-aceitação), content item 02, PG-28 and [comparison limits](../product/mvp-scope.md#limites-da-comparação-exploratória). The internal exercise checks whether the task can be performed in both versions. Only the separately authorized [paired study](../product/product-discovery.md#experimento-proposto-para-decisão) can inform AV-01.

Use paper and synthetic scenarios in pt-BR. No live activity with a child, accounts, participant records, telemetry, software modules, integrations or public contracts. Keep educational material marked as draft. The eight simulated activities do not count toward CE-06 or CE-07.

## Sequence and stopping points

| Step | Planned work and prerequisite | Evidence required before continuing |
| --- | --- | --- |
| 1 | Map the adult's initial choice, interruption, change of routine, return and optional confirmation against the [design principles](../design/design-principles.md). | Each path has a way back. Opening guidance, skipping and deferring leave practice counts unchanged. |
| 2 | Populate two fictional phases, each with one journey, two chapters and two activities per chapter. Give each phase a shorter alternative in another routine. Prepare an earlier rated experience and a separate case with no suitable alternative. | For each scenario, identify eligible options before and after the change. Reject a case if the shorter option also depends on the cancelled routine or if another phase is implicitly treated as suitable. |
| 3 | Use one content set for free choice and highlighted guidance. Keep text, accessibility aids, materials, time and prior experience equivalent. Change only the prominence of the suggestion. | Compare both versions side by side. Every option remains reachable. Essential care and stopping cues remain visible without optional detail, audio or color. |
| 4 | Walk both versions internally in both orders. Reset the fictional history between runs. | Record the version, scenario, expected and observed outcome, failures and retest status. Do not score the internal walkthrough as participant evidence. |

## Acceptance and recovery

| Synthetic case | Expected result in each version |
| --- | --- |
| A routine is cancelled and time shrinks | Choose a shorter eligible activity in the same phase. Return to the original without losing the prior record. |
| No eligible alternative remains | Inspect another phase, identify the unmet condition and defer. Preserve progress with no forced substitute. |
| Instructions are interrupted | Resume or switch. The experience remains unknown until explicitly confirmed. |
| One prior experience exists | Simulate confirming a repeat. Show two experiences and the journey summary. Reopening alone leaves the count at two. |

If a case fails, restore its initial history, correct the shared material or affected path and rerun both versions. Stop if the presentation obscures care, blocks access or implies that consultation earns progress. The owner reviews the comparison and remaining gaps. Paper leaves device rendering, screen readers, offline behavior and persistence unverified.


## PM-02 · Local Android review

Owner mandate of 2026-12-15. Apply the [roadmap](../product/product-roadmap.md) slice of LM-01, CA-07 and CA-08 to one synthetic learner. No time or usage gate. Editorial delivery, full personalization, evaluation, garden, accounts and distribution remain separate. Use [B/T/N/I/R and H](../design/pm-01/ensaio.md) as the test oracle. Preserve the empty history case separately.

| Stage | Input and lead | Exit evidence |
| --- | --- | --- |
| 1. Consolidate A | Approved PNG, art director | [System](../design/pm-01/art.md) linked to original |
| 2. Specify interactions | 1, owner flow decision, visual critic | Review hierarchy, every state, accessible recovery and return before UI |
| 3. Local boundary | Roadmap, architecture reviewer | Check snapshot, interruption and replay contract below |
| 4. Flutter foundation | 3, Flutter engineer | Android entry, SDK localization, adapters and fixtures build on Pixel_9 |
| 5. Components | 1–4, engineering lead | Exercise reusable controls and states in development gallery and goldens |
| 6. Journey | 2–5, engineering lead | Manual phase, loss warning, eight fixtures, three supports and audio fallback, B/T/N/I/R, explicit repeats and summary |
| 7. Refinement | 6, visual critic | Android captures, pass A per screen and component, pass B in sequence, corrected recaptures against [rubric](../../methodology/design/visual-quality-assurance.md) |
| 8. Verification | 6–7, QA and architecture reviewers | Format, analyze, unit, widget, golden, integration, offline relaunch, negative cases, narrow and enlarged layouts, focus and spoken checks |
| 9. Handoff | 8, engineering lead | Review diff, debug APK, revision, evidence and remaining gaps. Owner authorized direct integration into main |

### Reversible Android experiment

Use SDK Flutter widgets and local page state for navigation. Keep pt-BR copy and typed fixture content apart from rendering. One writer owns a versioned JSON snapshot in Android private no-backup storage through a platform channel. Atomic replacement keeps selection and confirmed experiences consistent. Read back before acknowledging an uncertain write. Block further changes during recovery, preserve unreadable data and retry the same intent. Distinguish a new explicit confirmation by sequence number. Derive totals and completed groups from confirmed events. Save return position without support history. Optional device speech uses only synthetic English phrases and an offline voice. No network service, analytics, account or personal input.

This choice avoids a database dependency for a small single-process fixture. Revisit storage before shared writes, real content or personal data. The architecture reviewer assessed the outline as reversible. Independent review led to serialized conditional writes and explicit conflict recovery. Android process restarts preserved selection and confirmed totals. See [context](../project-context.md) for the current checkpoint.

### Verification checkpoint

[Android evidence](../design/pm-02) uses Pixel_9, light theme, synthetic data only. Code revision c0bc81d includes the two corrections after the 3c3271c review. From src/mobile run `flutter test`, `flutter analyze`, `dart format --output=none --set-exit-if-changed lib test tool integration_test`, `flutter test integration_test/local_test.dart -d emulator-5554` on the dedicated fixture emulator and `flutter build apk --debug`. Run the component gallery with `flutter run -t tool/gallery.dart` separately. Integration uses the internal app ID and can replace the test installation.

| Criterion | Evidence |
| --- | --- |
| LM-01, CA-07/08 local slice | [Entry](../design/pm-02/p01.png), [Brisa](../design/pm-02/p02.png), eight synthetic activities, manual phase and loss notice. No registration or usage limit. |
| B and T | [Availability](../design/pm-02/p05.png), [one minute](../design/pm-02/p06.png), [incompatible return](../design/pm-02/p10.png) and both phase cases in flows_test.dart. |
| N | [Explore](../design/pm-02/p15.png), [unmet condition](../design/pm-02/p16.png), [deferral](../design/pm-02/p17.png). The Android N walkthrough followed R, preserving two practices. Widget cases reset H independently. |
| I | [Direct](../design/pm-02/p07.png), [steps](../design/pm-02/p08.png), [expressions](../design/pm-02/p09.png), process restart and simulated playback failure in reading_test.dart and flows_test.dart. |
| R | [Confirmation](../design/pm-02/p11.png), [success](../design/pm-02/p12.png), [relaunch](../design/pm-02/p13.png). Two practices, one repeat, one of two groups. Tests cover double tap, lost acknowledgment, stale writer, yesterday and a new explicit repeat. |
| Independent review | QA identified lost scroll position and gaps in I/R coverage. Restored the originating control and offset and extended tests. Screen review found missing rehearsal notice on [resume](../design/pm-02/p04.png) and competing actions with [no suggestion](../design/pm-02/p14.png). [Corrected resume](../design/pm-02/resumeFix.png) and [corrected selection](../design/pm-02/emptyFix.png) were recaptured on c0bc81d. Sequence review distinguished consultation, confirmation and repeat. |

The full 28-test run passed on 3c3271c. All 14 affected widget and golden tests passed again after visual corrections. The final Android integration test passed after waiting for local restoration before selecting the time control. Static analysis and formatting passed. Android [Trama](../design/pm-02/trama.png) also resumed at [320 dp](../design/pm-02/small.png) and [200% text](../design/pm-02/large.png) with [complete care after scrolling](../design/pm-02/care.png). Spoken output and pronunciation remain unverified. Leave the visual score open. No editorial or family-use approval.
