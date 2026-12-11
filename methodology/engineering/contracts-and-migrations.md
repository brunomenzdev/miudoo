# Contracts and migrations

Document inputs, outputs, errors, authorization and side effects before changing an interface. Test consumers against the proposed contract. Treat new required fields, changed defaults and narrower accepted values as potentially breaking. Prefer additive changes with tolerant readers. For incompatible changes define version, migration window, usage evidence, owner and retirement notice.

For persistent changes expand schema first, deploy compatible readers and writers, backfill in resumable batches and compare counts and invariants. Switch reads after reconciliation. Remove old fields only after old consumers and rollback windows expire. Rehearse recovery on safe representative data. A binary rollback may leave changed data behind.
