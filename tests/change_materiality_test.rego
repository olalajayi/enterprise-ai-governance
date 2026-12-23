package governance_change_test

import rego.v1

import data.governance_change.decision

change(path) := {"path": path, "status": "M", "old_mode": "100644", "new_mode": "100644"}

test_policy_change_material if {
    d := decision with input as {"changes": [change("policies/federated_approval.rego")]}
    d.classification == "material"
    d.independent_review_required
    not d.merge_authorized
}

test_delegation_change_material if {
    d := decision with input as {"changes": [change("configuration/governance.json")]}
    d.classification == "material"
}

test_test_change_material if {
    d := decision with input as {"changes": [change("tests/federated_approval_test.rego")]}
    d.classification == "material"
}

test_workflow_change_material if {
    d := decision with input as {"changes": [change(".github/workflows/policy-validation.yml")]}
    d.classification == "material"
}

test_operating_model_change_material if {
    d := decision with input as {"changes": [change("architecture/federated-decision-rights.md")]}
    d.classification == "material"
}

test_notes_only_candidate if {
    d := decision with input as {"changes": [change("learning-notes/session-1.md")]}
    d.classification == "non_material_candidate"
    not d.independent_review_required
    not d.merge_authorized
}

test_unknown_path_ambiguous if {
    d := decision with input as {"changes": [change("integration/new_system.json")]}
    d.classification == "ambiguous"
    d.independent_review_required
}

test_mixed_change_material if {
    d := decision with input as {"changes": [change("learning-notes/session-1.md"), change("configuration/governance.json"), change("unknown/file.txt")]}
    d.classification == "material"
    d.ambiguous_paths == ["unknown/file.txt"]
    d.independent_review_required
}

test_empty_diff_ambiguous if {
    d := decision with input as {"changes": []}
    d.classification == "ambiguous"
    not d.input_valid
    not d.merge_authorized
}

test_missing_fields_ambiguous if {
    d := decision with input as {"changes": [{"path": "learning-notes/session-1.md"}]}
    d.classification == "ambiguous"
    not d.input_valid
}

test_symlink_note_ambiguous if {
    d := decision with input as {"changes": [{"path": "learning-notes/session-1.md", "status": "A", "old_mode": "000000", "new_mode": "120000"}]}
    d.classification == "ambiguous"
}
