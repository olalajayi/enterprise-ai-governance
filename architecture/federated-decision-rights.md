# Federated decision rights

## Scope and operating model

This illustrative reference implementation routes AI system governance reviews.
The risk fields and authority names are synthetic enterprise policy choices, not legal classifications or externally validated thresholds.

1. Identify known risk triggers. Retain known high-risk exposure when other input fields are missing.
2. Check basic governance configuration.
3. Determine business-unit eligibility using domain expertise, governance maturity, independent review and formal delegation.
4. Map each triggered risk to the local authority only if the unit is eligible and the risk is within its authorized scope. Otherwise map it to the enterprise authority.
5. Require the distinct relevant approvers when inputs and configuration are complete.
6. Assign one final accountable decision owner: enterprise for cases involving escalated risk, local for fully delegated high-risk cases, and the standard authority for standard review.

This is approval *routing*, not an approval or permission to deploy. If one or more of the five required risk flags is missing or malformed, approval requirements are withheld pending review; a known high-risk case can still have a designated enterprise decision owner. The `input_complete` output is deliberately limited to those risk flags. It does not establish completeness of business-unit identity, system identity, ownership, evidence or the full intake record. A high-risk case with no recognized unit is not eligible for local delegation. A standard-risk case with complete risk flags may receive the standard routing recommendation despite missing intake metadata; no operation is authorized by this result.

## Traceability

| ID | Governance requirement | Regression test |
|---|---|---|
| 17A | Preserve local authority for in-scope risks and require joint approvals for mixed jurisdiction. | test_17a_joint_approvals |
| 17B | Route fully delegated high-risk cases locally. | test_17b_fully_delegated |
| 17C | Revocation eliminates eligibility. | test_17c_revoked_formal_delegation |
| 17D | Eligibility is not unlimited jurisdiction. | test_17d_risk_outside_jurisdiction |
| 17E | Independent review is required for eligibility in the current baseline. | test_17e_independent_review_missing |
| 17F | Governance maturity is required. | test_17f_governance_maturity_missing |
| 17G | Complete inputs with no triggers receive standard review. | test_17g_standard_review |
| 17H | Missing or malformed risk input requires input review. | test_17h_missing_risk_information; test_17h_invalid_type |
| 17I | Known high risk remains high even with incomplete input. | test_17i_known_high_risk_incomplete_input |
| 17J | Unknown units cannot exercise delegated authority. | test_17j_unknown_business_unit |
| 17K | Invalid governance configuration blocks approval routing. | test_17k_invalid_configuration; test_17k_malformed_authorities |
| Additional | Domain expertise is required for eligibility. | test_missing_domain_expertise |
| Additional | Complete risk flags do not imply complete intake metadata. | test_risk_complete_without_intake_metadata |
| Additional | A missing business-unit identity cannot receive delegated high-risk routing. | test_high_risk_missing_business_unit |

## Boundaries and backlog

The four criteria are declared booleans, not authenticated evidence. Configuration validation is basic; no identity or source verification, actual approval record, conflict resolution, deployment gate, or monitoring integration has been implemented.

Future iterations will distinguish local capability loss from formal authority withdrawal, allow authorized substitute reviewers, extend path-based change screening to semantic materiality and model authorization envelopes, resolve disputed risk ratings through Centralized Risk, and encode evidence-backed lifecycle checks. These design ideas are not implemented or asserted as requirements of this baseline.

Changes to these policies should be reviewed in pull requests and tested before merging. A workflow run establishes evidence of the tests it actually executes, not proof of real-world enterprise control effectiveness.
