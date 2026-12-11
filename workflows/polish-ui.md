# Polish ui

**Purpose** — Correct observed interface defects.

**When to use** — Any changed interface or reported visual issue.

**Required inputs** — Runnable revision or identified execution blocker, expected direction and fixtures.

**Relevant context** — [completion gates](../templates/quality/ui-definition-of-done.template.md) · [visual quality assurance](../methodology/design/visual-quality-assurance.md) · [ai design anti patterns](../methodology/design/ai-design-anti-patterns.md) · [design review](../templates/design/design-review.template.md) · [project records](../docs/README.md)

**Preconditions** — Identify affected states and safe test data.

## Execution steps

1. Render and capture the review matrix. Record unavailable tools.
2. Inspect task hierarchy, reflow, interactions and accessibility. Rank findings by user impact.
3. Fix the smallest relevant source of each issue. Repeat comparisons and record evidence.

## Decision points

If rendering is blocked provide reproduction steps and leave review incomplete.

**Human approval** — Seek approval for intentional direction changes and baseline replacements.

## Expected outputs

Design review with revision, evidence and outstanding defects.

**Validation criteria** — Reproduce the original failure and verify correction across affected states.

**Definition of completion** — Required rendered checks pass and visual defects are resolved.

**Next recommended workflow** — [review feature](review-feature.md). Follow the [resume rules](README.md) if interrupted.
