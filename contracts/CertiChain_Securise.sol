// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

contract CertiChain {
    struct Etablissement {
        string nom;
        string adresse;
        bool estAccredite;
    }

    struct Certificat {
        string intitule;
        string nomApprenant;
        address adresseApprenant;
        uint dateEmission;
        string etablissementNom;
        address etablissementAdresse;
        bool estRevoque;
        string motifRevocation;
    }

    address public administrateur;
    mapping(address => Etablissement) public etablissements;
    mapping(string => Certificat) public certificats;
    mapping(string => bool) public certificatExiste;
    string[] public listeCertificats;

    event EtablissementEnregistre(address compte, string nom);
    event CertificatEmis(string idCertificat, string intitule, address apprenant);
    event CertificatRevoque(string idCertificat, string motif);

    error SuppressionInterdite();
    error ModificationInterdite();
    error CertificatDejaExistant(string idCertificat);
    error CertificatInconnu(string idCertificat);
    error NonEmetteur(address appelant, address emetteur);



        // Member A: errors, events and modifiers
    error NonAdministrateur(address appelant);
    error EtablissementNonAccredite(address appelant);
    error AdresseNulle();

    event AccreditationModifiee(address compte, bool statut);
    event AdministrationTransferee(address ancienAdmin, address nouveauAdmin);

    modifier onlyAdmin() {
        if (msg.sender != administrateur) {
            revert NonAdministrateur(msg.sender);
        }
        _;
    }

    modifier onlyAccredite() {
        if (!etablissements[msg.sender].estAccredite) {
            revert EtablissementNonAccredite(msg.sender);
        }
        _;
    }
    /////


    constructor() {
        administrateur = msg.sender;
    }

    function  enregistrerEtablissement(
        address compte,
        string memory nom,
        string memory adresse
    ) public onlyAdmin {// FIX F1: admin only
        etablissements[compte] = Etablissement({
            nom: nom,
            adresse: adresse,
            estAccredite: true
        });
        emit EtablissementEnregistre(compte, nom);
    }

    // FIX F7: admin only, and the change is logged
    function modifierAccreditation(address compte, bool statut) public onlyAdmin {
        etablissements[compte].estAccredite = statut;
        emit AccreditationModifiee(compte, statut);
    }
    // FIX F2: only an accredited institution can issue
    function emettreCertificat(
        string memory idCertificat,
        string memory intitule,
        string memory nomApprenant,
        address adresseApprenant
    ) public onlyAccredite {
        // FIX F6: reject an existing ID
        if (certificatExiste[idCertificat]) {
            revert CertificatDejaExistant(idCertificat);
        }
        certificats[idCertificat] = Certificat({
            intitule: intitule,
            nomApprenant: nomApprenant,
            adresseApprenant: adresseApprenant,
            dateEmission: block.timestamp,
            etablissementNom: etablissements[msg.sender].nom,
            etablissementAdresse: msg.sender,
            estRevoque: false,
            motifRevocation: ""
        });
        certificatExiste[idCertificat] = true;
        listeCertificats.push(idCertificat);
        emit CertificatEmis(idCertificat, intitule, adresseApprenant);
    }

    // FIX F3: certificates cannot be modified after issuance
    function modifierCertificat(string memory, string memory) public pure {
        revert ModificationInterdite();
    }
    // FIX F5: only the institution stored as the issuer may revoke.
    function revoquerCertificat(string memory idCertificat, string memory motif) public {
        if (!certificatExiste[idCertificat]) {
            revert CertificatInconnu(idCertificat);
        }

        Certificat storage c = certificats[idCertificat];
        if (msg.sender != c.etablissementAdresse) {
            revert NonEmetteur(msg.sender, c.etablissementAdresse);
        }

        c.estRevoque = true;
        c.motifRevocation = motif;
        emit CertificatRevoque(idCertificat, motif);
    }

    // FIX F4: certificate deletion is not allowed.
    function supprimerCertificat(string memory) public pure {
        revert SuppressionInterdite();
    }

    // FIX F9: existence is part of validity, so unknown IDs are invalid.
    function verifierCertificat(string memory idCertificat)
        public
        view
        returns (
            string memory intitule,
            string memory nomApprenant,
            address etablissement,
            uint dateEmission,
            bool estValide
        )
    {
        Certificat storage c = certificats[idCertificat];
        return (
            c.intitule,
            c.nomApprenant,
            c.etablissementAdresse,
            c.dateEmission,
            certificatExiste[idCertificat] && !c.estRevoque
        );
    }

    function obtenirCertificatsApprenant(address apprenant)
        public
        view
        returns (string[] memory)
    {
        uint compteur = 0;
        for (uint i = 0; i < listeCertificats.length; i++) {
            if (certificats[listeCertificats[i]].adresseApprenant == apprenant) {
                compteur++;
            }
        }

        string[] memory resultat = new string[](compteur);
        uint index = 0;
        for (uint i = 0; i < listeCertificats.length; i++) {
            if (certificats[listeCertificats[i]].adresseApprenant == apprenant) {
                resultat[index] = listeCertificats[i];
                index++;
            }
        }
        return resultat;
    }

        // FIX F8: admin only, no zero address, and the change is logged
    function transfererAdministration(address nouveauAdmin) public onlyAdmin {
        if (nouveauAdmin == address(0)) {
            revert AdresseNulle();
        }
        emit AdministrationTransferee(administrateur, nouveauAdmin);
        administrateur = nouveauAdmin;
    }
}
