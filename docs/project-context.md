# Miudoo project context

Reviewed 2026-12-11 · Owner: human product owner and software architect · Stage: focused discovery before MVP scope

**Resume with [product discovery](../workflows/discover-product.md), steps 1–3.** The owner approved methodology adoption and onboarding. The first MVP scope, family outreach, data collection, implementation and release still need authorization.

## Product and authority

Miudoo English is the first commercial offering on a shared family education platform. The initial audience is Brazilian caregivers who want to introduce English into family routines and may lack confidence or preparation time. The adult uses the app in pt-BR. The child can participate entirely away from the screen.

The [agreed vision](product/product-vision.md) defines the intended outcome and exclusions. Preserve the adult focus, flexible participation, human content review and child privacy. The brand remains provisional. Demand, willingness to pay, a family subscription and the proposed weekly experience metric remain hypotheses.

The owner decides scope, pedagogy, visual direction, architecture, data policy and release under [project instructions](../AGENTS.md). Keep Flutter for mobile per the owner's current direction. Section 14 of the vision describes an earlier proposed stack. Backend, infrastructure and identity choices remain open. No accepted ADR was identified at onboarding.

## Profile and readiness

The owner chose [Lean](../methodology/profiles.md) on 2026-12-11 for a solo mobile MVP with reversible experiments. Keep short decisions here and link [domain records](README.md) when needed. Apply deeper checks to affected work as exposure grows.

| Stage | Evidence and remaining decision |
| --- | --- |
| Initialization and discovery | Product direction and owner established. No documented family observations or current workaround found in the repository. Check for existing evidence before proposing research. |
| Product scope and MVP planning | Choose one audience, task, exclusions, success measure, failure recovery and stop rule. Sequence work only after scope approval. Budget, timing and pilot platform remain open. |
| UX and visual discovery | The prototype illustrates a flow. Map interruption, cancellation and return with the chosen audience. The named inspirations still need permitted examples, provenance and analysis. |
| Art direction and design system | [Design principles](design/design-principles.md) guide exploration. The owner has yet to approve an original visual direction, semantic tokens and component states. |
| Architecture and implementation | Local Flutter prototype exists. Determine persistence, content updates, access boundaries and offline needs from the accepted scope. Record consequential commitments as [ADRs](../methodology/architecture/decision-records.md). |
| Quality and release | Test sources exist. Execution, device accessibility, visual evidence, qualified editorial review, distribution, observation and recovery are open. |

## Prototype evidence

Source review at Miudoo revision `56bb5b1`. The [Flutter app](../src/miudoo_english/lib/app.dart) uses an [embedded catalog](../src/miudoo_english/lib/content/catalog.dart) and [in-memory state](../src/miudoo_english/lib/state/prototype_state.dart). Android and web targets exist. There is no versioned iOS target, account service or durable storage. Restarting the process loses drafts and history. Use synthetic data only.

- Completing the adult exercises earns XP and drives active days. [Recording an experience](../src/miudoo_english/lib/screens/application_screen.dart) is a separate action. Distinguish rehearsal, activity with a child and adult study when evaluating value.
- Confident adults can skip explanation but still need both exercises to complete a lesson. Check whether this blocks the intended advanced path before making it a requirement.
- [State tests](../src/miudoo_english/test/prototype_state_test.dart) and [widget tests](../src/miudoo_english/test/experience_flow_test.dart) cover retry, resume, rewards and recording rules. See [local commands](../README.md#local-prototype). No runtime results or rendered review were established by this onboarding.

## Next decision

1. Ask the owner for any existing, anonymized evidence of a recent attempt to introduce English during a routine. Identify the trigger, workaround, friction and outcome. If evidence is unavailable, label the account hypothetical and compare alternatives including doing nothing.
2. **Candidate for discussion only.** Can a caregiver prepare one expression, put the phone away and use it naturally? A possible walkthrough uses the existing prototype and synthetic data. Look for understanding and independent preparation. Treat continued screen dependence, confusion after interruption or a simpler existing workaround as reasons to revise the idea. A walkthrough alone cannot establish real family use.
3. Agree what evidence would advance, narrow or stop the experiment. Obtain authorization before any outreach or collection. When the need is clear, use [scope definition](../workflows/define-product-scope.md) to agree on a minimal journey, an observable outcome, explicit exclusions and one failure case. The first implementation increment is **unapproved**.

## Checks triggered by risk

- **Design.** Follow [Design Engineering](../methodology/design/design-engineering.md). Extract visual relationships from permitted sources and compare original alternatives on the same preparation task. Inventory the [theme](../src/miudoo_english/lib/theme/app_theme.dart) and [editorial widgets](../src/miudoo_english/lib/widgets/editorial.dart) before adding components. Inspect real renders with synthetic fixtures, narrow layouts, enlarged text, screen readers, contrast, reduced motion and recovery states. Record device, revision, findings and retests per [visual QA](../methodology/design/visual-quality-assurance.md). Review external skills for Flutter fit, licensing and security before any approved installation.
- **Content.** Treat the catalog as draft material. Before family use, obtain qualified human review of age, readiness, supervision, alternatives and stopping cues. Decide how to correct or withdraw content embedded in a build.
- **Data and access.** Free text can reveal child information. Before real data use, justify each field, assess applicable obligations with qualified reviewers and define access, retention and deletion. If sharing is introduced, verify server-side family isolation and revoked access with negative tests.
- **Distribution.** Reassess the profile at changes to data, scope or deployment. Use Standard readiness for continuous production. Resolve the [Android application ID and signing](../src/miudoo_english/android/app/build.gradle.kts), verify the intended target, and establish release authority, observation and recovery before distribution.
