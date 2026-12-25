# Member B Attack Record

Member B's assigned findings are F2, F3, and F6. The scenarios below compare
the vulnerable baseline with the fixes in `contracts/CertiChain_Securise.sol`.
The automated tests call `AttaqueEmission` against the vulnerable contract
and exercise the secured contract's corresponding behavior.

## F2: Unauthorized certificate issuance

- Goal: Issue a certificate from an account that is not accredited.
- Preconditions: The vulnerable contract is deployed.
- Attack: Call `emettreCertificat` as an unaccredited account.
- Vulnerable result: The call succeeds and verification reports the
  attacker-issued certificate as valid.
- Secured result: The call reverts with `EtablissementNonAccredite`.
- Test: `test_F2_anyoneCanIssue` and
  `test_F2_fakeSchoolCannotIssue` in `test/Issuance.t.sol`.
- Screenshots: `screenshots/F2_attack.png` and
  `screenshots/F2_after.png` / `screenshots/F2_after.jpeg`.

## F3: Certificate modification

- Goal: Change the title of an already-issued certificate.
- Preconditions: A certificate has been issued.
- Attack: Call `modifierCertificat` as an ordinary account.
- Vulnerable result: The title changes and the certificate remains valid.
- Secured result: The call reverts with `ModificationInterdite`; the original
  title remains.
- Test: `test_F3_anyoneCanEditTitle` and
  `test_F3_titleCannotChange` in `test/Issuance.t.sol`.
- Screenshots: `screenshots/F3_before.png`, `screenshots/F3_attack.png`, and
  `screenshots/F3_after.png`.

## F6: Duplicate certificate ID

- Goal: Reuse an existing certificate ID to replace its data.
- Preconditions: A certificate with that ID already exists.
- Attack: Issue another certificate using the same ID.
- Vulnerable result: The existing record is overwritten and the ID is added
  to the list a second time.
- Secured result: The call reverts with `CertificatDejaExistant` before
  changing the record.
- Test: `test_F6_duplicateIdOverwrites` and
  `test_F6_idMustBeUnique` in `test/Issuance.t.sol`.
- Screenshots: `screenshots/F6_before.png`, `screenshots/F6_attack.png`,
  `screenshots/F6_after.png`, and `screenshots/F6_list.png`.

## Evidence and remaining items

The `test/Issuance.t.sol` run is recorded in
`screenshots/MemberB_test_evidence.txt`. There is no explicit
`screenshots/F2_before` image; the vulnerable attack screenshot is present.
Add a before-state screenshot if paired before/after screenshots are required.
Member B's findings are included in `docs/rapport-final.md`; the presentation
deck should include the same findings and evidence.
