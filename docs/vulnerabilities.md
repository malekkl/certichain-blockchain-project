# Identified Vulnerabilities

The findings F1-F9 are documented in the [manual audit](manual-audit.md) and refer to the original vulnerable contract, `contracts/CertiChain_vulnerable.sol`.

Remediation is partial: F4, F5, and F9 have fixes in `contracts/CertiChain_Securise.sol`. F1, F2, F3, F6, F7, and F8 remain unaddressed in that contract. The 11 current Foundry tests cover F4, F5, and F9 only; see the [security improvements](security-improvements.md) and [attack record](member-c-attacks.md).
