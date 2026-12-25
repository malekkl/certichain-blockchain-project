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

Partial implementation and testing:

- F4, F5, and F9 have fixes in `contracts/CertiChain_Securise.sol`.
- F1, F2, F3, F6, F7, and F8 remain unaddressed in the secured contract.
- The Foundry suite currently has 11 tests covering F4, F5, and F9; it does not verify the remaining findings.

See [the manual audit](docs/manual-audit.md) for all findings and [security improvements](docs/security-improvements.md) for remediation status.

Run the full test suite from the project root with:

```powershell
forge test -vv
```

If PowerShell cannot find `forge`, add Foundry's `bin` directory to `PATH` or invoke `forge.exe` by its full path.
