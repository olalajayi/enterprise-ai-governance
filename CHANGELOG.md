# Changelog

## Unreleased — planned v0.1.0: Federated Governance Baseline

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
- The release candidate must pass validation at its own exact revision before publication.

### Out of scope
Authenticated approvals, deployment enforcement, production integration, continuous operational assurance, and proof of compliance. The initial release is a synthetic reference implementation.
