"""Build an actual PR diff input and display a decision as a reviewer summary."""
import argparse
import html
import json
import os
import pathlib
import subprocess

def collect(base, head):
    # Use merge-base comparison: the proposed PR changes, not unrelated base commits.
    common = subprocess.check_output(["git", "merge-base", base, head], text=True).strip()
    raw = subprocess.check_output(["git", "diff", "--raw", "-z", "--no-renames", common, head, "--"])
    items = raw.split(b"\x00")
    changes = []
    for index in range(0, len(items) - 1, 2):
        old, new, _, _, status = items[index].decode("ascii").split()
        changes.append({
            "path": items[index+1].decode("utf-8", errors="strict"),
            "status": status, "old_mode": old[1:], "new_mode": new,
        })
    return {"changes": changes, "base": common, "head": head}

def safe(text):
    return html.escape(str(text)).replace("|", "&#124;").replace("\n", " ").replace("\r", " ").replace("`", "&#96;")

def render(source, decision, tests):
    lines = [
        "# Governance change review",
        "",
        f"**Automated materiality:** {safe(decision['classification']).upper().replace('_', ' ')}",
        f"**Independent review required:** {'YES' if decision['independent_review_required'] else 'No (candidate only)'}",
        f"**Technical validation:** {safe(tests)}",
        "**Merge authorized:** NO — assessment is not approval.",
        "",
        "## Evidence: actual proposed file changes",
        f"- Compared merge base: `{safe(source['base'])}`",
        f"- Proposed head: `{safe(source['head'])}`",
        "",
        "| Changed file | Change type | Screening reason |",
        "|---|---|---|",
    ]
    for c in source["changes"]:
        path = c["path"]
        reason = ("Protected governance scope" if path in decision["protected_paths"] else
                  "Unclassified / ambiguous" if path in decision["ambiguous_paths"] else
                  "Allowlisted learning note")
        lines.append(f"| {safe(path)} | {safe(c['status'])} | {reason} |")
    lines += [
        "", "## Reviewer action",
        safe(decision["next_action"]),
        "",
        "- Review the PR description for business justification and the linked change request, if applicable.",
        "- Inspect the policy and configuration diff for affected decision rights and controls.",
        "- Verify authorized decision owner, independent review, and governing requirements.",
        "- Assess test coverage and investigate any ambiguous paths; request missing evidence.",
        "- Record approval or request changes in the PR review. No approval is inferred from a passing check.",
        "",
        "**Limit:** Path-based screening is conservative. The classifier and workflow are proposed changes themselves; this assessment is a learning prototype, not an independently secured merge gate.",
    ]
    return "\n".join(lines) + "\n"

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--base", required=True)
    parser.add_argument("--head", required=True)
    parser.add_argument("--tests", required=True)
    args = parser.parse_args()
    source = collect(args.base, args.head)
    input_path = pathlib.Path(os.environ["RUNNER_TEMP"]) / "governance-change-input.json"
    input_path.write_text(json.dumps(source), encoding="utf-8")
    result = subprocess.check_output([
        "opa", "eval", "--fail", "--format", "raw", "--data", "policies/change_materiality.rego",
        "--input", str(input_path), "data.governance_change.decision",
    ], text=True)
    decision = json.loads(result)
    print(json.dumps(decision, indent=2))
    summary = render(source, decision, args.tests)
    print(summary)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as f:
        f.write(summary)

if __name__ == "__main__":
    main()
