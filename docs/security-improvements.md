# Security Improvements

## Member C remediation status

Remediation is partial. The fixes below are implemented in `contracts/CertiChain_Securise.sol` and covered by `test/Revocation.t.sol`. Findings F1, F2, F3, F6, F7, and F8 are not fixed or covered by the current test suite.

| ID | Category | Problem | Correction | Why it removes the fault |
|---|---|---|---|---|
| F4 | Broken access control | Anyone can delete a certificate | `supprimerCertificat` always reverts with a dedicated error | Certificate records cannot be deleted through the public API |
| F5 | Broken access control | Anyone can revoke a certificate | Require the certificate to exist and `msg.sender` to equal its issuing institution | Only the recorded issuer can change the revocation state |
| F9 | Improper state validation | Unknown IDs look valid | Track certificate existence separately and include it in the validity result | Unknown and deleted IDs return `estValide == false` |

The current full suite contains 11 tests and covers F4, F5, and F9 only. Run it from the project root with `forge test -vv`; passing these tests is not evidence that the remaining findings are resolved.
