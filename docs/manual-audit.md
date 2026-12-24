# Manual Security Audit
### F2: Anyone can issue a certificate
- Location: emettreCertificat, lines 51-69
- Category: Access control
- Severity: Critical, because anyone can create a fake diploma
- Problem: The function never checks that msg.sender is an accredited institution.
- Impact: An attacker issues a fake diploma, and verification shows it as valid.
- OWASP reference: SC01:2026 Access Control

### F3: Anyone can change a certificate title
- Location: modifierCertificat, lines 70-73
- Category: Access control, Data integrity
- Severity: Critical, because real diplomas can be falsified
- Problem: There is no caller check, and the function should not exist, since certificates must be immutable.
- Impact: An attacker changes the title of a real diploma. No event records the change.
- OWASP reference: SC01:2026 Access Control

### F6: A duplicate ID overwrites a certificate
- Location: emettreCertificat, lines 57 and 67
- Category: Data integrity
- Severity: Critical, because an existing diploma can be replaced
- Problem: The function does not check whether the ID is already used.
- Impact: The old certificate is overwritten, even a revoked one becomes valid again, and the ID is added to the list twice.
- OWASP reference: SC02:2026 Business Logic