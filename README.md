# CertiChain - Blockchain Security Project

## Project Overview

A blockchain project focused on the security of academic certificate management.

## Project Objectives

- Manual smart contract audit
- Vulnerability identification
- Vulnerability demonstrations
- Secure smart contract implementation
- Security testing

## Project Structure

- contracts/: Solidity smart contracts
- test/: Automated tests
- docs/: Project documentation
- screenshots/: Test evidence

## Technologies

- Solidity
- Remix IDE
- Foundry
- Git and GitHub

## Team

Three students working together on the project.

## Status

All nine documented findings (F1-F9) have corresponding remediations in
`contracts/CertiChain_Securise.sol`. The Foundry tests cover the vulnerable
behavior and the secured behavior across all three member workstreams:

- Member A: F1, F7, and F8 (`test/Admin.t.sol`)
- Member B: F2, F3, and F6 (`test/Issuance.t.sol`)
- Member C: F4, F5, and F9 (`test/Revocation.t.sol`)

The full suite contains 25 tests. The latest local run passed all 25 tests.
The [final report](docs/rapport-final.md) is available. Remaining evidence
gaps: there is no explicit `F2_before` screenshot or `F9_after` screenshot,
and the presentation deck is not currently in this repository.

See [the manual audit](docs/manual-audit.md) for all findings and [security improvements](docs/security-improvements.md) for remediation status.
See the [Member A attack record](docs/member-a-attacks.md), [Member B attack record](docs/member-b-attacks.md), and [Member C attack record](docs/member-c-attacks.md) for per-member evidence.

Run the full test suite from the project root with:

```powershell
forge test -vv
```

If PowerShell cannot find `forge`, add Foundry's `bin` directory to `PATH` or invoke `forge.exe` by its full path.
