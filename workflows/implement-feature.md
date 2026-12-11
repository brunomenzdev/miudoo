# Implement feature

**Purpose** — Deliver one accepted increment.

**When to use** — A planned slice is ready.

**Required inputs** — Approved criteria, codebase, constraints and checks.

**Relevant context** — [completion gates](../methodology/quality/definitions-of-ready-and-done.md) · [development practices](../methodology/engineering/development-practices.md) · [contracts and migrations](../methodology/engineering/contracts-and-migrations.md) · [implementation plan](../templates/engineering/implementation-plan.template.md) · [project records](../docs/README.md)

**Preconditions** — Apply the Ready criteria for every relevant change type, resolve blocking decisions and confirm a safe workspace.

## Execution steps

1. Read affected code and tests. Map each criterion to a check.
2. Present ordered steps and recovery for substantial changes.
3. Implement the smallest vertical path then denial and recovery. Check each step.
4. Run relevant tests and, for UI changes, complete [rendered review](polish-ui.md) before acceptance. Update contracts, documentation and evidence.

## Decision points

Stop affected work for unexpected scope, data or compatibility changes.

**Human approval** — Use approved scope. Obtain authorization for consequential deviations.

## Expected outputs

Focused diff, evidence and updated project records.

**Validation criteria** — Compare actual results with all acceptance scenarios and inspect unrelated changes.

**Definition of completion** — The change is ready for review with limitations visible. A solo developer can review the diff against the criteria unless independent approval is required.

**Next recommended workflow** — [Review the feature](review-feature.md) after required checks. If visual inspection is blocked, resume [UI review](polish-ui.md) on the same revision when possible. Follow the [resume rules](README.md) if interrupted.
