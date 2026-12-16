# Miudoo project context

PM-02 merged on 2026-12-15 in [PR #2](https://github.com/brunomenzdev/miudoo/pull/2). The only application is [src/mobile](../src/mobile). It implements the internal Android slice of LM-01, CA-07 and CA-08 with one fictional learner, guided choice and eight draft activities. They do not count toward CE-06 or CE-07. Outreach, personal data and distribution remain unauthorized.

## Next decision

[PM-02.5](product/product-roadmap.md#refinamento-interno) is ready for internal review on `feat/pm025-field` (commit `feat: refine field notebook reading, selection and confirmed progress`, based on aadcdfe). The owner decides final identity. Two render passes included independent critique, 390 dp screens, short 320 dp at 200% and native Android inspection. Formatting, analysis, 15 tests, the Android journey on dedicated FieldTest (Pixel 9 profile) and debug APK passed. See [draft PR #4](https://github.com/brunomenzdev/miudoo/pull/4) at a404c7b.

PM-03 is confined to `local/pm03-catalog` (commit `feat: exercise versioned synthetic catalogs and withdrawal offline`). [Reproduction and limits](architecture.md#pm-03-local-synthetic-experiment). Analysis, 26 tests and debug build passed. A running FieldTest APK accepted v2 with a correction and suspension, then v3 withdrawing the last dawn option. The CLI reports 0/16 free and 0/16 subscription. Next, harden retry and expiry navigation and consolidate the repeated gap notice. No publishing authority or independent pedagogical review. The current [Caderno de campo direction](design/design-principles.md#caderno-de-campo-no-android) remains approved. Before family use, listen to TalkBack reading order and English pronunciation on Android. The [Pixel_9 results](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/engineering/implementation-plan.md#verification-checkpoint) and [captures](https://github.com/brunomenzdev/miudoo/tree/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-02/caderno) establish prior synthetic coverage only. The retired prototype and its [tests and golden](https://github.com/brunomenzdev/miudoo/tree/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/src/mobile/test) and [integration scenario](https://github.com/brunomenzdev/miudoo/tree/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/src/mobile/integration_test) remain in Git.

## Decisions and open questions

- [Vision](product/product-vision.md) and [MVP scope and acceptance](product/mvp-scope.md) define the commercial target. Brand clearance, demand, sustained use, willingness to pay and baselines remain open. The [adult study](product/product-discovery.md#experimento-proposto-para-decisão) needs separate approval.
- [Roadmap](product/product-roadmap.md) records PL-01 to PL-06. Editorial capacity, devices, dates, budget, price, pilot platform, sales channel and renewal after payer departure are unresolved.
- [Architecture](architecture.md) covers local decisions. Content delivery, offline protection, production storage, identity, synchronization, backend and infrastructure remain open. Record consequential decisions with owner approval.

## Checks triggered by risk

- **Design.** Inspect actual renders with synthetic data against the approved system. Check rights and provenance before using external references.
- **Content.** Treat the catalog as draft material. Before family use, obtain qualified human review of age, readiness, supervision, alternatives and stopping cues. Verify correction and withdrawal under CE-04 and CE-10, including the risk of offline access for up to seven days.
- **Data and access.** Before real data use, complete the impact assessment and [qualified reviews](product/mvp-scope.md#validações-antes-do-uso-real), including ECA Digital applicability, authority, minimum fields, retention and deletion. Verify server-side isolation across families and children, revoked access and pending offline writes with negative tests before sharing real data.
- **Distribution.** Resolve application identity and signing, verify the intended target, and establish release authority, observation and recovery before distribution.
