# Deployment and reliability

Map each runtime, persistent store and dependency to its environment, owner and failure domain. Estimate peak concurrency, throughput, data growth and bottlenecks from evidence or labeled assumptions. Define a measurable service objective and recovery targets with the owner.

Budget timeouts across calls. Retry only safe operations within bounded attempts and delay with jitter. Cap concurrency and queues, expose backpressure and define degraded behavior. Verify recovery from saturation and dependency outages.

Track user-visible failures, latency, saturation and backlog age. Connect alerts to a response. Model fixed cost plus usage, retention, egress and support. Measure cost per useful outcome before scaling. Record when capacity, staffing or exposure warrants a new topology.
