# Architecture principles

Start with the simplest deployable solution that meets the [drivers](architectural-drivers.md). Describe the critical path from input to durable outcome. Identify trust boundaries, data owners, contracts, recovery and operational cost. Compare a smaller alternative before introducing a new failure mode.

| Proposed complexity | Evidence to seek first |
| --- | --- |
| Microservices | Independent scaling, isolation or release ownership worth the network and operations burden |
| Clean Architecture or additional layers | Repeated boundary changes that simpler modules cannot contain |
| CQRS | Measured divergence between read and write needs that indexing or projections cannot satisfy simply |
| Event sourcing | Required history or reconstruction semantics and a credible strategy for replay, corrections and retention |
| Kubernetes or extra infrastructure | Workload and scheduling needs that justify staffing, maintenance and recovery overhead |

Record significant choices and exit triggers in [ADRs](decision-records.md). Review after incidents, bottlenecks or new obligations. Prefer small migrations with a comparison window and removal criteria.
