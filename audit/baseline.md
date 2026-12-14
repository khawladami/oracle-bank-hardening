# Baseline de sécurité - état initial (avant durcissement)

Date : 14 décembre 2026 - Base : Oracle AI Database 26ai Free 23.26.3.0.0 (PDB FREEPDB1) - Compte d'audit : SEC_AUDITOR (lecture seule)
Requêtes : audit/baseline_queries.sql - Preuves : docs/evidence/baseline_requetes.txt et 14_baseline_requetes_1 à 4.png
Résultat : 5 contrôles conformes, 1 à justifier, 12 non conformes sur 18.

## 1. Résultats par contrôle

| Contrôle | Constat | Valeur attendue | Verdict |
|---|---|---|---|
| SEC-01 Comptes inutilisés | OLD_EMPLOYEE, SCOTT, TEST_DBA et PDBADMIN ne se sont jamais connectés | Aucun compte inutilisé ouvert | Non conforme |
| SEC-02 État des comptes | 8 comptes applicatifs ouverts ; SCOTT, OLD_EMPLOYEE et TEST_DBA ne sont pas justifiés | Aucun compte ouvert sans justification | Non conforme |
| SEC-03 Comptes par défaut | SCOTT a un mot de passe par défaut ; SYS, SYSTEM et SYSRAC sont ouverts (normal) | Comptes par défaut inutilisés verrouillés, aucun mot de passe par défaut | Non conforme |
| SEC-04 Rôle DBA | TEST_DBA possède le rôle DBA | Rôle DBA réservé à l'administration autorisée (0 compte applicatif) | Non conforme |
| SEC-05 Privilèges dangereux | Aucun privilège dangereux accordé directement (hors comptes Oracle) | Aucun privilège administratif injustifié | Conforme |
| SEC-06 Privilèges ANY | BANK_APP possède SELECT ANY TABLE | Aucun privilège ANY injustifié sur les comptes applicatifs | Non conforme |
| SEC-07 ADMIN OPTION | PDBADMIN détient PDB_DBA avec ADMIN OPTION (compte créé par Oracle) | Aucune délégation ADMIN OPTION injustifiée | À justifier |
| SEC-08 GRANT OPTION | Aucun privilège objet délégable | Aucune délégation GRANT OPTION injustifiée | Conforme |
| SEC-09 Droits de PUBLIC | PUBLIC peut lire BANK_OWNER.CUSTOMERS | Aucun objet applicatif sensible exposé à PUBLIC | Non conforme |
| SEC-10 Tentatives échouées | BANK_PROFILE = 5 ; BANK_WEAK_PROFILE et DEFAULT = UNLIMITED | FAILED_LOGIN_ATTEMPTS de 5 au maximum pour chaque profil utilisé | Non conforme |
| SEC-11 Durée de vie du mot de passe | BANK_PROFILE = 90 jours ; BANK_WEAK_PROFILE et DEFAULT = UNLIMITED | PASSWORD_LIFE_TIME de 90 jours au maximum pour chaque profil utilisé | Non conforme |
| SEC-12 Réutilisation et complexité | Aucune fonction de vérification (NULL) et réutilisation illimitée dans DEFAULT et BANK_WEAK_PROFILE ; BANK_PROFILE en hérite | Réutilisation limitée et fonction de vérification active | Non conforme |
| SEC-13 Audit unifié | Unified Auditing = TRUE | Audit unifié disponible (TRUE) | Conforme |
| SEC-14 Connexions échouées auditées | Aucune politique d'audit activée, ORA_LOGON_FAILURES incluse | Les connexions échouées sont enregistrées (politique active) | Non conforme |
| SEC-15 Actions administratives auditées | Aucune politique activée, aucune sur BANK_OWNER | Les actions administratives sont enregistrées (politiques actives, dont BANK_OWNER) | Non conforme |
| SEC-16 Écouteur | Un seul point d'écoute TCP 1521 ; port Docker lié à 127.0.0.1 | Écouteur exposé uniquement sur les interfaces nécessaires | Conforme |
| SEC-17 Ports et services | Seul le port 1521 est publié, sur 127.0.0.1 ; service freepdb1 | Seuls les ports et services nécessaires sont exposés | Conforme |
| SEC-18 Paramètres sensibles | audit_sys_operations = FALSE ; wallet NOT_AVAILABLE ; tablespace USERS non chiffré | Paramètres sensibles justifiés (audit_sys_operations = TRUE, chiffrement ou risque résiduel documenté) | Non conforme |

