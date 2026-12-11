# Security architecture

Draw data flows across trust boundaries. Classify sensitive fields, justify collection, limit retention and identify who may read, change, export or delete each object. Include support access, backups, logs and external processors.

Separate authentication from authorization. Specify identity provider or local identity lifecycle, session expiry, revocation and recovery. Enforce least privilege at the authoritative operation using actor, tenant, resource and action. Deny by default. Review service identities separately.

Map likely harms to controls, verification and residual owner. Cover input validation, transport and storage protection, key rotation, audit integrity, abuse limits and safe failure. For AI features distinguish untrusted content from instructions, constrain tool access, minimize data shared with models and require review of consequential actions. Test denied access and revoked sessions with authorized fixtures.
