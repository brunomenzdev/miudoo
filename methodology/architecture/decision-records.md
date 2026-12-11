# Decision records

Use an ADR when reversing a choice would involve significant migration, cost, risk, coordination or externally visible behavior. Keep routine details in the implementation plan.

1. Copy the [ADR](../../templates/architecture/adr.template.md) into `docs/architecture/adr/` with the next available four-digit prefix and descriptive kebab-case title.
2. Mark Proposed. Link drivers, compare alternatives including the simplest, name the trade-off and seek the appropriate decision owner.
3. Record Accepted or Rejected with date and rationale. Link affected contracts, plans and tests.
4. When a trigger fires reassess the evidence. Mark obsolete choices Deprecated or link a replacement as Superseded in both directions. Preserve the historical rationale.
