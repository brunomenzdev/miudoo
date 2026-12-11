# {{PROJECT_NAME}} — deployment architecture

Describe the runtime and failure boundaries.

> Instructions — Copy into docs/architecture/ and remove this note. Replace fields, repeat entries as needed and delete unused optional items. Link evidence. Keep proposals separate from approved decisions.

Owner {{OWNER}} · Status {{DECISION_STATUS}} · Reviewed {{REVIEW_DATE}}

## Required

- **Topology** — Assign runtimes, data stores, networks and owners. {{TOPOLOGY}}
- **Capacity** — Record demand assumptions, cost and scaling triggers. {{CAPACITY}}
- **Failures** — Define degradation, recovery objectives and restore path. {{FAILURES}}
- **Signals** — Link health indicators, thresholds and response. {{SIGNALS}}

## Optional

- **Regions** — Explain placement constraints. {{REGIONS}}

## Decisions and unknowns

- Confirmed decisions and authority — {{DECISIONS}}
- Assumptions and validation owner — {{ASSUMPTIONS}}
- Hypotheses and disconfirming evidence to seek — {{HYPOTHESES}}
- Open questions, impact and next step — {{OPEN_QUESTIONS}}

## Validation

Trace a failed dependency to an alert and recovery action.

## Related documents

[deployment and reliability](../../methodology/architecture/deployment-and-reliability.md) · [documentation governance](../../methodology/documentation-governance.md)
