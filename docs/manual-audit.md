# Manual Security Audit

## F4: Unauthorized certificate deletion

- Location: `supprimerCertificat`, lines 79-81
- Category: Broken access control
- Severity: Critical. An arbitrary account can permanently erase a certificate without proving ownership or issuing authority.
- Problem: The deletion function performs no caller check and has no certificate existence check.
- Impact: Certificate records can be destroyed, making valid credentials unavailable and disrupting verification and audit history.
- OWASP reference: Access Control (Smart Contract category to be confirmed against the OWASP SC01-SC10 version specified by the professor).

## F5: Unauthorized certificate revocation

- Location: `revoquerCertificat`, lines 74-78
- Category: Broken access control
- Severity: High. Any account can mark any certificate as revoked.
- Problem: The function changes revocation state and the revocation reason without checking that `msg.sender` is the issuing institution.
- Impact: Attackers can invalidate legitimate academic credentials and add false revocation reasons.
- OWASP reference: Access Control (Smart Contract category to be confirmed against the OWASP SC01-SC10 version specified by the professor).

## F9: Nonexistent certificate is reported as valid

- Location: `verifierCertificat`, lines 85-100
- Category: Improper state validation
- Severity: High. An unissued or deleted ID can return `estValide == true` because missing mappings contain only default values.
- Problem: The function computes validity as `!c.estRevoque` but never checks whether the certificate exists.
- Impact: Unknown IDs may appear valid, enabling forged or mistyped credential references.
- OWASP reference: Improper Input/State Validation (Smart Contract category to be confirmed against the OWASP SC01-SC10 version specified by the professor).
