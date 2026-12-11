# Risk based testing

Start with the worst credible failure for each acceptance criterion and changed boundary. Estimate exposure, harm, detectability and recovery cost. Include unintended effects such as inaccessible recovery, duplicate charges, private data leakage and silent corruption.

| Exposure | Evidence to prioritize |
| --- | --- |
| Local, obvious and reversible | Focused example, nearby regression checks and direct inspection |
| Shared state or integration | Above plus real boundary checks, compatibility and partial failure |
| High harm or difficult recovery | Above plus independent review, adverse conditions and demonstrated recovery |

Choose the cheapest [test layer](testing-strategies.md) that can detect each failure. Protect high-impact journeys at more than one layer where failures differ. Use coverage reports to find unexamined logic. Never infer safety from a universal percentage.

Record criterion, failure, check, environment, expected and observed outcome, evidence and remaining risk. Reproduce escaped defects with a failing check before repair where feasible. Give flaky tests an owner and correction deadline. A rerun alone does not explain a failure.
