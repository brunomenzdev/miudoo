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
| 9. Handoff | 8, engineering lead | Review diff, debug APK, revision, evidence and remaining gaps. Deliver through a pull request without merging |

### Reversible Android experiment

Use Flutter widgets with the template Material UI library and local page state for navigation. Keep pt-BR copy and typed fixture content apart from rendering. One writer owns a versioned JSON snapshot in Android private no-backup storage through a platform channel. Atomic replacement keeps selection and confirmed experiences consistent. Read back before acknowledging an uncertain write. Block further changes during recovery, preserve unreadable data and retry the same intent. Distinguish a new explicit confirmation by sequence number. Derive totals and completed groups from confirmed events. Save return position without support history. Optional device speech uses only synthetic English phrases and an offline voice. No network service, analytics, account or personal input.

This choice avoids a database dependency for a small single-process fixture. Revisit storage before shared writes, real content or personal data. The current experiment uses serialized conditional writes and explicit conflict recovery. Android process restarts preserved selection and confirmed totals. See [context](../project-context.md) for the current checkpoint.

### Verification checkpoint

The current PM-02 goal requires a pull request and preserves the previous application. The [new project](../../src/caderno) at 3e7e7dc has the same Git tree as the independent build at local checkpoint 4dec392. Development started at 153f768 with the approved PM-01 documents restored separately. The previous Android project and evidence remain available. No harness changes or distribution.

Follow the [build and manual checks](../../src/caderno/README.md) on a dedicated Pixel_9. Format and analysis passed and all 13 unit, widget and golden tests passed in the delivery worktree. The Android integration walkthrough passed at fcc747c with injected storage and speech failure. The last refinement removed a duplicate warning on resume. Five affected tests, a debug build and a cold resume passed after that change. APK SHA-256 `3767d443a43e143712569b773a17515d052705afaccb4cf922a8a91d6a5d1263`.

| Scope | Pixel_9 evidence and result |
| --- | --- |
| Local entry | [Manual selection and loss notice](../design/pm-02/caderno/01-entry.png), [Brisa](../design/pm-02/caderno/02-today.png), [Trama](../design/pm-02/caderno/16-story.png). One synthetic learner. No account, network service or usage limit. Empty history and missing catalog tested separately. |
| B and T | [Change availability](../design/pm-02/caderno/06-change.png), [shorter activity](../design/pm-02/caderno/07-short.png), [return](../design/pm-02/caderno/08-return.png) and [rest](../design/pm-02/caderno/18-rest.png). Both swaps preserve prior credit. The return explains the changed conditions. |
| N | [No suggestion](../design/pm-02/caderno/12-none.png), [visit](../design/pm-02/caderno/13-visit.png), [condition](../design/pm-02/caderno/14-condition.png), [defer](../design/pm-02/caderno/15-defer.png). The Android sequence retained two practices after R. The widget test also starts N with one. |
| I | [Direct](../design/pm-02/caderno/03-reading.png), [steps](../design/pm-02/caderno/04-steps.png), [expressions](../design/pm-02/caderno/19-expressions.png), [audio fallback](../design/pm-02/caderno/05-audio.png) and [resume](../design/pm-02/caderno/17-resume.png). Forced process stop offline retained T1 and zero new events. |
| R | [Confirm](../design/pm-02/caderno/09-confirm.png), [recorded](../design/pm-02/caderno/10-recorded.png), [summary](../design/pm-02/caderno/11-summary.png). A stale button could previously submit twice before repaint. Binding confirmation to the revision fixed it. Two taps offline on the installed APK created one event for T3. [Cold relaunch](../design/pm-02/caderno/20-relaunch.png) retained two practices including H. Automated tests also cover lost acknowledgment, conflict, retry, unreadable data, yesterday and a new explicit repeat. |

One Visual Critic invocation reviewed 17 synthetic light-theme captures at 5daae35 in sequence. Corrections covered spacing around translations, repeated steps, repeated conditions during phase visits, singular minutes, alternative weights and link placement. Reviewed the affected renders again. Images 14 and 15 are from the first walkthrough. Images 01–13 and 19 reflect fcc747c, with native captures 16, 18 and 20 on that build. The [320 dp enlarged view](../design/pm-02/caderno/21-large.png), [care after scrolling](../design/pm-02/caderno/22-care.png), resume and [TalkBack focus](../design/pm-02/caderno/talkback.png) use 4dec392.

Widget journeys passed at 320 and 390 dp with 100% and 200% text. Target, label and contrast checks passed on Today. Native enlarged-text inspection used disabled animations. TalkBack was bound and focus was visible. Device speech completed without an error indicator. Spoken reading order and English pronunciation still need listening review. No visual score, child use, editorial approval or distribution is implied.
