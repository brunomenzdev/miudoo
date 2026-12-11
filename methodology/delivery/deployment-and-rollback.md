# Deployment and rollback

Select direct replacement for low disruption and easy reversal, a staged rollout for uncertain impact or parallel environments for fast switching when cost allows. For installed clients account for delayed updates and coexistence of versions.

1. Identify the immutable build, compatible configuration, access, prior known-good state and promotion order. Rehearse with representative non-production data.
2. Verify restore points before state changes. Apply compatible schema changes before dependent code. Promote the tested build and run a safe critical-path check.
3. Compare outcomes to pre-agreed thresholds at each stage. Pause on missing telemetry or breached limits.
4. Stop expansion and use the rehearsed option — disable the feature, restore the prior compatible version or repair forward. Assess writes since deployment before any data restoration. Obtain authority for destructive recovery.
5. Recheck integrity, replay safety and user-visible behavior. Record remaining impact and recovery time.
