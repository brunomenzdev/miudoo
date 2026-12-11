# Resolve technical debt

**Purpose** — Reduce a demonstrated recurring cost.

**When to use** — Recurring defects, slow maintenance or identified risk.

**Required inputs** — Debt symptom, evidence and ownership.

**Relevant context** — [refactoring and technical debt](../methodology/engineering/refactoring-and-technical-debt.md) · [technical debt](../templates/engineering/technical-debt.template.md) · [project records](../docs/README.md)

**Preconditions** — Agree on the observable improvement.

## Execution steps

1. Estimate cost of delay and failure impact.
2. Compare deferral, containment and removal. Select a bounded change.
3. Use refactoring or scoped feature work as appropriate. Measure again and update the register.

## Decision points

For deferral record trigger and owner. Reopen if the symptom persists.

**Human approval** — Confirm material priority changes, migration risk and new commitments.

## Expected outputs

Updated debt record and evidence of mitigation or explicit deferral.

**Validation criteria** — Compare against the original symptom and verify regressions.

**Definition of completion** — Residual exposure and next review are owned.

**Next recommended workflow** — [refactor code](refactor-code.md) or [implement feature](implement-feature.md). Follow the [resume rules](README.md) if interrupted.
