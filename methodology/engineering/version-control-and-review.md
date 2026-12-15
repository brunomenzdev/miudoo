# Version control and review

Inspect the current branch and working tree. Preserve unrelated edits. Follow repository policy for short-lived branches and commit scope. Keep each change independently reviewable and reversible. Separate formatting churn, generated output and behavior changes.

Describe purpose, linked criteria, trade-offs, checks run, omitted checks and recovery. Review the diff from user behavior through permissions, state transitions, failure handling and compatibility. Mark findings by impact and provide reproduction steps. Resolve blockers, rerun affected checks and update evidence after revisions. Follow established merge authority.

## Pull request handoff

Draft locally using these headings. Link existing reviews. Check the intended remote, base, head and complete diff. Commit, push and open a PR only with explicit authorization for each action. For an authorized GitHub submission verify `gh auth status` privately and use `gh pr create --draft --base <base> --head <published-branch> --title "<increment and outcome>" --body-file <reviewed-file>`. Leave protected branch merge to the owner.

- **Increment and scope** — Outcome, exclusions, decisions and trade-offs.
- **Acceptance** — Criterion ID → changed path → check → observed result and evidence at revision.
- **Verification** — [Commands](continuous-integration-and-delivery.md), environment, statuses, artifacts and before/after screenshots for UI.
- **Independent review** — Reviewer, finding, severity, disposition and retest at revision.
- **Manual testing** — Setup, synthetic fixture, steps, expected outcome, failure path and reset.
- **Open items** — Unverified checks, reasons, blockers, residual risks and decision owners.
- **Recovery** — How to undo the change safely, preserve unrelated work and verify restoration.
