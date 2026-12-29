# Security

This is a synthetic educational reference implementation, not a hardened authorization service. Do not connect it to production deployment, operational systems, credentials, confidential data or real approval records without independent engineering and security review.

## Reporting a vulnerability

If GitHub private vulnerability reporting is enabled, use the repository's Security tab to contact the maintainer privately. Otherwise contact Ola L Ajayi through the professional contact information at [olalajayi.com](https://olalajayi.com). Please do not file a public issue containing an exploitable vulnerability, credential or confidential information.

Describe the affected revision, expected behavior, observed behavior, and a minimal synthetic reproduction. Do not test against external systems or provide real personal data.

## Known boundaries

- The policy's declared risk and delegation attributes are not authenticated.
- Approval routing is not approval capture or deployment enforcement.
- The PR classifier and workflow are evaluated from the proposed revision. They are not an independently secured merge gate.
- Tests cover declared synthetic scenarios, not comprehensive security assurance.

This project has no production security support or response-time commitment.
