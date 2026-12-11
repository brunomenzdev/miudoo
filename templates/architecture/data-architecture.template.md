# {{PROJECT_NAME}} — data architecture

Protect meaning and integrity across the data lifecycle.

> Instructions — Copy into docs/architecture/ and remove this note. Replace fields, repeat entries as needed and delete unused optional items. Link evidence. Keep proposals separate from approved decisions.

Owner {{OWNER}} · Status {{DECISION_STATUS}} · Reviewed {{REVIEW_DATE}}

## Required

- **Facts** — Name authoritative writers, keys, readers and classification. {{FACTS}}
- **Consistency** — Define constraints, transactions and conflict handling. {{CONSISTENCY}}
- **Lifecycle** — Describe retention, deletion, backup and restoration. {{LIFECYCLE}}
- **Change** — Plan migration, validation and reconciliation. {{CHANGE}}

## Optional

- **Growth** — Estimate volume and cost assumptions. {{GROWTH}}

## Decisions and unknowns

- Confirmed decisions and authority — {{DECISIONS}}
- Assumptions and validation owner — {{ASSUMPTIONS}}
- Hypotheses and disconfirming evidence to seek — {{HYPOTHESES}}
- Open questions, impact and next step — {{OPEN_QUESTIONS}}

## Validation

Walk duplicate writes, deletion and restore against invariants.

## Related documents

[data and integrations](../../methodology/architecture/data-and-integrations.md) · [documentation governance](../../methodology/documentation-governance.md)
