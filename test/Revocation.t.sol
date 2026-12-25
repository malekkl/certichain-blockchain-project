// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";
import {CertiChain as CertiChainVulnerable} from "../contracts/CertiChain_vulnerable.sol";
import {CertiChain as CertiChainSecurise} from "../contracts/CertiChain_Securise.sol";
import {AttaqueRevocation} from "../contracts/CertiChain_Attaquant.sol";

contract RevocationTest is Test {
    address issuer = makeAddr("issuer");
    address student = makeAddr("student");
    address attacker = makeAddr("attacker");

    CertiChainVulnerable vulnerable;
    CertiChainSecurise secured;

    function setUp() public {
        vulnerable = new CertiChainVulnerable();
        secured = new CertiChainSecurise();

        vulnerable.enregistrerEtablissement(issuer, "Fictional University", "Fictional District");
        secured.enregistrerEtablissement(issuer, "Fictional University", "Fictional District");

        vm.prank(issuer);
        vulnerable.emettreCertificat("CERT-C4", "Blockchain Basics", "Alex Example", student);
        vm.prank(issuer);
        secured.emettreCertificat("CERT-C4", "Blockchain Basics", "Alex Example", student);
    }

    function test_F4_attackDeletesBeforeFix() public {
        vm.prank(attacker);
        vulnerable.supprimerCertificat("CERT-C4");

        (string memory title,,,,) = vulnerable.verifierCertificat("CERT-C4");
        assertEq(title, "");
    }

    function test_F4_deleteBlockedAfterFix() public {
        vm.expectRevert(
            abi.encodeWithSelector(CertiChainSecurise.SuppressionInterdite.selector)
        );
        vm.prank(attacker);
        secured.supprimerCertificat("CERT-C4");

        (string memory title,,,,) = secured.verifierCertificat("CERT-C4");
        assertEq(title, "Blockchain Basics");
    }

    function test_F5_attackRevokesBeforeFix() public {
        vm.prank(attacker);
        vulnerable.revoquerCertificat("CERT-C4", "Fictional false reason");

        (,,,, bool valid) = vulnerable.verifierCertificat("CERT-C4");
        assertFalse(valid);
    }

    function test_F5_otherAccountCannotRevokeAfterFix() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                CertiChainSecurise.NonEmetteur.selector,
                attacker,
                issuer
            )
        );
        vm.prank(attacker);
        secured.revoquerCertificat("CERT-C4", "Fictional false reason");

        (,,,, bool valid) = secured.verifierCertificat("CERT-C4");
        assertTrue(valid);
    }

    function test_F5_onlyIssuerCanRevokeAfterFix() public {
        vm.prank(issuer);
        secured.revoquerCertificat("CERT-C4", "Issued in error");

        (,,,, bool valid) = secured.verifierCertificat("CERT-C4");
        assertFalse(valid);
    }

    function test_F9_unknownCertificateIsValidBeforeFix() public {
        (string memory title,,,, bool valid) =
            vulnerable.verifierCertificat("UNKNOWN-CERT");

        assertEq(title, "");
        assertTrue(valid);
    }

    function test_F9_unknownCertificateIsInvalidAfterFix() public {
        (string memory title,,,, bool valid) =
            secured.verifierCertificat("UNKNOWN-CERT");

        assertEq(title, "");
        assertFalse(valid);
    }

    function test_normalUseIssuerCanVerifyCertificateAfterFix() public {
        (string memory title, string memory learner, address issuingInstitution, , bool valid) =
            secured.verifierCertificat("CERT-C4");

        assertEq(title, "Blockchain Basics");
        assertEq(learner, "Alex Example");
        assertEq(issuingInstitution, issuer);
        assertTrue(valid);
    }

    function test_attackContractCanDemonstrateUnauthorizedCalls() public {
        AttaqueRevocation attack = new AttaqueRevocation(address(vulnerable));

        vm.prank(attacker);
        attack.revoquer("CERT-C4", "Fictional attack");

        (,,,, bool valid) = vulnerable.verifierCertificat("CERT-C4");
        assertFalse(valid);

        vm.prank(attacker);
        attack.supprimer("CERT-C4");

        (string memory title,,,,) = vulnerable.verifierCertificat("CERT-C4");
        assertEq(title, "");
    }
    
        function test_F5_revokeUnknownCertificateReverts() public {
        vm.expectRevert(
            abi.encodeWithSelector(CertiChainSecurise.CertificatInconnu.selector, "NOPE")
        );
        vm.prank(issuer);
        secured.revoquerCertificat("NOPE", "reason");
    }

    function test_F9_revokedCertificateKeepsDataButIsInvalid() public {
        vm.prank(issuer);
        secured.revoquerCertificat("CERT-C4", "Issued in error");

        (string memory title, string memory learner,,, bool valid) =
            secured.verifierCertificat("CERT-C4");

        assertEq(title, "Blockchain Basics");
        assertEq(learner, "Alex Example");
        assertFalse(valid);
    }
}
