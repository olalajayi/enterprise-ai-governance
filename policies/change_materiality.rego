package governance_change

import rego.v1

# Prototype criteria: conservative path-based screening, not semantic proof.
protected_prefixes := {"policies/", "configuration/", "tests/", "architecture/", ".github/", "scripts/"}

valid_change(c) if {
    is_object(c)
    is_string(c.path)
    count(c.path) > 0
    is_string(c.status)
    is_string(c.old_mode)
    is_string(c.new_mode)
}

default valid_input := false

valid_input if {
    is_object(input)
    is_array(input.changes)
    count(input.changes) > 0
    every c in input.changes {
        valid_change(c)
    }
}

protected(c) if {
    some prefix in protected_prefixes
    startswith(c.path, prefix)
}

# Only ordinary Markdown learning notes qualify for the low-impact candidate path.
learning_note(c) if {
    regex.match("^learning-notes/[A-Za-z0-9_/-]+[.]md$", c.path)
    c.status in {"A", "M"}
    c.old_mode in {"000000", "100644"}
    c.new_mode == "100644"
}

protected_paths := sort({c.path | some c in input.changes; valid_change(c); protected(c)})

ambiguous_paths := sort({c.path | some c in input.changes; valid_change(c); not protected(c); not learning_note(c)})

default classification := "ambiguous"

classification := "material" if {
    valid_input
    count(protected_paths) > 0
}

classification := "non_material_candidate" if {
    valid_input
    every c in input.changes {
        learning_note(c)
    }
}

default independent_review_required := true

independent_review_required := false if {
    classification == "non_material_candidate"
}

next_action := "Enterprise governance policy owner review; obtain authorization evidence" if {
    classification == "material"
}

next_action := "Independent review; clarify uncertain scope or missing evidence" if {
    classification == "ambiguous"
}

next_action := "Candidate for automated handling; eligibility is not authorization" if {
    classification == "non_material_candidate"
}

decision := {
    "classification": classification,
    "input_valid": valid_input,
    "protected_paths": protected_paths,
    "ambiguous_paths": ambiguous_paths,
    "independent_review_required": independent_review_required,
    "next_action": next_action,
    "merge_authorized": false,
}
