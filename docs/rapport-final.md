# Rapport final — Audit et sécurisation de CertiChain

**Module :** Sécurité Blockchain et Contrats Intelligents

**Projet :** Audit et sécurisation d'un système décentralisé de certifications

**Groupe :** [noms des membres à compléter]

**Date :** 25 décembre 2026

> Ce rapport présente les travaux disponibles dans le dépôt. Les noms des
> membres, la version exacte de la taxonomie OWASP demandée par l'enseignant,
> ainsi que les captures d'écran manquantes doivent être complétés ou confirmés
> avant la remise définitive.

## Résumé exécutif

CertiChain est un prototype Solidity de gestion et de vérification de diplômes
et de certifications. L'audit du contrat initial a recensé neuf failles,
notées F1 à F9, portant principalement sur le contrôle d'accès, l'intégrité
des certificats et la validation de leur existence.

Le dépôt contient deux versions du contrat : le contrat volontairement
vulnérable, utilisé comme référence, et une version sécurisée. Les corrections
empêchent l'enregistrement non autorisé d'établissements, l'émission non
autorisée, la modification ou la suppression des certificats, la révocation
par un tiers, le réemploi d'un identifiant et la validation d'un identifiant
inconnu. Les changements d'accréditation et de propriétaire administratif
sont également limités à l'administrateur.

La suite Foundry comprend 25 tests comparant le comportement vulnérable et le
comportement corrigé. Au dernier lancement, les 25 tests ont réussi. Cette
validation porte sur les neuf failles documentées ; elle ne constitue pas un
audit exhaustif de tous les risques de conception.

## 1. Introduction et objectifs

L'objectif du projet est d'évaluer la sécurité d'un contrat intelligent de
certification académique, de démontrer les failles de la version initiale,
puis d'implémenter et de tester des corrections sans supprimer les
fonctionnalités métier principales.

Les travaux suivent les étapes demandées dans le sujet :

1. audit manuel et classification des failles ;
2. démonstration du comportement vulnérable ;
3. correction dans une version sécurisée ;
4. tests automatisés avant et après correction.

Le rapport décrit également les contributions par membre et les éléments qui
restent à compléter pour la remise.

## 2. Système étudié et décisions fonctionnelles

Le contrat stocke les établissements, les certificats, l'administrateur et
une liste d'identifiants de certificats. Un certificat contient son intitulé,
le nom et l'adresse de l'apprenant, sa date d'émission, l'établissement
émetteur et son état de révocation.

Les règles fonctionnelles retenues sont les suivantes :

- l'administrateur enregistre et accrédite les établissements ;
- seuls les établissements accrédités émettent des certificats ;
- les détails d'un certificat émis ne sont pas modifiables ;
- la suppression d'un certificat n'est pas autorisée ;
- seul l'établissement qui a émis le certificat peut le révoquer ;
- la révocation reste possible pour l'émetteur même si son accréditation
  change par la suite ;
- chaque identifiant de certificat est unique ;
- la vérification d'un identifiant inconnu retourne `estValide == false` sans
  faire échouer l'appel ;
- la consultation et la vérification restent accessibles publiquement.

Ces décisions sont aussi décrites dans
[project-description.md](project-description.md).

## 3. Périmètre et méthode

L'analyse compare les fichiers suivants :

- [CertiChain_vulnerable.sol](../contracts/CertiChain_vulnerable.sol) :
  version de référence volontairement vulnérable ;
- [CertiChain_Securise.sol](../contracts/CertiChain_Securise.sol) :
  version corrigée ;
- [CertiChain_Attaquant.sol](../contracts/CertiChain_Attaquant.sol) :
  fonctions d'attaque utilisées pour les démonstrations ;
- les tests Foundry dans le répertoire `test/`.

Pour chaque faille documentée, les tests démontrent le comportement de la
version vulnérable et vérifient le comportement attendu de la version
sécurisée. Les tests emploient des comptes fictifs et Foundry pour simuler les
appels d'attaquants, d'administrateurs et d'établissements.

