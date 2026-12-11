# Definitions of ready and done

Use these gates per slice. Embed evidence in a review when a separate document adds little value.

| Change | Ready | Done |
| --- | --- | --- |
| All | Owner, bounded objective, constraints, dependencies, risk and feasible checks identified | Diff reviewed, required checks executed, evidence linked, defects resolved, docs current and recovery clear |
| Feature | Actor, outcome, exclusions, acceptance examples and approval | Normal, denied and recovery paths match criteria, with outcome measurement ready |
| Technical change | Failure or cost demonstrated, invariants, baseline and reversal specified | Compare before and after, preserve contract or verify migration, check observability |
| UI addition to either | Journey, appropriate references, direction, state matrix, devices and access needs known | [UI completion record](../../templates/quality/ui-definition-of-done.template.md) backed by rendered evidence and retests |

Combine applicable rows. Mark irrelevant checks with reasons. A missing required result is blocked, never passed. Record residual risks separately from verified behavior. [Release readiness](release-readiness.md) is a separate decision.
