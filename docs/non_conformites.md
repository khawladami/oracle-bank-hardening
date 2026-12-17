# Non-conformités et faux positifs (étape 22)

Source : results/before (tag audit-avant-v2). Résultat : 5 conformes, 1 à justifier, 12 non conformes sur 18 (27,8 %).

| Contrôle | Constat | Décision | Remédiation prévue |
|---|---|---|---|
| SEC-01 | OLD_EMPLOYEE, SCOTT, TEST_DBA ouverts et inutilisés | Vrai problème | Verrouiller les 3 comptes (H01, H02, H03) |
| SEC-02 | Les mêmes 3 comptes, profil BANK_WEAK_PROFILE | Vrai problème, même cause que SEC-01 | Verrouillage et changement de profil (H03, H06) |
| SEC-03 | SCOTT garde son mot de passe par défaut | Vrai problème | Changer le mot de passe puis verrouiller (H01) |
| SEC-04 | TEST_DBA a le rôle DBA | Vrai problème | REVOKE DBA (H02) |
| SEC-06 | BANK_APP a SELECT ANY TABLE | Vrai problème | Remplacer par des droits objet via rôle (H05) |
| SEC-07 | PDBADMIN a PDB_DBA avec ADMIN OPTION | Exception justifiée : compte technique créé par Oracle | Retirer ADMIN OPTION si possible (H10) |
| SEC-09 | PUBLIC a SELECT sur BANK_OWNER.CUSTOMERS | Vrai problème | REVOKE SELECT FROM PUBLIC (H04) |
| SEC-10 | FAILED_LOGIN_ATTEMPTS illimité (BANK_WEAK_PROFILE, DEFAULT) | Vrai problème | Profil durci (H06) |
| SEC-11 | PASSWORD_LIFE_TIME illimité (BANK_WEAK_PROFILE, DEFAULT) | Vrai problème | Profil durci (H06) |
| SEC-12 | Pas de fonction de complexité, réutilisation illimitée (3 profils) | Vrai problème | Fonction de vérification et limites de réutilisation (H06) |
| SEC-14 | ORA_LOGON_FAILURES non activée | Vrai problème | Politique d'audit (H07) |
| SEC-15 | Aucune politique d'audit admin ni sur les objets BANK_OWNER | Vrai problème | Politiques d'audit (H07) |
| SEC-18 | Tablespace USERS non chiffré, audit_sys_operations = FALSE | Vrai problème | audit_sys_operations = TRUE (H08), chiffrement TDE (H09) ou risque résiduel |

## Faux positifs

Aucun faux positif confirmé. Un défaut de règle a été corrigé avant tout durcissement : SEC-01 testait aussi les comptes verrouillés. Les résultats AVANT sont restés identiques (tag audit-avant-v2).

## Remarque

SEC-10, 11 et 12 signalent le profil DEFAULT parce que BANK_OWNER, PDBADMIN et SEC_AUDITOR l'utilisent. Ce n'est pas une erreur de la règle : ces comptes seront déplacés vers le profil durci.