## 2. Correspondance vulnérabilités, contrôles internes et catalogue officiel

| Vulnérabilité | Contrôle interne | Contrôle officiel |
|---|---|---|
| V01 SCOTT, mot de passe par défaut | C01 | SEC-03 (et SEC-02) |
| V02 TEST_DBA a le rôle DBA | C03 | SEC-04 |
| V03 OLD_EMPLOYEE jamais utilisé | C02 | SEC-01 |
| V04 CUSTOMERS lisible par PUBLIC | C05 | SEC-09 |
| V05 BANK_APP a SELECT ANY TABLE | C04 | SEC-06 (et SEC-05) |
| V06 Profil sans limites ni vérification | C06 à C08 | SEC-10 à SEC-12 |
| V07 Aucune politique d'audit sur BANK_OWNER | C09 | SEC-14, SEC-15 |
| V08 audit_sys_operations = FALSE | C17 | SEC-18 |
| V09 Tablespace USERS non chiffré | C14 | SEC-18 |

## 3. Observations

- BANK_PROFILE est strict pour les tentatives échouées et la durée de vie, mais il hérite du profil DEFAULT pour la réutilisation et la fonction de vérification : SEC-12 est donc non conforme pour lui aussi.
- Les écarts SEC-07 (PDBADMIN) et SEC-03 (SYS, SYSTEM, SYSRAC) concernent des comptes créés par Oracle : à justifier plutôt qu'à corriger.
- Les contrôles SEC-14 et SEC-15 sont non conformes en lecture SYSDBA comme en lecture SEC_AUDITOR : l'absence de politique d'audit est réelle.
- L'exposition réseau est limitée à la machine locale (127.0.0.1) : pas de vulnérabilité injectée à ce niveau.

## 4. Rejouer la baseline

powershell -ExecutionPolicy Bypass -File audit\run_baseline.ps1


## 5. Valeurs de départ des indicateurs

| Indicateur | Valeur de départ | Cible après durcissement |
|---|---|---|
| K1 Taux de conformité global | 5 / 18 = 27,8 % | au moins 90 % |
| K2 Comptes (SEC-01 à SEC-03) | 0 / 3 = 0 % | pas de catégorie sous 80 % |
| K2 Privilèges (SEC-04 à SEC-09) | 2 / 6 = 33,3 % | pas de catégorie sous 80 % |
| K2 Authentification (SEC-10 à SEC-12) | 0 / 3 = 0 % | pas de catégorie sous 80 % |
| K2 Audit (SEC-13 à SEC-15) | 1 / 3 = 33,3 % | pas de catégorie sous 80 % |
| K2 Réseau (SEC-16 et SEC-17) | 2 / 2 = 100 % | pas de catégorie sous 80 % |
| K2 Configuration (SEC-18) | 0 / 1 = 0 % | pas de catégorie sous 80 % |
| K3 Constats critiques et élevés | 3 critiques et 3 élevés (provisoire, avant la matrice de risques) | 0 critique, 0 élevé non justifié |
| K4 Comptes à privilèges excessifs | 2 (TEST_DBA : rôle DBA ; BANK_APP : SELECT ANY TABLE) | 0 |

Règle : un contrôle à justifier n'est pas compté comme conforme tant qu'il n'est pas justifié.

