# {{PROJECT_NAME}} — deployment strategy

Promote a tested build and recover safely.

> Instructions — Copy into docs/delivery/ and remove this note. Replace fields, repeat entries as needed and delete unused optional items. Link evidence. Keep proposals separate from approved decisions.

Owner {{OWNER}} · Status {{DECISION_STATUS}} · Reviewed {{REVIEW_DATE}}

## Required

- **Targets** — List environments, versions and configuration differences. {{TARGETS}}
- **Sequence** — Describe deployment, migrations and verification per stage. {{SEQUENCE}}
- **Halt** — Name signals, limits and decision authority. {{HALT}}
- **Recovery** — Specify rollback or repair, data reconciliation and retest. {{RECOVERY}}

## Optional

- **Clients** — Account for old installed versions. {{CLIENTS}}

## Decisions and unknowns

- Confirmed decisions and authority — {{DECISIONS}}
- Assumptions and validation owner — {{ASSUMPTIONS}}
- Hypotheses and disconfirming evidence to seek — {{HYPOTHESES}}
- Open questions, impact and next step — {{OPEN_QUESTIONS}}

## Validation

Rehearse the sequence against an incompatible data change.

## Related documents

[deployment and rollback](../../methodology/delivery/deployment-and-rollback.md) · [documentation governance](../../methodology/documentation-governance.md)
