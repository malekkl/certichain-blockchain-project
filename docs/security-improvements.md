# Security Improvements

## Remediation status

Findings F1 to F9 are fixed in `contracts/CertiChain_Securise.sol` and covered by the tests in `test/`.

## Member B: issuance and integrity

| ID | Category | Problem | Correction | Why it removes the fault |
|---|---|---|---|---|
| F2 | Broken access control | Anyone can issue a certificate | Add the `onlyAccredite` modifier to `emettreCertificat` | Calls from accounts that are not accredited are reverted |
| F3 | Data integrity | Anyone can change a certificate title | `modifierCertificat` always reverts with `ModificationInterdite` | No function can change a title after issuance |
| F6 | Data integrity | A duplicate ID overwrites a certificate | Reject an ID that already exists with `CertificatDejaExistant` | An existing certificate can no longer be overwritten |

Tests: `test/Issuance.t.sol`.

## Member C: revocation and verification

| ID | Category | Problem | Correction | Why it removes the fault |
|---|---|---|---|---|
| F4 | Broken access control | Anyone can delete a certificate | `supprimerCertificat` always reverts with a dedicated error | Certificate records cannot be deleted through the public API |
| F5 | Broken access control | Anyone can revoke a certificate | Require the certificate to exist and `msg.sender` to equal its issuing institution | Only the recorded issuer can change the revocation state |
| F9 | Improper state validation | Unknown IDs look valid | Track certificate existence separately and include it in the validity result | Unknown IDs return `estValide == false` |

Tests: `test/Revocation.t.sol`.

The full suite contains 25 tests. Run it from the project root with `forge test -vv`.