# Member A Attack Record

Member A's assigned findings are F1, F7, and F8. The scenarios below compare
the vulnerable baseline with the fixes in `contracts/CertiChain_Securise.sol`.
The automated tests use `vm.prank` to simulate the attacker; the corresponding
attack functions are also in `contracts/CertiChain_Attaquant.sol`.

## F1: Unauthorized institution registration

- Goal: Register an untrusted account as an accredited institution.
- Preconditions: The vulnerable contract is deployed.
- Attack: Call `enregistrerEtablissement` as an ordinary account.
- Vulnerable result: The call succeeds and marks that account accredited.
- Secured result: The call reverts with `NonAdministrateur` unless called by
  the administrator.
- Test: `test_F1_attackWorksBeforeFix` and `test_F1_attackBlockedAfterFix` in
  `test/Admin.t.sol`.
- Screenshots: `screenshots/F1_before.jpeg` and
  `screenshots/F1-after.jpeg`.

## F7: Unauthorized accreditation change

- Goal: Disable an accredited institution without administrator authority.
- Preconditions: The target institution is accredited.
- Attack: Call `modifierAccreditation(target, false)` as an ordinary account.
- Vulnerable result: The call succeeds and changes the target's status without
  an event.
- Secured result: The call reverts with `NonAdministrateur`; an administrator
  can still change the status, and the secured contract emits
  `AccreditationModifiee`.
- Test: `test_F7_attackWorksBeforeFix`,
  `test_F7_attackBlockedAfterFix`, and `test_adminCanStillManage` in
  `test/Admin.t.sol`.
- Screenshots: `screenshots/F7_before.jpeg` and
  `screenshots/F7_after.jpeg`.

## F8: Unauthorized administrator takeover

- Goal: Replace the administrator with an attacker-controlled address.
- Preconditions: The vulnerable contract is deployed.
- Attack: Call `transfererAdministration(attacker)` as an ordinary account.
- Vulnerable result: The call succeeds and changes the administrator.
- Secured result: The call reverts for a non-admin; an administrator cannot
  transfer the role to the zero address, and successful transfers emit
  `AdministrationTransferee`.
- Test: `test_F8_attackWorksBeforeFix`, `test_F8_attackBlockedAfterFix`,
  `test_F8_zeroAddressRejected`, and `test_adminCanStillManage` in
  `test/Admin.t.sol`.
- Screenshots: `screenshots/F8_before.jpeg` and
  `screenshots/F8_after.jpeg`.

## Evidence and remaining items

Automated test output is recorded in `screenshots/MemberA_test_evidence.txt`.
The current screenshots include before/after evidence for F1, F7, and F8.
Member A's findings are included in `docs/rapport-final.md`; the presentation
deck should include the same findings and evidence.
