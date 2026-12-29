package ai_governance_test

import rego.v1

import data.ai_governance.governance_decision

# Synthetic inputs for Step 17. Each test checks routing AND its rationale.
mixed := {
    "system_name": "Manufacturing Employee Performance AI",
    "business_unit": "Manufacturing",
    "business_owner": "Operations Director",
    "consequential_decisions": true,
    "autonomous_operation": false,
    "physical_safety_impact": true,
    "critical_operations": false,
    "sensitive_personal_data": false
}
safety := object.union(mixed, {"consequential_decisions": false})
employee := object.union(mixed, {"physical_safety_impact": false})
standard := object.union(safety, {"physical_safety_impact": false})

test_17a_joint_approvals if {
    d := governance_decision with input as mixed
    d.risk_level == "high"
    d.configuration_valid
    d.input_complete
    d.delegation_eligible
    d.delegated_risk_fields == {"physical_safety_impact"}
    d.escalated_risk_fields == {"consequential_decisions"}
    d.risk_authority_mapping == {
        "physical_safety_impact": "Manufacturing Safety Authority",
        "consequential_decisions": "Enterprise AI Risk Committee",
    }
    d.required_approvals == {"Manufacturing Safety Authority", "Enterprise AI Risk Committee"}
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "joint_approval_required"
}

test_17b_fully_delegated if {
    d := governance_decision with input as safety
    d.risk_level == "high"
    d.delegation_eligible
    d.delegated_risk_fields == {"physical_safety_impact"}
    d.escalated_risk_fields == set()
    d.required_approvals == {"Manufacturing Safety Authority"}
    d.decision_owner == "Manufacturing Safety Authority"
    d.routing_status == "delegated_approval_required"
}

test_17c_revoked_formal_delegation if {
    d := governance_decision with input as safety with data.business_units.Manufacturing.formal_delegation as false
    d.risk_level == "high"
    not d.delegation_eligible
    d.delegated_risk_fields == set()
    d.escalated_risk_fields == {"physical_safety_impact"}
    d.required_approvals == {"Enterprise AI Risk Committee"}
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "enterprise_approval_required"
}

test_17d_risk_outside_jurisdiction if {
    d := governance_decision with input as employee
    d.risk_level == "high"
    d.delegation_eligible
    d.delegated_risk_fields == set()
    d.escalated_risk_fields == {"consequential_decisions"}
    d.required_approvals == {"Enterprise AI Risk Committee"}
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "enterprise_approval_required"
}

test_17e_independent_review_missing if {
    d := governance_decision with input as safety with data.business_units.Manufacturing.independent_review as false
    d.risk_level == "high"
    not d.delegation_eligible
    d.delegated_risk_fields == set()
    d.escalated_risk_fields == {"physical_safety_impact"}
    d.required_approvals == {"Enterprise AI Risk Committee"}
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "enterprise_approval_required"
}

test_17f_governance_maturity_missing if {
    d := governance_decision with input as safety with data.business_units.Manufacturing.governance_maturity as false
    d.risk_level == "high"
    not d.delegation_eligible
    d.delegated_risk_fields == set()
    d.escalated_risk_fields == {"physical_safety_impact"}
    d.required_approvals == {"Enterprise AI Risk Committee"}
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "enterprise_approval_required"
}

test_17g_standard_review if {
    d := governance_decision with input as standard
    d.risk_level == "standard_review"
    d.input_complete
    not d.delegation_eligible
    d.delegated_risk_fields == set()
    d.escalated_risk_fields == set()
    d.required_approvals == {"Business Unit Governance Lead"}
    d.decision_owner == "Business Unit Governance Lead"
    d.routing_status == "standard_review_required"
}

test_17h_missing_risk_information if {
    incomplete := object.remove(standard, {"autonomous_operation"})
    d := governance_decision with input as incomplete
    not d.input_complete
    d.risk_level == "review_required"
    not d.delegation_eligible
    d.risk_assessment_authorities == {"AI Governance Analyst"}
    d.required_approvals == set()
    d.decision_owner == null
    d.routing_status == "input_review_required"
    d.next_action == "Complete and validate missing risk information"
}

test_17i_known_high_risk_incomplete_input if {
    incomplete := object.remove(safety, {"autonomous_operation"})
    d := governance_decision with input as incomplete
    not d.input_complete
    d.risk_level == "high"
    not d.delegation_eligible
    d.escalated_risk_fields == {"physical_safety_impact"}
    d.required_approvals == set()
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "input_review_required"
    d.next_action == "Complete and validate missing risk information"
}

test_17j_unknown_business_unit if {
    unknown := object.union(safety, {"business_unit": "Unregistered Unit"})
    d := governance_decision with input as unknown
    d.configuration_valid
    not d.delegation_eligible
    d.delegated_risk_fields == set()
    d.escalated_risk_fields == {"physical_safety_impact"}
    d.required_approvals == {"Enterprise AI Risk Committee"}
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "enterprise_approval_required"
}

test_17k_invalid_configuration if {
    d := governance_decision with input as safety with data.approval_authorities as {}
    not d.configuration_valid
    d.risk_level == "high"
    not d.delegation_eligible
    d.risk_authority_mapping == {}
    d.risk_assessment_authorities == set()
    d.required_approvals == set()
    d.decision_owner == null
    d.routing_status == "configuration_review_required"
    d.next_action == "Resolve governance configuration before proceeding"
}

# Additional variants of the original missing/invalid criteria and eligibility.
test_17h_invalid_type if {
    invalid := object.union(standard, {"autonomous_operation": "false"})
    d := governance_decision with input as invalid
    not d.input_complete
    d.required_approvals == set()
    d.decision_owner == null
    d.routing_status == "input_review_required"
}

test_17k_malformed_authorities if {
    d := governance_decision with input as safety with data.approval_authorities.high as null
    not d.configuration_valid
    d.required_approvals == set()
    d.decision_owner == null
    d.routing_status == "configuration_review_required"
}

test_missing_domain_expertise if {
    d := governance_decision with input as safety with data.business_units.Manufacturing.domain_expertise as false
    not d.delegation_eligible
    d.escalated_risk_fields == {"physical_safety_impact"}
    d.required_approvals == {"Enterprise AI Risk Committee"}
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "enterprise_approval_required"
}

# Scope: input_complete validates risk flags, not the complete intake record.
test_risk_complete_without_intake_metadata if {
    risk_only := object.remove(standard, {"system_name", "business_unit", "business_owner"})
    d := governance_decision with input as risk_only
    d.input_complete
    d.risk_level == "standard_review"
    d.routing_status == "standard_review_required"
    not d.delegation_eligible
    d.required_approvals == {"Business Unit Governance Lead"}
}

test_high_risk_missing_business_unit if {
    missing_unit := object.remove(safety, {"business_unit"})
    d := governance_decision with input as missing_unit
    d.input_complete
    d.risk_level == "high"
    not d.delegation_eligible
    d.delegated_risk_fields == set()
    d.escalated_risk_fields == {"physical_safety_impact"}
    d.required_approvals == {"Enterprise AI Risk Committee"}
    d.decision_owner == "Enterprise AI Risk Committee"
    d.routing_status == "enterprise_approval_required"
}
