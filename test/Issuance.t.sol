// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";
import {CertiChain} from "../contracts/CertiChain_vulnerable.sol";
import {AttaqueEmission} from "../contracts/CertiChain_Attaquant.sol";
import {CertiChain as CertiChainSecurise} from "../contracts/CertiChain_Securise.sol";

contract IssuanceTest is Test {
    CertiChain certi;
    AttaqueEmission attaque;
    address school = makeAddr("school");
    address student = makeAddr("student");

    // Runs before each test: one real school and one real diploma
    function setUp() public {
        certi = new CertiChain();
        attaque = new AttaqueEmission(address(certi));
        certi.enregistrerEtablissement(school, "Test University", "Tunis");
        vm.prank(school); // the next call comes from the school
        certi.emettreCertificat("DIP1", "Engineer", "Test Student", student);
    }

    function test_F2_anyoneCanIssue() public {
        attaque.attaqueF2("FAKE1", student);
        (,, address issuer,, bool valid) = certi.verifierCertificat("FAKE1");
        assertEq(issuer, address(attaque));
        assertTrue(valid);
    }

    function test_F3_anyoneCanEditTitle() public {
        attaque.attaqueF3("DIP1");
        (string memory title,, address issuer,, bool valid) = certi.verifierCertificat("DIP1");
        assertEq(title, "Hacked title");
        assertEq(issuer, school);
        assertTrue(valid);
    }

    function test_F6_duplicateIdOverwrites() public {
        vm.prank(school);
        certi.revoquerCertificat("DIP1", "Error");
        attaque.attaqueF6("DIP1", student);
        (string memory title,,,, bool valid) = certi.verifierCertificat("DIP1");
        assertEq(title, "Fake diploma");
        assertTrue(valid);
        assertEq(certi.obtenirCertificatsApprenant(student).length, 2);
    }
}

contract IssuanceFixedTest is Test {
    CertiChainSecurise certi;
    AttaqueEmission attaque;
    address school = makeAddr("school");
    address student = makeAddr("student");

    function setUp() public {
        certi = new CertiChainSecurise();
        attaque = new AttaqueEmission(address(certi));
        certi.enregistrerEtablissement(school, "Test University", "Tunis");
        vm.prank(school);
        certi.emettreCertificat("DIP1", "Engineer", "Test Student", student);
    }

    function test_F2_fakeSchoolCannotIssue() public {
        vm.expectRevert();
        attaque.attaqueF2("FAKE1", student);
    }

    function test_F3_titleCannotChange() public {
        vm.expectRevert();
        attaque.attaqueF3("DIP1");
        (string memory title,,,,) = certi.verifierCertificat("DIP1");
        assertEq(title, "Engineer");
    }

    function test_F6_idMustBeUnique() public {
        vm.expectRevert();
        vm.prank(school);
        certi.emettreCertificat("DIP1", "Other", "Someone Else", student);
    }
}