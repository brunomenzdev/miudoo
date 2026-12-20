# Miudoo project context

PM-02 merged on 2026-12-15 in [PR #2](https://github.com/brunomenzdev/miudoo/pull/2). The local `feat/miudoo-end-to-end` experiment builds on f2b477b. Its [Android debug app](../src/mobile) keeps the eight legacy fixtures separate from 32 internal drafts. It supports an offline notebook and an optional [Windows test service](../src/server/README.md) for shared profiles, sync, privacy operations and simulated subscriptions. Drafts do not count toward CE-06 or CE-07. The service, identity inbox and billing channel are for synthetic checks only. Outreach, personal data and distribution remain unauthorized.

## Delivery and review

- [PM-02.5 · draft PR #4](https://github.com/brunomenzdev/miudoo/pull/4) is open from `feat/pm025-field` (a404c7b) to `main` (aadcdfe). The [visual candidate](design/design-principles.md#candidata-pm-025) awaits owner review.
- [PM-03 · draft PR #5](https://github.com/brunomenzdev/miudoo/pull/5) targets `feat/pm025-field` to isolate the experimental catalog. `feat/pm03-content-engine` preserves c617fd3 and efd72d3 from `local/pm03-catalog`. After #4 merges, verify the base and diff against `main` before integrating #5.
- Regression at efd72d3 passed formatting, Flutter analysis, 27 tests, the Android integration journey on the dedicated DeliveryTest emulator and debug APK build. The [synthetic audit](architecture.md#pm-03-local-synthetic-experiment) reports 0/16 free and 0/16 subscription. Prior Android checks covered live correction, suspension, withdrawal of the last option and journal recovery after cold start.
- Pending work includes listening to TalkBack and English speech on Android, designating independent reviewers, measuring effort for one journey and resolving offline trust and delivery. Family use remains unauthorized.

The [Pixel_9 results](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/engineering/implementation-plan.md#verification-checkpoint) and [captures](https://github.com/brunomenzdev/miudoo/tree/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-02/caderno) establish prior synthetic coverage only. The retired prototype and its [tests and golden](https://github.com/brunomenzdev/miudoo/tree/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/src/mobile/test) and [integration scenario](https://github.com/brunomenzdev/miudoo/tree/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/src/mobile/integration_test) remain in Git.

## Decisions and open questions

- **19/12/2026 · Atividade · direção visual aprovada pelo responsável.** Reservar o jardim à tela Jardim e aos resumos de progresso. Usar [cenas da primeira infância e do aprendizado](design/design-principles.md#linguagem-visual-da-infância-e-do-aprendizado) nas atividades e rotinas. Permitir [celebração breve](design/design-principles.md#5-gamificação-e-linguagem) somente após gravar uma vivência confirmada, inclusive uma repetição.

- [Vision](product/product-vision.md) and [MVP scope and acceptance](product/mvp-scope.md) define the commercial target. Brand clearance, demand, sustained use, willingness to pay and baselines remain open. The [adult study](product/product-discovery.md#experimento-proposto-para-decisão) needs separate approval.
- [Roadmap](product/product-roadmap.md) records PL-01 to PL-06. Editorial capacity, devices, dates, budget, price, pilot platform, sales channel and renewal after payer departure are unresolved.
- [Architecture](architecture.md) covers local decisions. Content delivery, offline protection, production storage, identity, synchronization, backend and infrastructure remain open. Record consequential decisions with owner approval.

## Checks triggered by risk

- **Design.** Inspect actual renders with synthetic data against the approved system. Check rights and provenance before using external references.
- **Content.** Treat the catalog as draft material. Before family use, obtain qualified human review of age, readiness, supervision, alternatives and stopping cues. Verify correction and withdrawal under CE-04 and CE-10, including the risk of offline access for up to seven days.
- **Data and access.** Before real data use, complete the impact assessment and [qualified reviews](product/mvp-scope.md#validações-antes-do-uso-real), including ECA Digital applicability, authority, minimum fields, retention and deletion. Verify server-side isolation across families and children, revoked access and pending offline writes with negative tests before sharing real data.
- **Distribution.** Resolve application identity and signing, verify the intended target, and establish release authority, observation and recovery before distribution.