Le rapport reprend les emplacements du contrat initial indiqués dans
[manual-audit.md](manual-audit.md). Les catégories et niveaux de sévérité
ci-dessous sont ceux de cet audit. Les références OWASP restent provisoires :
la version de la taxonomie doit être confirmée avec l'enseignant avant remise.

## 4. Résultats de l'audit et corrections

| ID | Faille et impact | Sévérité | Correction dans la version sécurisée | Référence OWASP provisoire |
|---|---|---|---|---|
| F1 | Tout compte pouvait enregistrer un établissement et l'accréditer. Cela permettait de créer une fausse institution. | Critique | `enregistrerEtablissement` est réservé à l'administrateur (`onlyAdmin`). | SC01 — contrôle d'accès ; version à confirmer |
| F2 | Tout compte pouvait émettre un certificat qui apparaissait valide. | Critique | `emettreCertificat` exige un établissement accrédité (`onlyAccredite`). | SC01 — contrôle d'accès ; version à confirmer |
| F3 | Tout compte pouvait modifier l'intitulé d'un certificat déjà émis. | Critique | `modifierCertificat` échoue systématiquement avec `ModificationInterdite`. | SC01 — contrôle d'accès ; version à confirmer |
| F4 | Tout compte pouvait supprimer les données d'un certificat. | Critique | `supprimerCertificat` échoue systématiquement avec `SuppressionInterdite`. | Contrôle d'accès ; code/version à confirmer |
| F5 | Tout compte pouvait révoquer un certificat appartenant à un autre établissement. | Élevée | L'identifiant doit exister et l'appelant doit être l'émetteur enregistré ; sinon, l'appel échoue. | SC01 — contrôle d'accès ; version à confirmer |
| F6 | Un identifiant réutilisé écrasait le certificat existant et était ajouté une seconde fois à la liste. | Critique | La présence est suivie dans `certificatExiste`; l'émission réutilisant un identifiant échoue avec `CertificatDejaExistant`. | SC02 — logique métier ; version à confirmer |
| F7 | Tout compte pouvait modifier l'accréditation d'un établissement. | Élevée | `modifierAccreditation` est réservé à l'administrateur et émet `AccreditationModifiee`. | SC01 — contrôle d'accès ; version à confirmer |
| F8 | Tout compte pouvait devenir administrateur ; l'adresse zéro était également acceptée. | Critique | Le transfert est réservé à l'administrateur, refuse l'adresse zéro et émet `AdministrationTransferee`. | SC01 — contrôle d'accès ; version à confirmer |
| F9 | Un identifiant absent était considéré valide, car les champs d'une entrée inconnue sont initialisés à zéro. | Élevée | La validité exige que l'identifiant existe et que le certificat ne soit pas révoqué. | Validation d'état/entrée ; mapping OWASP à confirmer |

Les corrections sont commentées par identifiant de faille dans le contrat
sécurisé. Le tableau détaillé des problèmes, corrections et justifications se
trouve également dans [security-improvements.md](security-improvements.md).

## 5. Implémentation de la version sécurisée

Le constructeur définit le compte déployeur comme administrateur. Les
modificateurs `onlyAdmin` et `onlyAccredite` protègent respectivement les
opérations d'administration et l'émission. Des erreurs personnalisées
permettent de distinguer plusieurs refus, notamment un appelant non
administrateur, un émetteur non accrédité, un identifiant déjà utilisé, un
certificat inconnu et un appelant qui n'est pas l'émetteur.

Les certificats ne peuvent être ni modifiés ni supprimés par l'interface
publique. La révocation conserve les données du certificat afin que celles-ci
restent consultables, tout en retournant un état invalide. Les événements
`AccreditationModifiee` et `AdministrationTransferee` rendent les changements
administratifs observables.

## 6. Tests et résultats

**Configuration :** Solidity 0.8.20, Foundry 1.11.0.
**Commande :** `forge test -vv`.

| Fichier de test | Périmètre | Résultat |
|---|---|---|
| [Admin.t.sol](../test/Admin.t.sol) | F1, F7, F8 : attaques avant correction, refus après correction et gestion administrative normale | 8 réussis |
| [Issuance.t.sol](../test/Issuance.t.sol) | F2, F3, F6 : émission, modification et identifiant dupliqué, avant et après correction | 6 réussis |
| [Revocation.t.sol](../test/Revocation.t.sol) | F4, F5, F9 : suppression, révocation, identifiant inconnu et usages normaux | 11 réussis |
| **Total** | **4 suites Foundry** | **25 réussis, 0 échec, 0 ignoré** |

