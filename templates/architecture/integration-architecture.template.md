# {{PROJECT_NAME}} — integration architecture

Define ownership across system boundaries.

> Instructions — Copy into docs/architecture/ and remove this note. Replace fields, repeat entries as needed and delete unused optional items. Link evidence. Keep proposals separate from approved decisions.

Owner {{OWNER}} · Status {{DECISION_STATUS}} · Reviewed {{REVIEW_DATE}}

## Required

- **Parties** — Name producer, consumer and contract owner. {{PARTIES}}
- **Exchange** — Specify transport, schema, version and identity. {{EXCHANGE}}
- **Delivery** — Define timeouts, ordering, retry and duplicate handling. {{DELIVERY}}
- **Recovery** — Explain replay, error routing and reconciliation. {{RECOVERY}}

## Optional

- **Limits** — Record quotas and capacity. {{LIMITS}}

## Decisions and unknowns

- Confirmed decisions and authority — {{DECISIONS}}
- Assumptions and validation owner — {{ASSUMPTIONS}}
- Hypotheses and disconfirming evidence to seek — {{HYPOTHESES}}
- Open questions, impact and next step — {{OPEN_QUESTIONS}}

## Validation

Simulate a lost acknowledgment and identify the final state.

## Related documents

[data and integrations](../../methodology/architecture/data-and-integrations.md) · [documentation governance](../../methodology/documentation-governance.md)
