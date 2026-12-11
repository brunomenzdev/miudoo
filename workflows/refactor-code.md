# Refactor code

**Purpose** — Improve structure while preserving behavior.

**When to use** — A specific maintenance obstacle is understood.

**Required inputs** — Affected boundary, expected invariants and current tests.

**Relevant context** — [completion gates](../methodology/quality/definitions-of-ready-and-done.md) · [refactoring and technical debt](../methodology/engineering/refactoring-and-technical-debt.md) · [version control and review](../methodology/engineering/version-control-and-review.md) · [project records](../docs/README.md)

**Preconditions** — Establish a reproducible baseline.

## Execution steps

1. Capture characterization tests and output examples.
2. Separate unrelated edits. Make one structural change at a time.
3. Compare behavior, contracts and relevant performance. Review diff and document rationale.

## Decision points

If behavior must change, split it into a separate scoped feature.

**Human approval** — Obtain approval for broad rewrites or changed commitments.

## Expected outputs

Small structural diff and before/after checks.

**Validation criteria** — Repeat baseline checks and investigate any difference.

**Definition of completion** — Intended behavior remains stable and the stated obstacle is reduced.

**Next recommended workflow** — [review feature](review-feature.md). Follow the [resume rules](README.md) if interrupted.
