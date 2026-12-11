# Define architecture

**Purpose** — Choose a solution proportionate to risk.

**When to use** — New scope, invalidated driver or major boundary change.

**Required inputs** — Scope, quality scenarios, team constraints and data exposure.

**Relevant context** — [architecture principles](../methodology/architecture/architecture-principles.md) · [technology selection](../methodology/architecture/technology-selection.md) · [security architecture](../methodology/architecture/security-architecture.md) · [adr](../templates/architecture/adr.template.md) · [project records](../docs/README.md)

**Preconditions** — Distinguish fixed requirements from preferences.

## Execution steps

1. Rank drivers and identify evidence gaps.
2. Trace a critical path, ownership, trust boundaries and failure recovery.
3. Compare simple and alternative designs including deployment, cost and reversal. Probe uncertain assumptions safely.
4. Record the outline, significant ADRs and verification actions.

## Decision points

If a driver cannot be met, return trade-offs to scope review.

**Human approval** — Owner accepts significant commitments before implementation.

## Expected outputs

Architecture outline and applicable ADRs in docs/architecture.

**Validation criteria** — Challenge each boundary with a simpler option and a failure scenario.

**Definition of completion** — High-impact choices have authority and testable consequences.

**Next recommended workflow** — [plan mvp](plan-mvp.md) or [define product scope](define-product-scope.md). Follow the [resume rules](README.md) if interrupted.
