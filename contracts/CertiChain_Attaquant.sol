// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {CertiChain} from "./CertiChain_vulnerable.sol";

contract AttaqueRevocation {
    CertiChain public immutable cible;

    constructor(address cibleAdresse) {
        cible = CertiChain(cibleAdresse);
    }

    // F4: delete a certificate without authorization.
    function supprimer(string memory idCertificat) external {
        cible.supprimerCertificat(idCertificat);
    }

    // F5: revoke a certificate without authorization.
    function revoquer(string memory idCertificat, string memory motif) external {
        cible.revoquerCertificat(idCertificat, motif);
    }

    // F9: observe whether an unknown certificate is reported as valid.
    function verifier(string memory idCertificat)
        external
        view
        returns (
            string memory intitule,
            string memory nomApprenant,
            address etablissement,
            uint dateEmission,
            bool estValide
        )
    {
        return cible.verifierCertificat(idCertificat);
    }
}
