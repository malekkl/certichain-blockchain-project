# Member C Attack Record

## F4: Unauthorized deletion

- Goal: Delete `CERT-C4` from another account.
- Precondition: A certificate exists and has been issued by `issuer`.
- Steps:
  1. Deploy `AttaqueRevocation` with the vulnerable contract address.
  2. Call `supprimer("CERT-C4")` while impersonating `attacker`.
- Vulnerable result: Success.
- State before: `CERT-C4` verifies with title `Blockchain Basics` and is valid.
- State after: The mapping entry is deleted; verification returns an empty title and invalid default data.
- Event: No deletion event is emitted.
- Secured result: `SuppressionInterdite` reverts and the certificate remains unchanged.

## F5: Unauthorized revocation

- Goal: Revoke `CERT-C4` from another account.
- Precondition: A certificate exists and was issued by `issuer`.
- Steps:
  1. Deploy `AttaqueRevocation` with the vulnerable contract address.
  2. Call `revoquer("CERT-C4", "Fictional attack")` while impersonating `attacker`.
- Vulnerable result: Success.
- State before: `CERT-C4` is valid and has no revocation reason.
- State after: `estRevoque` is `true` and the false reason is stored.
- Event: `CertificatRevoque("CERT-C4", "Fictional attack")`.
- Secured result: `NonEmetteur(attacker, issuer)` reverts. The issuing institution can revoke normally.

## F9: Unknown-certificate verification

- Goal: Determine whether an unknown ID appears valid.
- Precondition: `UNKNOWN-CERT` has never been issued.
- Steps:
  1. Call `verifierCertificat("UNKNOWN-CERT")`.
- Vulnerable result: The function returns default fields and `estValide == true`, because the missing `estRevoque` value defaults to `false`.
- Secured result: `certificatExiste["UNKNOWN-CERT"]` is `false`, so `estValide == false`.
- Event: No event.

## Evidence

Automated evidence: `test/Revocation.t.sol` contains nine tests: eight Member C behavior tests plus the `AttaqueRevocation` demonstration. These tests cover F4, F5, and F9 only; they do not verify fixes for F1, F2, F3, F6, F7, or F8. Run:

```bash
forge test --match-path test/Revocation.t.sol -vv
```
