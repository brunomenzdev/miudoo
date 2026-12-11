# Review feature

**Purpose** — Determine whether a change meets its commitment.

**When to use** — Before acceptance or after corrections.

**Required inputs** — Diff, criteria, risk and reported evidence.

**Relevant context** — [version control and review](../methodology/engineering/version-control-and-review.md) · [definitions of ready and done](../methodology/quality/definitions-of-ready-and-done.md) · [security and privacy](../methodology/quality/security-and-privacy.md) · [definition of done](../templates/quality/definition-of-done.template.md) · [project records](../docs/README.md)

**Preconditions** — Identify the exact revision and applicable gates.

## Execution steps

1. Trace changed behavior against criteria, exclusions and prior contracts.
2. Inspect failure handling, security and data effects. Reproduce priority checks. For UI changes inspect rendered evidence for this revision. Repeat missing, invalidated or independently required checks.
3. Report findings with impact and reproduction. Request correction and recheck the affected revision.
4. Record completion status, evidence gaps and residual risks.

## Decision points

Block unmet criteria. Route visual defects to polish and other defects to implementation.

**Human approval** — Follow project merge authority and obtain approval for any changed acceptance terms.

## Expected outputs

Review findings, disposition and linked evidence under docs/quality or the change review.

**Validation criteria** — Verify documented results against the reviewed revision.

**Definition of completion** — Every applicable gate is supported before marking done.

**Next recommended workflow** — Return defects to [implementation](implement-feature.md) or [UI review](polish-ui.md). On acceptance, stop at handoff unless [another slice](plan-mvp.md) or a [release](release-product.md) is in scope. Follow the [resume rules](README.md) if interrupted.
