# Data and integrations

For each fact identify source of truth, writer, readers, key, consistency requirement and retention. Define constraints and transaction boundaries before choosing storage. Document backup, deletion propagation, restore validation and reconciliation after partial failure.

Choose synchronous requests for immediate outcomes and asynchronous handoff when delay is acceptable. Specify schema, identity, authorization, validation, status, error semantics, version and compatibility window. For events include producer, consumer, ordering scope, delivery guarantees, deduplication key and replay policy.

Trace a timeout after commit. Store a stable request identity and result alongside the change when duplicates matter. Reject incompatible key reuse. Keep retries bounded and coordinate external effects through a recoverable handoff with downstream deduplication. Distinguish acceptance from completion. Assign responsibility for stuck work and reconciliation.
