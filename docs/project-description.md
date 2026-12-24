# CertiChain - Project Description

## Overview

CertiChain is a blockchain-based project for managing academic certificates.

## Objectives

- Analyze the security of the original smart contract.
- Identify vulnerabilities.
- Demonstrate security weaknesses.
- Develop a more secure smart contract.
- Test the security improvements.

## Technologies

- Solidity
- Ethereum-compatible blockchain
- Remix IDE
- Foundry
- GitHub

## Member C security decisions

- A certificate may be revoked only by the institution that issued it.
- An institution that issued a certificate may revoke it even if its accreditation later changes. The accredited-status check is outside this revocation decision.
- Verification of an unknown certificate ID returns `estValide == false`; it does not throw.