Les tests confirment notamment qu'une institution fictive ne peut pas émettre,
qu'un titre reste inchangé après une tentative de modification, qu'un
identifiant dupliqué est refusé, que seul l'émetteur peut révoquer et qu'un
identifiant inconnu n'est pas valide. Le résultat complet du dernier lancement
est reproductible avec la commande ci-dessus.

## 7. Contributions et éléments de preuve

| Membre | Failles | Tests et documentation | Captures présentes |
|---|---|---|---|
| A | F1, F7, F8 | [Admin.t.sol](../test/Admin.t.sol), [member-a-attacks.md](member-a-attacks.md), `screenshots/MemberA_test_evidence.txt` | F1, F7 et F8 avant/après |
| B | F2, F3, F6 | [Issuance.t.sol](../test/Issuance.t.sol), [member-b-attacks.md](member-b-attacks.md), `screenshots/MemberB_test_evidence.txt` | F2 attaque/après ; F3 avant/attaque/après ; F6 avant/attaque/après/liste |
| C | F4, F5, F9 | [Revocation.t.sol](../test/Revocation.t.sol), [member-c-attacks.md](member-c-attacks.md), `screenshots/MemberC_test_evidence.txt` | F4 et F5 avant/après ; F9 état vulnérable |

Les captures ont été conservées dans `screenshots/`. Deux éléments visuels
restent à ajouter si des captures appariées avant/après sont exigées : une
capture explicite `F2_before` et une capture de l'état sécurisé `F9_after`.
Les tests automatisés couvrent ces comportements même si ces deux captures
manquent.

## 8. Limites et recommandations

Les corrections traitent les neuf failles consignées dans l'audit, mais
plusieurs questions de conception demandent une validation distincte avant
d'affirmer que le contrat est prêt pour une utilisation réelle :

1. **Données publiques :** les noms et adresses des apprenants sont stockés
   sur une blockchain publique. Il faut évaluer le consentement, la
   minimisation des données et la possibilité de placer des données
   personnelles hors chaîne.
2. **Coût de consultation :** `obtenirCertificatsApprenant` parcourt la liste
   complète des certificats à deux reprises. Son coût augmente avec le nombre
   d'enregistrements ; des essais de charge ou une stratégie d'indexation
   devraient être étudiés.
3. **Validation des entrées :** le contrat n'impose pas de règles générales
   sur les identifiants vides, les longueurs de texte ou toutes les adresses
   fournies à l'administrateur. Ces règles métier doivent être précisées avant
   d'ajouter des rejets.
4. **Précision des tests :** les tests sécurisés F2, F3 et F6 utilisent
   `expectRevert()` sans vérifier le sélecteur d'erreur exact. Des assertions
   sur les erreurs personnalisées et sur l'état inchangé après l'échec
   renforceraient ces tests.
5. **Classification OWASP :** confirmer la version de la taxonomie et les
   codes exacts avec l'enseignant ; ne pas présenter les références provisoires
   de ce rapport comme une correspondance certifiée.
6. **Remise complète :** le rapport est maintenant dans le dépôt, mais le jeu
   de diapositives et la préparation de l'exposé oral restent à réaliser et à
   vérifier par le groupe.

## 9. Conclusion

Le projet a transformé le contrat initial en une version qui applique des
contrôles d'accès aux opérations administratives et d'émission, préserve
l'intégrité des certificats, limite la révocation à l'émetteur, empêche la
suppression et le réemploi des identifiants, et distingue explicitement les
certificats inconnus des certificats valides.

Les 25 tests Foundry passent et couvrent les neuf failles recensées. Avant la
remise, le groupe doit compléter les noms, vérifier les références OWASP,
ajouter les captures manquantes si elles sont exigées, et préparer la
présentation et l'exposé oral. Ce travail est un prototype pédagogique et ne
constitue pas une certification de sécurité pour un déploiement réel.
