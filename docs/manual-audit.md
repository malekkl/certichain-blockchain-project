# Manual Security Audit

## Scope

This document records findings in `contracts/CertiChain_vulnerable.sol`.
Line references refer to that vulnerable source file.

These findings describe the vulnerable baseline; they do not mean every item has been fixed in `contracts/CertiChain_Securise.sol`. Current remediation and test coverage are tracked in [security-improvements.md](security-improvements.md): F4, F5, and F9 are addressed, while F1, F2, F3, F6, F7, and F8 remain open.

## Finding summary

| ID | Finding | Function | Severity |
|---|---|---|---|
| F1 | Anyone can register an institution | `enregistrerEtablissement` | Critical |
| F2 | Anyone can issue a certificate | `emettreCertificat` | Critical |
| F3 | Anyone can change a certificate title | `modifierCertificat` | Critical |
| F4 | Unauthorized certificate deletion | `supprimerCertificat` | Critical |
| F5 | Unauthorized certificate revocation | `revoquerCertificat` | High |
| F6 | A duplicate ID overwrites a certificate | `emettreCertificat` | Critical |
| F7 | Anyone can change accreditation | `modifierAccreditation` | High |
| F8 | Anyone can become administrator | `transfererAdministration` | Critical |
| F9 | Unknown certificate reported as valid | `verifierCertificat` | High |

## F1: Anyone can register an institution

- **Location:** `enregistrerEtablissement`, lines 36-44
- **Category:** Access control
- **Severity:** Critical — anyone can create a fake accredited institution.
- **Problem:** The function is public and never checks `msg.sender`.
- **Impact:** Fake institutions appear official, making their certificates seem trustworthy.
- **OWASP reference:** SC01 Access Control (confirm the version with the professor).

## F2: Anyone can issue a certificate

- **Location:** `emettreCertificat`, lines 51-69
- **Category:** Access control
- **Severity:** Critical — anyone can create a fake diploma.
- **Problem:** The function never checks whether `msg.sender` is an accredited institution.
- **Impact:** An attacker can issue a fake diploma that verification reports as valid.
- **OWASP reference:** SC01:2026 Access Control.

## F3: Anyone can change a certificate title

- **Location:** `modifierCertificat`, lines 70-73
- **Category:** Access control; data integrity
- **Severity:** Critical — real diplomas can be falsified.
- **Problem:** There is no caller check. The function should not exist because certificates must be immutable.
- **Impact:** An attacker can change a real diploma's title, and no event records the change.
- **OWASP reference:** SC01:2026 Access Control.

## F4: Unauthorized certificate deletion

- **Location:** `supprimerCertificat`, lines 79-81
- **Category:** Access control
- **Severity:** Critical — any account can permanently delete a certificate without authorization, disrupting verification and removing its record from the mapping.
- **Problem:** The function deletes the certificate without checking the caller or whether the certificate exists.
- **Impact:** An attacker can erase another institution's certificate, making it unavailable for verification.
- **OWASP reference:** Access Control. Confirm the applicable OWASP Smart Contract Top 10 version with the professor.

## F5: Unauthorized certificate revocation

- **Location:** `revoquerCertificat`, lines 74-78
- **Category:** Access control
- **Severity:** High — any account can invalidate a credential issued by another institution.
- **Problem:** The function updates the revocation state and reason without checking that `msg.sender` is the issuing institution.
- **Impact:** An attacker can make a legitimate certificate appear revoked and store a false revocation reason.
- **OWASP reference:** Access Control. Confirm the applicable OWASP Smart Contract Top 10 version with the professor.

## F6: A duplicate ID overwrites a certificate

- **Location:** `emettreCertificat`, lines 57 and 67
- **Category:** Data integrity
- **Severity:** Critical — an existing diploma can be replaced.
- **Problem:** The function does not check whether the ID is already in use.
- **Impact:** The old certificate is overwritten, including if it was revoked; the overwritten ID is also added to the list a second time.
- **OWASP reference:** SC02:2026 Business Logic.

## F7: Anyone can change accreditation

- **Location:** `modifierAccreditation`, lines 45-47
- **Category:** Access control
- **Severity:** High — anyone can disable a legitimate institution or restore a banned one.
- **Problem:** The function is public and never checks that the caller is the administrator. It also emits no event.
- **Impact:** Accreditation status cannot be trusted, and changes are difficult to notice.
- **OWASP reference:** SC01 Access Control (confirm the version with the professor).

## F8: Anyone can become administrator

- **Location:** `transfererAdministration`, lines 124-126
- **Category:** Access control
- **Severity:** Critical — an attacker can take over the administrator role.
- **Problem:** The function never checks that the caller is the current administrator. It accepts the zero address and emits no event.
- **Impact:** The real administrator loses the role. If admin-only functions exist, the attacker controls them; assigning the zero address can make the role impossible to use.
- **OWASP reference:** SC01 Access Control (confirm the version with the professor).

## F9: Unknown certificate reported as valid

- **Location:** `verifierCertificat`, lines 85-100
- **Category:** Improper state validation
- **Severity:** High — an ID that has never been issued can pass verification as valid.
- **Problem:** The function sets `estValide` to `!c.estRevoque` without checking whether the certificate exists. For an unknown ID, the mapping returns a default certificate whose `estRevoque` value is `false`.
- **Impact:** A relying party may accept an unknown or mistyped certificate ID as a valid credential.
- **OWASP reference:** Input/state validation. Confirm the applicable OWASP Smart Contract Top 10 version with the professor.
