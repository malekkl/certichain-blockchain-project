# Security Improvements

All nine findings from the vulnerable baseline have corresponding fixes in
`contracts/CertiChain_Securise.sol`.

| ID | Member | Category | Problem | Correction | Why it removes the fault |
|---|---|---|---|---|---|
| F1 | A | Access control | Anyone can register an institution | Restrict `enregistrerEtablissement` to the administrator | Untrusted callers cannot register themselves as accredited |
| F2 | B | Access control | Anyone can issue a certificate | Require an accredited institution in `emettreCertificat` | Only an account accredited by the administrator can issue |
| F3 | B | Data integrity | Anyone can modify a certificate title | Make `modifierCertificat` always revert | Issued certificate details cannot be changed through this API |
| F4 | C | Access control | Anyone can delete a certificate | Make `supprimerCertificat` always revert | Certificate records cannot be deleted through this API |
| F5 | C | Access control | Anyone can revoke a certificate | Require an existing certificate and its recorded issuer | Only the issuer can revoke that certificate |
| F6 | B | Data integrity | A duplicate ID overwrites a certificate | Track existence and revert on a reused ID | Existing certificate data and ID uniqueness are preserved |
| F7 | A | Access control | Anyone can change accreditation | Restrict `modifierAccreditation` to the administrator and emit an event | Only the administrator can change status, and changes are observable |
| F8 | A | Access control | Anyone can become administrator | Restrict transfer to the administrator, reject the zero address, and emit an event | Unauthorized callers cannot take over; the role cannot be set to zero |
| F9 | C | State validation | Unknown IDs appear valid | Include tracked existence in the validity result | Unknown IDs return `estValide == false` |

## Verification

The full Foundry suite contains 25 tests:

- `test/Admin.t.sol`: 8 tests for F1, F7, and F8
- `test/Issuance.t.sol`: 6 tests for vulnerable and secured F2, F3, and F6 behavior
- `test/Revocation.t.sol`: 11 tests for F4, F5, and F9

Run `forge test -vv` from the repository root. The latest run passed all 25
tests. This verifies the documented findings; it does not replace review of
other design risks or preparation of the presentation. See the
[final report](rapport-final.md) for scope, results, and remaining limitations.
