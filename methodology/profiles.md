# Choosing depth

Start Lean. Consider consequences of failure, data exposure, operational commitments, distribution and regulatory obligations. Apply stronger controls locally even before changing the overall profile. Required information can share a file. A project uses only relevant templates.

| Profile and trigger | Required | Recommended | Optional | Authority and quality |
| --- | --- | --- | --- | --- |
| Lean — reversible experiment, solo prototype or early MVP | Context, vision, scope, success criteria, architecture outline, checks and next slice | Discovery notes and roadmap | Separate metrics, drivers and persona records | Owner confirms scope and consequential decisions. Exercise critical paths, failure recovery and basic privacy and security. |
| Standard — production service, SaaS or shared ongoing delivery | Lean plus discovery, detailed requirements, drivers, test strategy, security assessment, operational readiness, release and recovery plan | Metrics document, component inventory for UI and debt register | Separate persona records and diagrams | Named product, technical and release owners approve respective commitments. Check integration, regression, accessibility and rollback. |
| Advanced — significant harm, regulated data, complex distribution or enterprise obligations | Standard plus metrics, requirement-to-evidence links, risk owners, detailed architecture scenarios, security analysis and recovery evidence | Independent review and resilience drills | Extra views for specific audiences | Record decision authorities and any required separation of duties. Demonstrate controls, failure behavior and recovery under representative conditions. |

## Conditional requirements for every profile

- Human journeys need a flow. Major visual work needs references and direction. Every changed UI needs rendered review. Repeated UI patterns need shared conventions, with a documented system for Standard and Advanced.
- Record significant architecture choices as ADRs. Assess actual security and privacy exposure. Map applicable obligations to evidence and qualified reviewers whenever obligations exist.
- Before any release establish deployment, observation, recovery and authority. Scale the record to the exposure.

## Changing depth

Reassess at scope, data, deployment and ownership changes. Compare existing evidence against the target row, list missing checks and assign owners before affected work proceeds. Confirm material scope or risk changes with the owner. Record the rationale and effective date. Preserve historical evidence and continuing obligations when reducing depth.
