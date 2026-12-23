# enterprise-ai-governance
Executable enterprise AI governance policies, federated decision rights, lifecycle controls and continuous assurance

## Reference implementation

A governance-as-code learning and portfolio project by Ola Ajayi. The goal is to translate enterprise operating models into explainable, configurable, testable governance controls, with AI assurance as a complementary discipline.

### Baseline: federated approval routing

This implementation classifies an AI system using illustrative organizational criteria, evaluates business-unit eligibility, assigns risk-level reviewing authorities and identifies one accountable final decision owner. It does **not** verify actual approvals or authorize deployment.

| File | Purpose |
|---|---|
| `policies/federated_approval.rego` | Executable decision logic |
| `configuration/governance.json` | Synthetic enterprise decision rights and delegation criteria |
| `examples/mixed-risk.json` | Illustrative manufacturing use case |
| `tests/federated_approval_test.rego` | Eleven Step 17 scenarios plus additional edge-case tests |
| `architecture/federated-decision-rights.md` | Operating model, traceability and limitations |
| `.github/workflows/policy-validation.yml` | Automated checks and tests |

## Run locally

Install Open Policy Agent 1.23.3 to match the workflow.

```sh
opa check --strict policies tests
opa test policies tests configuration --verbose
opa eval --fail --data policies --data configuration --input examples/mixed-risk.json --format pretty 'data.ai_governance.governance_decision'
```

For the mixed-risk example, physical safety routes to Manufacturing Safety Authority; consequential decisions route to Enterprise AI Risk Committee. Both approvals are required and Enterprise AI Risk Committee owns the final decision.

## Roadmap

- [ ] Verify the complete routing regression suite.
- [ ] Model authorization lifecycle and material-change governance.
- [ ] Compose separation-of-duties, reviewer authorization and policy precedence controls.
- [ ] Capture evidence and enforce a deployment authorization gate.
- [ ] Demonstrate event-driven continuous governance and assurance.

The repository is a synthetic, educational reference implementation, not a production governance service, regulatory determination, or proof of compliance. It contains no employer or client data.
