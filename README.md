# Enterprise AI Governance

A governance-as-code reference implementation for federated AI decision rights, conditional delegation, executable approval routing, and automated governance change screening.

**Author:** [Ola L Ajayi](https://olalajayi.com) · **Version:** v0.1.0 · **License:** [Apache 2.0](LICENSE)

## Why this project exists

Enterprises need more than policies to govern AI. They need to determine who may make decisions, what evidence is required, which approvals apply, and when a change warrants further review. This project translates selected organizational governance decisions into deterministic, configurable and testable policy logic.

The companion practitioner working paper, [*Beyond Policy: Designing AI Governance as an Enterprise Decision Architecture*](https://doi.org/10.5281/zenodo.25771238), describes the broader operating model. Published December 29, 2026, through Zenodo under CC BY 4.0.

![Enterprise AI Decision Architecture by Ola L Ajayi](architecture/enterprise-ai-decision-architecture.svg)

*The six-capability architecture is the proposed organizing model. This repository explores selected mechanisms within it; it is not an end-to-end implementation.*

## Implemented capabilities

| Capability | What the prototype does |
|---|---|
| Illustrative risk classification | Evaluates five explicitly declared risk flags. |
| Federated decision rights | Routes risks to local or enterprise authorities according to configured jurisdiction. |
| Conditional delegation | Checks declared domain expertise, governance maturity, independent review and formal delegation. |
| Joint approval routing | Identifies the distinct required approvers and a single accountable decision owner. |
| Incomplete risk input | Preserves known high risk and withholds approval requirements pending risk-input review. |
| Governance change screening | Classifies an actual pull request diff using protected paths, change status and file modes; publishes a review recommendation. |
| Repeatable technical validation | Compiles policies, runs regression scenarios and evaluates the mixed-risk example in GitHub Actions. |

Version 0.1.0 includes 27 regression scenarios (16 federated routing and 11 change-screening cases). The merged technical baseline passed all 27 tests on [29 December 2026](https://github.com/olalajayi/enterprise-ai-governance/actions/runs/52619088517). Consult the Actions results for the exact revision being evaluated.

## Quick start

Install [Open Policy Agent](https://www.openpolicyagent.org/docs) 1.23.3 to match the CI workflow. From the repository root:

```sh
opa check --strict policies tests
opa test policies tests configuration --verbose
opa eval --fail --data policies --data configuration --input examples/mixed-risk.json --format pretty 'data.ai_governance.governance_decision'
```

### Example: mixed-risk manufacturing use case

The synthetic case triggers physical-safety and consequential-decision risk flags.

| Output | Expected result |
|---|---|
| Risk level | High |
| Physical safety | Manufacturing Safety Authority |
| Consequential decisions | Enterprise AI Risk Committee |
| Required approvals | Both authorities |
| Accountable decision owner | Enterprise AI Risk Committee |
| Routing status | `joint_approval_required` |

The result identifies a **required approval pathway**, not an actual approval or permission to deploy. All fixture attributes are synthetic assumptions, not legal or regulatory determinations about real employee data.

## Repository guide

| Path | Purpose |
|---|---|
| [architecture/federated-decision-rights.md](architecture/federated-decision-rights.md) | Decision-rights model and requirements-to-tests traceability |
| [architecture/governance-change-control.md](architecture/governance-change-control.md) | Change screening and reviewer evidence |
| [configuration/governance.json](configuration/governance.json) | Synthetic authority and delegation configuration |
| [examples/mixed-risk.json](examples/mixed-risk.json) | Sample system risk input |
| [policies/](policies/) | Rego policies |
| [tests/](tests/) | Regression tests |
| [scripts/review_change.py](scripts/review_change.py) | Git diff adapter and reviewer summary |
| [.github/workflows/policy-validation.yml](.github/workflows/policy-validation.yml) | Automated validation and change review |

## Governance boundaries

- `input_complete` means the five declared risk flags are Boolean values. It is **not** full intake completeness, identity verification or evidence validation.
- Delegation conditions and authority names come from synthetic configuration; they are not authenticated claims.
- The policies route reviews and recommend actions. They do not capture approvals, enforce deployment or automatically authorize merges.
- Change screening is path-based, not semantic impact assessment. The proposed revision can modify its own classifier and workflow; an independently protected decision source is required in production.
- A passing CI check establishes behavior in the tested scenarios, not compliance, control effectiveness or authorization.
- Full authorization lifecycle, authenticated identity and delegation, operational enforcement, continuous telemetry and independent assurance remain future work.

## Contributing and citing

The initial release is maintainer-led; independent peer review has not yet been completed. Feedback on the policy logic, operating model and boundary cases is welcome. See [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md) and [CITATION.cff](CITATION.cff).

This work is an educational reference implementation using synthetic examples. It uses no intended employer or client data and is not a production governance service, regulatory determination or proof of compliance.

The repository is licensed under [Apache License 2.0](LICENSE). The separately published white paper is licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).
