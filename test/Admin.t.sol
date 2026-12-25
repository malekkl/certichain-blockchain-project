// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";
import {CertiChain as CertiChainVulnerable} from "../contracts/CertiChain_vulnerable.sol";
import {CertiChain as CertiChainSecurise} from "../contracts/CertiChain_Securise.sol";

contract AdminTest is Test {
    CertiChainVulnerable vulnerable;
    CertiChainSecurise secured;

    address attacker = makeAddr("attacker");
    address university = makeAddr("university");

    // Runs before each test. This test contract is the admin of both.
    function setUp() public {
        vulnerable = new CertiChainVulnerable();
        secured = new CertiChainSecurise();
        vulnerable.enregistrerEtablissement(university, "Real University", "Tunis");
        secured.enregistrerEtablissement(university, "Real University", "Tunis");
    }

    // F1
    function test_F1_attackWorksBeforeFix() public {
        vm.prank(attacker);
        vulnerable.enregistrerEtablissement(attacker, "Fake University", "Nowhere");
        (,, bool accredited) = vulnerable.etablissements(attacker);
        assertTrue(accredited);
    }

    function test_F1_attackBlockedAfterFix() public {
        vm.expectRevert(abi.encodeWithSelector(CertiChainSecurise.NonAdministrateur.selector, attacker));
        vm.prank(attacker);
        secured.enregistrerEtablissement(attacker, "Fake University", "Nowhere");
    }

    // F7
    function test_F7_attackWorksBeforeFix() public {
        vm.prank(attacker);
        vulnerable.modifierAccreditation(university, false);
        (,, bool accredited) = vulnerable.etablissements(university);
        assertFalse(accredited);
    }

    function test_F7_attackBlockedAfterFix() public {
        vm.expectRevert(abi.encodeWithSelector(CertiChainSecurise.NonAdministrateur.selector, attacker));
        vm.prank(attacker);
        secured.modifierAccreditation(university, false);
    }

    // F8
    function test_F8_attackWorksBeforeFix() public {
        vm.prank(attacker);
        vulnerable.transfererAdministration(attacker);
        assertEq(vulnerable.administrateur(), attacker);
    }

    function test_F8_attackBlockedAfterFix() public {
        vm.expectRevert(abi.encodeWithSelector(CertiChainSecurise.NonAdministrateur.selector, attacker));
        vm.prank(attacker);
        secured.transfererAdministration(attacker);
    }

    function test_F8_zeroAddressRejected() public {
        vm.expectRevert(CertiChainSecurise.AdresseNulle.selector);
        secured.transfererAdministration(address(0));
    }

    // Normal use still works
    function test_adminCanStillManage() public {
        secured.modifierAccreditation(university, false);
        (,, bool accredited) = secured.etablissements(university);
        assertFalse(accredited);

        secured.transfererAdministration(university);
        assertEq(secured.administrateur(), university);
    }
}
