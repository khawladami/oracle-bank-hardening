# Vulnérabilités injectées volontairement (environnement de test uniquement)

| ID  | Défaut | Origine | Contrôle | Correction | Risque |
|-----|--------|---------|----------|------------|--------|
| V01 | Compte SCOTT, mot de passe par défaut | 05 : CREATE USER | C01 | H01 verrouiller | Critique |
| V02 | TEST_DBA possède le rôle DBA | 05 : GRANT DBA | C03 | H02 REVOKE DBA | Critique |
| V03 | OLD_EMPLOYEE actif, jamais utilisé | 05 : CREATE USER | C02 | H03 verrouiller | Moyen |
| V04 | CUSTOMERS lisible par PUBLIC | 05 : GRANT TO PUBLIC | C05 | H04 REVOKE | Critique |
| V05 | BANK_APP a SELECT ANY TABLE | 05 : GRANT | C04 | H05 REVOKE | Élevé |
| V06 | Profil sans limites ni vérification | 05 : CREATE PROFILE | C06-C08 | H06 profil durci | Élevé |
| V07 | Aucune politique d'audit sur BANK_OWNER | Absence | C09 | H07 politique d'audit | Élevé |
| V08 | audit_sys_operations = FALSE | Valeur par défaut | C17 | H08 paramètre + redémarrage | Moyen |
| V09 | Tablespace USERS non chiffré | Valeur par défaut | C14 | H09 TDE ou risque résiduel | Moyen |

Le mot de passe de SCOTT (public) est la seule valeur en clair du dépôt : c'est la vulnérabilité V01 elle-même.
