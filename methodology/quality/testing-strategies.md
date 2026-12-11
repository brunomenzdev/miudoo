# Testing strategies

| Layer | Exercise | Common blind spot |
| --- | --- | --- |
| Unit | Rules, boundaries, clocks, invalid inputs | Real persistence and concurrency |
| Integration | Actual store, queue or platform adapter with isolated fixtures | Consumer expectations |
| Contract | Provider and consumer examples, versions and errors | Operational behavior |
| End to end | Critical journey, failure and recovery in a representative environment | Rare edge cases |
| Visual regression | Controlled captures and [rendered inspection](../design/visual-quality-assurance.md) | Interaction and assistive access |
| Accessibility | Automated checks plus manual keyboard and assistive tasks | Untested devices and contexts |
| Security | Authorized checks of identity, permissions, privacy and dependencies | New exposure outside the reviewed scope |
| Performance | Representative volume, burst, latency distribution, errors and saturation against a budget | Unrepresentative fixtures |
| Data integrity | Duplicate input, concurrent writes, migration, restore and reconciliation | External side effects |

Use deterministic clocks and synthetic data where practical. Isolate shared state and verify cleanup. Record build, seed and conditions. Document what doubles omit. Run fast checks per change and slower checks at the earliest meaningful integration or release point.
