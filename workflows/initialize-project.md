# Initialize project

**Purpose** — Turn an idea into a scoped plan. Implementation is a separate step.

**When to use** — New template copy or onboarding an existing product.

**Required inputs** — Idea or current product, decision owner and known restrictions. A solo developer can be the owner.

**Relevant context** — [profiles](../methodology/profiles.md) · [lifecycle](../methodology/lifecycle.md) · [project context](../templates/project-context.template.md) · [project records](../docs/README.md)

**Preconditions** — Inspect existing records and protect prior work.

## Execution steps

1. Summarize the idea, product type, primary user, task, problem and current workaround. Ask only for material gaps.
2. Inventory constraints, personal data, deployment, budget, deadlines and known evidence. Recommend a profile with rationale.
3. Create or update docs/project-context.md using the [context template](../templates/project-context.template.md). For existing products link authoritative decisions where they live.
4. **Lean default** — Record the intended outcome, scope and exclusions, simplest solution, first slice, success and failure checks, risks and next action in that one file. If these are clear, skip to step 6. No standalone research, roadmap or planning documents are needed.
5. For material gaps or deeper [profile requirements](../methodology/profiles.md), use only the relevant steps of [discovery](discover-product.md), [scope definition](define-product-scope.md), [architecture](define-architecture.md) or [MVP planning](plan-mvp.md). Schedule later verification when a build exists.
6. Apply conditional requirements at every depth. Map human tasks and recovery. For major UI [establish direction](define-design.md) from references. Skip visual work for headless services. Record significant architecture choices as ADRs.
7. Check scope, constraints, safety, evidence and authority. Group outstanding decisions for the owner. Record readiness, blockers and where to resume. End initialization before code.

## Decision points

For a new product, use the supplied person, task and cost of failure. Ask only if a missing answer changes the plan. For an existing product, compare approved documents with the working system and address only gaps relevant to the objective.

When discovery changes the idea revisit affected scope. With missing approval keep downstream work provisional.

**Human approval** — The owner confirms scope, major direction and consequential technical decisions. Count explicit decisions already supplied. Ask only about outstanding commitments.

## Expected outputs

Project context with an actionable next slice, plus any records required by risk or profile.

**Validation criteria** — Trace the first increment to a user need, approved boundary, architecture and test. Check every unresolved blocker.

**Definition of completion** — The owner can see what is ready and what still blocks execution.

**Next recommended workflow** — Resume [discovery](discover-product.md) for unresolved needs or [MVP planning](plan-mvp.md) for sequencing gaps. Begin [feature implementation](implement-feature.md) only when explicitly requested and ready. An existing request can cover both stages. Follow the [resume rules](README.md) if interrupted.
