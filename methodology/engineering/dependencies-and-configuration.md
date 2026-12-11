# Dependencies and configuration

Before adding a dependency compare the platform, existing packages and a small local solution. Record the gap, maintainer status, transitive footprint, license obligations, provenance, update path and removal cost. Review install hooks. Use reproducible resolution and integrity checks where available. Scan applicable dependencies and assign remediation owners.

Keep environment differences in validated configuration. Document names, types, safe defaults and required settings using inert examples. Fail clearly on missing required configuration without printing values. Isolate development, testing and production identities and data. Use a controlled secret store or protected runtime injection, least privilege, rotation and revocation. Never copy production secrets into fixtures or logs.
