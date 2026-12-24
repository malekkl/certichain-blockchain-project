# Manual Security Audit
F1: Anyone can register an institution
Location: enregistrerEtablissement, lines 36-44
Category: Access control
Severity: Critical, because anyone can create a fake accredited institution
Problem: the function is public and never checks msg.sender
Impact: fake institutions look official, so their certificates seem trustworthy
OWASP reference: SC01 Access Control (confirm the version with the professor)

F7: Anyone can change accreditation
Location: modifierAccreditation, lines 45-47
Category: Access control
Severity: High, because anyone can disable a real institution or restore a      banned one
Problem: the function is public and never checks that the caller is the administrator. It also emits no event
Impact: the accreditation status cannot be trusted, and changes are hard to notice
OWASP reference: SC01 Access Control

F8: Anyone can become administrator
Location: transfererAdministration, lines 124-126
Category: Access control
Severity: Critical, because an attacker can take over the administrator role
Problem: the function never checks that the caller is the current administrator. It also accepts the zero address and emits no event
Impact: the real administrator loses the role. Once admin-only functions exist, the attacker would control them. The role can also be lost forever
OWASP reference: SC01 Access Control

F2: Anyone can issue a certificate
Location: emettreCertificat, lines 51-69
Category: Access control
Severity: Critical, because anyone can create a fake diploma
Problem: The function never checks that msg.sender is an accredited institution.
Impact: An attacker issues a fake diploma, and verification shows it as valid.
OWASP reference: SC01:2026 Access Control

F3: Anyone can change a certificate title
Location: modifierCertificat, lines 70-73
Category: Access control, Data integrity
Severity: Critical, because real diplomas can be falsified
Problem: There is no caller check, and the function should not exist, since certificates must be immutable.
Impact: An attacker changes the title of a real diploma. No event records the change.
OWASP reference: SC01:2026 Access Control

F6: A duplicate ID overwrites a certificate
Location: emettreCertificat, lines 57 and 67
Category: Data integrity
Severity: Critical, because an existing diploma can be replaced
Problem: The function does not check whether the ID is already used.
Impact: The old certificate is overwritten, even a revoked one becomes valid again, and the ID is added to the list twice.
OWASP reference: SC02:2026 Business Logic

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
