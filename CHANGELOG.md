# Changelog

## v0.1.0 — Federated Governance Baseline

### Added
- Federated risk-level approval routing, conditional delegation and accountable decision-owner selection.
- Synthetic configuration, mixed-risk example, and requirement-to-test traceability.
- Path-based governance change screening and pull request reviewer summary.
- Conceptual Enterprise AI Decision Architecture diagram, citation metadata, and contribution guidance.
- Regression scenarios documenting narrow risk-input completeness and conservative routing when business-unit identity is absent.

### Improved
- Pinned CI actions to the full commit SHAs resolved during the verified baseline run.
- Explicitly distinguished policy evaluation, actual authorization and enforcement in the README.

### Verification
- The baseline revision `ebe233155fe49e7fc6c954e7e6a205d1ffd4378e` passed strict compilation and 25 regression tests on 23 December 2026.
- The governance change assessment classified the baseline pull request as material and required independent review. It explicitly did not authorize merge.
- The merged technical baseline `6f027184a382757664d4f0f88e6016291b57616f` passed all 27 regression tests on 29 December 2026 ([post-merge CI](https://github.com/olalajayi/enterprise-ai-governance/actions/runs/52619088517)).
- The initial release is maintainer-led, not independently peer reviewed; public feedback is invited.

### Out of scope
Authenticated approvals, deployment enforcement, production integration, continuous operational assurance, and proof of compliance. The initial release is a synthetic reference implementation.
