# Documentation

Index of the living documents. History lives in Git (tags and commits), not
in this tree. Product and design documents are written in pt-BR; engineering
and operations documents in English.

## Documents

| Document | Owns |
|---|---|
| [product.md](product.md) | Vision, audience, open hypotheses |
| [scope-v1.md](scope-v1.md) | The v1.0 cut: what is in, what is out, launch gates |
| [requirements/experience.md](requirements/experience.md) | Onboarding, daily guidance, recommendation and progression requirements (IDs preserved) |
| [requirements/content.md](requirements/content.md) | Catalog and editorial operation requirements (CE IDs) |
| [requirements/family-privacy.md](requirements/family-privacy.md) | Family account, privacy and notification requirements (CA/PD/NC IDs) |
| [requirements/commercial.md](requirements/commercial.md) | Monetization, billing and evaluation requirements (MO/CB/AV IDs) |
| [design.md](design.md) | Current visual system: tokens, motion, accessibility, review criteria |
| [architecture.md](architecture.md) | What exists today: mobile, test service, local data, synthetic/production boundary, open decisions |
| [development.md](development.md) | Setup, emulators, tests, internal service operation, CI |
| [roadmap.md](roadmap.md) | Current status and next steps — the only place status is stated, always dated |
| `decisions/` | Short ADRs for consequential decisions (stack, identity, billing) |

Requirement IDs (CE/PG/PR/CA/PD/MO/CB/NC/LM/AV) are stable across file
moves; cite the ID, not the old file path.

## Which document wins in a conflict

1. **Scope:** [scope-v1.md](scope-v1.md) over [requirements/](requirements/)
   over [product.md](product.md). If the v1.0 cut excludes something a
   requirement describes, the cut wins until the owner changes it.
2. **What exists:** [architecture.md](architecture.md) and the code over any
   product document. A requirement describing a flow does not mean the flow
   is implemented or authorized for real use.
3. **Status:** [roadmap.md](roadmap.md) only, with its date. No other
   document may claim something is "draft", "backlog" or "awaiting review";
   if it does, it is stale.
4. **Design:** [design.md](design.md) over screenshots, prototypes and
   historical references in Git.
5. **Operation:** [development.md](development.md) over command snippets in
   any other document, including `src/server/README.md`.

## Rules for keeping this tree honest

- Every document states owner, date and status at the top.
- Transitional state (branches, PRs, test runs, screen status) belongs in
  [roadmap.md](roadmap.md) or in GitHub — never in product, design or
  architecture documents.
- When a subject changes, update its canonical document in the same change;
  do not add a second copy elsewhere.
- Archived material (discovery notes, mission prompts, old boards) stays in
  Git history behind a tag, not in `docs/`.
