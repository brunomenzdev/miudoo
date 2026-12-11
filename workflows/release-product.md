# Release product

**Purpose** — Promote an authorized change and validate its effects.

**When to use** — A reviewed candidate is available.

**Required inputs** — Exact build, readiness record, deployment plan and authority.

**Relevant context** — [release readiness](../methodology/quality/release-readiness.md) · [deployment and rollback](../methodology/delivery/deployment-and-rollback.md) · [operational readiness](../methodology/delivery/operational-readiness.md) · [incident management](../methodology/delivery/incident-management.md) · [release plan](../templates/delivery/release-plan.template.md) · [project records](../docs/README.md)

**Preconditions** — Confirm candidate identity, recovery and monitoring before deployment.

## Execution steps

1. Check evidence, support, migration compatibility and stop conditions.
2. Record go or hold with authority. Stop on hold.
3. Promote in approved stages. Compare smoke checks, data integrity and user signals at each stage.
4. Halt and recover on breach. Escalate incidents. Record actual outcomes and review the observation window.

## Decision points

If release is unauthorized, prepare the plan only. Recheck changed candidates.

**Human approval** — Require established release authorization and separate authority for destructive recovery.

## Expected outputs

Decision, deployment log and post-release findings in docs/delivery.

**Validation criteria** — Verify live behavior, costs, guardrails and recovery status.

**Definition of completion** — Outcome and residual impact are known, with follow-up assigned.

**Next recommended workflow** — [discover product](discover-product.md) or [plan mvp](plan-mvp.md). Follow the [resume rules](README.md) if interrupted.
