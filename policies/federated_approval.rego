package ai_governance

import rego.v1

# Enterprise risk classification criteria (illustrative, not regulatory thresholds).
criteria := {
    "consequential_decisions": "Consequential decisions about individuals",
    "autonomous_operation": "Autonomous operation without meaningful human oversight",
    "physical_safety_impact": "Material impact on physical safety",
    "critical_operations": "Control of critical business operations",
    "sensitive_personal_data": "Processing sensitive personal information",
}

triggered_risk_fields contains field if {
    some field in object.keys(criteria)
    input[field] == true
}

high_risk_reasons contains reason if {
    some field in triggered_risk_fields
    reason := criteria[field]
}

default input_complete := false

input_complete if {
    every field in object.keys(criteria) {
        is_boolean(object.get(input, field, null))
    }
}

default risk_level := "review_required"

risk_level := "high" if {
    count(triggered_risk_fields) > 0
}

risk_level := "standard_review" if {
    input_complete
    count(triggered_risk_fields) == 0
}

valid_authority(authority) if {
    is_string(authority)
    trim_space(authority) != ""
}

default configuration_valid := false

configuration_valid if {
    is_object(data.approval_authorities)
    is_object(data.business_units)

    every level in {"high", "standard_review", "review_required"} {
        valid_authority(data.approval_authorities[level])
    }
}

# Eligibility is distinct from jurisdiction: an eligible unit may have no
# authority over the particular risks triggered by this system.
default delegation_eligible := false

delegation_eligible if {
    configuration_valid
    input_complete
    risk_level == "high"

    unit := data.business_units[input.business_unit]

    unit.domain_expertise == true
    unit.governance_maturity == true
    unit.independent_review == true
    unit.formal_delegation == true

    valid_authority(unit.approval_authority)
    is_array(unit.authorized_risk_triggers)

    every field in unit.authorized_risk_triggers {
        field in object.keys(criteria)
    }
}

delegated_risk_fields contains field if {
    delegation_eligible

    unit := data.business_units[input.business_unit]

    some field in triggered_risk_fields
    field in unit.authorized_risk_triggers
}

escalated_risk_fields := triggered_risk_fields - delegated_risk_fields

# Assign risk-level decision rights, preserving local specialist authority.
risk_authority_mapping[field] := authority if {
    configuration_valid

    authority := data.business_units[input.business_unit].approval_authority

    some field in delegated_risk_fields
}

risk_authority_mapping[field] := authority if {
    configuration_valid

    authority := data.approval_authorities.high

    some field in escalated_risk_fields
}

risk_assessment_authorities contains authority if {
    configuration_valid
    risk_level == "high"

    some authority in risk_authority_mapping
}

risk_assessment_authorities contains authority if {
    configuration_valid
    risk_level != "high"

    authority := data.approval_authorities[risk_level]
}

required_approvals contains authority if {
    configuration_valid
    input_complete
    risk_level != "review_required"

    some authority in risk_assessment_authorities
}

# One final decision owner. This is a routing decision, not evidence of approval.
default decision_owner := null

decision_owner := data.business_units[input.business_unit].approval_authority if {
    configuration_valid
    input_complete
    risk_level == "high"
    count(delegated_risk_fields) > 0
    count(escalated_risk_fields) == 0
}

decision_owner := data.approval_authorities.high if {
    configuration_valid
    risk_level == "high"
    count(escalated_risk_fields) > 0
}

decision_owner := data.approval_authorities.standard_review if {
    configuration_valid
    risk_level == "standard_review"
}

default routing_status := "standard_review_required"

routing_status := "configuration_review_required" if {
    not configuration_valid
}

routing_status := "input_review_required" if {
    configuration_valid
    not input_complete
}

routing_status := "joint_approval_required" if {
    configuration_valid
    input_complete
    count(delegated_risk_fields) > 0
    count(escalated_risk_fields) > 0
}

routing_status := "delegated_approval_required" if {
    configuration_valid
    input_complete
    count(delegated_risk_fields) > 0
    count(escalated_risk_fields) == 0
}

routing_status := "enterprise_approval_required" if {
    configuration_valid
    input_complete
    risk_level == "high"
    count(delegated_risk_fields) == 0
}

default next_action := "Obtain all required approvals"

next_action := "Resolve governance configuration before proceeding" if {
    not configuration_valid
}

next_action := "Complete and validate missing risk information" if {
    configuration_valid
    not input_complete
}

governance_decision := {
    "risk_level": risk_level,
    "input_complete": input_complete,
    "configuration_valid": configuration_valid,
    "high_risk_reasons": high_risk_reasons,
    "delegation_eligible": delegation_eligible,
    "delegated_risk_fields": delegated_risk_fields,
    "escalated_risk_fields": escalated_risk_fields,
    "risk_authority_mapping": risk_authority_mapping,
    "risk_assessment_authorities": risk_assessment_authorities,
    "required_approvals": required_approvals,
    "decision_owner": decision_owner,
    "routing_status": routing_status,
    "next_action": next_action,
}
