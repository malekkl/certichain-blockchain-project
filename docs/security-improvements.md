# Security Improvements

## Member C fixes

| ID | Category | Problem | Correction | Why it removes the fault |
|---|---|---|---|---|
| F4 | Broken access control | Anyone can delete a certificate | `supprimerCertificat` always reverts with a dedicated error | Certificate records cannot be deleted through the public API |
| F5 | Broken access control | Anyone can revoke a certificate | Require the certificate to exist and `msg.sender` to equal its issuing institution | Only the recorded issuer can change the revocation state |
| F9 | Improper state validation | Unknown IDs look valid | Track certificate existence separately and include it in the validity result | Unknown and deleted IDs return `estValide == false` |
