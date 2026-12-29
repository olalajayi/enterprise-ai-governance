# Governance of governance: change screening

This learning prototype automatically screens the actual pull request diff, not a developer-supplied materiality label. A GitHub Actions job compares the merge base with the proposed head. A Python adapter passes the changed files, statuses and modes to OPA; the Rego policy produces a review recommendation. GitHub Actions publishes a Markdown summary and test status.

| Priority | Predefined criterion | Route |
|---|---|---|
| 1 | A valid diff touches policies, configuration, architecture, tests, workflow or assessment scripts | Material; enterprise governance policy owner review and authorization evidence |
| 2 | Invalid/empty diff or an unknown change outside protected paths and safe notes | Ambiguous; independent reviewer |
| 3 | All changes are added/modified ordinary Markdown files under learning-notes/ | Non-material candidate; no independent review recommended by this screen |

A material change takes precedence over other changes; unclassified paths remain visible. A candidate is **not** automatic merge approval. The narrow allowlist is a synthetic design choice. Changes to criteria, tests, workflow and governance documentation themselves require review.

The first pull request adds the controls themselves, so it should classify as material. The human reviews evidence and authorizes changes, instead of rerunning tests.

## What is not implemented
- Semantic comparison of governance decisions, impact on specific domains, or evidence verification.
- Independently trusted policy evaluation or tamper-resistant enforcement. The pull request can modify the classifier itself; a production design must run an approved version from a separately protected source, require checks and independent reviewers, prevent bypass, and tie evidence to the exact approved revision.
- Role-based authorization, actual approval capture, automatic merge, or connections to external evidence sources.
- A pull request check passing means the assessment executed; it does **not** mean the proposed change is approved.
