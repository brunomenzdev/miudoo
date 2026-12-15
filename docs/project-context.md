# Miudoo project context

Reviewed 2026-12-14 · Owner: human product owner and software architect · Stage: product scope defined

**Completed [scope definition](../workflows/define-product-scope.md), steps 1–4.** On 2026-12-14 the owner delegated the remaining [scope boundaries](product/mvp-scope.md#limites-do-mvp-comercial) and [evaluation rules](product/mvp-scope.md#critérios-de-sucesso-e-interrupção). The child is the sole learner. Only confirmed activities with the child advance the journey. Finish product decisions before implementation. Implementation, outreach, data collection and release remain unapproved.

## Product and authority

Miudoo English is the first commercial offering on a shared family education platform. Prioritize Brazilian caregivers with intermediate English or some fluency who want guidance for children aged 6 months to 3 years. The adult uses the app in pt-BR. The child can participate entirely away from the screen.

The [agreed vision](product/product-vision.md) defines the intended outcome and exclusions. Preserve child-centered learning, caregiver guidance, flexible participation, human content review and child privacy. The brand remains provisional. Demand, willingness to pay, a family subscription and recurring family use remain hypotheses.

The owner decides scope, pedagogy, visual direction, architecture, data policy and release under [project instructions](../AGENTS.md). Keep Flutter for mobile per the owner's current direction. Section 14 of the vision describes an earlier proposed stack. Backend, infrastructure and identity choices remain open. No accepted ADR was identified at onboarding.

## Profile and readiness

The owner chose [Lean](../methodology/profiles.md) on 2026-12-11 for a solo mobile MVP with reversible experiments. Keep short decisions here and link [domain records](README.md) when needed. Apply deeper checks to affected work as exposure grows.

| Stage | Evidence and remaining decision |
| --- | --- |
| Initialization and discovery | Product direction and owner established. Published alternatives compared. The founder wants daily guidance within a longer journey, a choice of alternatives and freedom to explore. New content and detailed history are separate purchase and renewal hypotheses. Independent demand and family use remain unverified. |
| Product scope and MVP planning | The owner prioritized short journeys per phase and one prominent, low-effort recommendation at a time. Selection and fallback rules are approved. Scope is defined. Evaluation baselines remain unknown. Planning has not started. Budget, timing and pilot platform remain open. |
| UX and visual discovery | Map interruption, cancellation and return with the chosen audience. The named inspirations still need permitted examples, provenance and analysis. |
| Art direction and design system | [Design principles](design/design-principles.md) guide exploration. The owner has yet to approve an original visual direction, semantic tokens and component states. |
| Architecture and implementation | The previous Flutter prototype was removed at the owner’s request. Access rules and offline behavior are defined at product level. Identity provider, persistence, content updates, synchronization and offline protection mechanisms remain open. Record consequential commitments as [ADRs](../methodology/architecture/decision-records.md). |
| Quality and release | Device accessibility, visual evidence, qualified editorial review, distribution, observation and recovery are open. |

## Next decision

Await owner direction on the next workflow. Keep the [exploratory comparison](product/product-discovery.md#experimento-proposto-para-decisão) separate from continuity and commercial evaluation. Pricing, pilot platform, sales channel and renewal handling after the payer leaves remain open. Live transactions, messaging, real data collection and birthday marketing remain unapproved for execution.

## Checks triggered by risk

- **Design.** Follow [Design Engineering](../methodology/design/design-engineering.md). Extract visual relationships from permitted sources and compare original alternatives on the same activity choice. Inspect real renders with synthetic fixtures, narrow layouts, enlarged text, screen readers, contrast, reduced motion and recovery states. Record device, revision, findings and retests per [visual QA](../methodology/design/visual-quality-assurance.md). Review external skills for Flutter fit, licensing and security before any approved installation.
- **Content.** Treat the catalog as draft material. Before family use, obtain qualified human review of age, readiness, supervision, alternatives and stopping cues. Verify correction and withdrawal under CE-04 and CE-10, including the risk of offline access for up to seven days.
- **Data and access.** Before real data use, complete the impact assessment and [qualified reviews](product/mvp-scope.md#validações-antes-do-uso-real), including ECA Digital applicability, authority, minimum fields, retention and deletion. Verify server-side isolation across families and children, revoked access and pending offline writes with negative tests before sharing real data.
- **Distribution.** Reassess the profile at changes to data, scope or deployment. Use Standard readiness for continuous production. Resolve application identity and signing, verify the intended target, and establish release authority, observation and recovery before distribution.
