# {{PROJECT_NAME}} — api contract

Define an interface from the consumer perspective.

> Instructions — Copy into docs/engineering/ and remove this note. Replace fields, repeat entries as needed and delete unused optional items. Link evidence. Keep proposals separate from approved decisions.

Owner {{OWNER}} · Status {{DECISION_STATUS}} · Reviewed {{REVIEW_DATE}}

## Required

- **Operation** — Name method or event, version, caller and authority. {{OPERATION}}
- **Input** — Describe fields, types, constraints and example. {{INPUT}}
- **Output** — Define status, payload and observable effects. {{OUTPUT}}
- **Errors** — Map codes to recovery and retry safety. {{ERRORS}}
- **Compatibility** — Specify duplicate behavior, limits and migration window. {{COMPATIBILITY}}

## Optional

- **Examples** — Include sanitized request and response pairs. {{EXAMPLES}}

## Decisions and unknowns

- Confirmed decisions and authority — {{DECISIONS}}
- Assumptions and validation owner — {{ASSUMPTIONS}}
- Hypotheses and disconfirming evidence to seek — {{HYPOTHESES}}
- Open questions, impact and next step — {{OPEN_QUESTIONS}}

## Validation

Check producer and consumer agreement for invalid, duplicate and successful requests.

## Related documents

[contracts and migrations](../../methodology/engineering/contracts-and-migrations.md) · [documentation governance](../../methodology/documentation-governance.md)
