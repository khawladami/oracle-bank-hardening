# Journal de bord

Une section par jour : fait / problèmes / décisions. Ce journal alimente la section
« Challenges encountered and solutions » du rapport. Corriger les informations ci-dessous si
elles ne correspondent pas à ce qui a été réellement fait.

Journal de bord

Une section par jour : fait / problèmes / décisions. Ce journal alimente la section « Challenges encountered and solutions » du rapport. Corriger les informations ci-dessous si elles ne correspondent pas à ce qui a été réellement fait.

Jour 1 - mardi 1er décembre 2026

Fait

Lecture du sujet (projet 07) et des consignes générales.
Planning du 1er au 12 décembre et cahier des charges établis avec l'aide d'une IA (Claude).
Image Docker gvenzl/oracle-free déjà présente en local : vérifiée.
Créée le 30/08/2026, architecture linux/amd64, auteur Gerald Venzl, licence de l'image Apache-2.0.
Digest : sha256:7ed34d0ade89c91a553c9cbe9d42457c758fa29a762aaaa3137541ff30a2d1cb.
Version de la base (relevée dans v$version) : Oracle AI Database 26ai Free Release 23.26.3.0.0.
Port 1521 libre, 8,2 Go de RAM disponibles pour Docker.
Conteneur de test jetable (port 1522) : démarrage correct, FREEPDB1 en READ WRITE.
Vues nécessaires à l'audit : toutes accessibles.
32 utilisateurs, 0 compte avec mot de passe par défaut, SYS seul dans le fichier de mots de passe, 54 lignes de profils.
Unified Auditing, Fine-grained Auditing, TDE : disponibles. Database Vault : indisponible.
remote_login_passwordfile = EXCLUSIVE ; audit_sys_operations = FALSE (à confirmer en C17).
Preuve enregistrée : docs/evidence/verification_image.txt.
Projet de départ (structure du dépôt et fichiers de documentation) préparé avec l'aide d'une IA (Claude) et reçu le soir sous forme de zip.

Problèmes

Les labels de l'image ne donnent pas la version d'Oracle : relevée dans la base.
Aucun statut healthy dans docker ps pour cette image : l'état de la base est vérifié avec les logs et une requête SQL.
La base neuve n'a aucun compte avec mot de passe par défaut : il faudra en créer un volontairement (jour 3 du planning) pour avoir un « avant » détectable.

Décisions

Ne pas retélécharger l'image du registre Oracle : l'image gvenzl/oracle-free locale est validée.
Ne pas réutiliser l'ancien conteneur oracle-free (état et mot de passe inconnus) : nouveau conteneur oracle-bank.
Figer l'image par son digest dans docker-compose.yml.
Publier le port 1521 sur 127.0.0.1 seulement.
Limite à documenter : Database Vault indisponible sur Oracle Free.
Dans les contrôles, séparer les comptes maintenus par Oracle (oracle_maintained = 'N') pour éviter les faux positifs.

Jour 2 - mercredi 2 décembre

Fait

Projet de départ introuvable dans Téléchargements : retrouvé dans le dossier « Mon projet oracle » du Bureau, puis extrait avec l'Explorateur Windows.
Dossier copié dans C:\Users\KH\oracle-bank-hardening (le vrai projet était le dossier intérieur : l'extraction avait créé un dossier imbriqué).
Fichier .env créé à partir de .env.example avec mes propres mots de passe ; contrôle : aucune occurrence de ChangeMe (Select-String).
Documents de travail reçus (PDF) : programme jour par jour, checklist des 44 étapes, guide pas à pas des phases 1 et 2.
Git for Windows installé (C:\Program Files\Git\cmd\git.exe présent).

Problèmes

git non reconnu : la fenêtre PowerShell ouverte avant l'installation ne connaissait pas le nouveau PATH. Solution : $env:Path += ";C:\Program Files\Git\cmd" (valable pour la fenêtre en cours), puis ouvrir une nouvelle fenêtre.
Erreur de syntaxe PowerShell : <chemin> tapé tel quel (espace réservé non remplacé par le vrai chemin). Solution : extraction via l'Explorateur.

Décisions

Travailler depuis C:\Users\KH\oracle-bank-hardening.
Laisser le zip et le dossier extrait sur le Bureau comme sauvegarde.

Jour 3 - jeudi 3 décembre

Fait

Git opérationnel : git version 2.56.1.windows.2.
Python 3.13.9 présent (version relevée pour la section « Implementation Environment » du rapport).
Dépôt Git initialisé (git init -b main). .env bien ignoré : git check-ignore -v .env renvoie .gitignore:2:.env. Fichiers ajoutés avec git add ., sans .env.
Réception d'une checklist d'exigences détaillée (31 sections, en anglais).

Problèmes

Avertissements LF will be replaced by CRLF lors de git add : sans conséquence (fins de ligne Windows).

Décisions

Garder deux niveaux d'exigences : exigences.md pour le suivi quotidien, et la checklist détaillée pour la vérification finale (11 et 12 décembre).
Points à traiter avant la remise : rapport et présentation en anglais ; autorisation écrite du professeur pour le travail individuel.

Jour 4 - vendredi 4 décembre

Fait

Identité Git configurée (user.name, user.email).
Contrôles avant commit : .env absent de git status ; verification_image.txt rangé dans docs/evidence/.
Premier commit : a580c41 « Day 1: project structure, requirements, client brief » (17 fichiers, 377 lignes).
Mise à jour du journal (ce fichier).
Dépôt envoyé sur GitHub (privé), 3 commits poussés.

Problèmes

git config --global user.name ne renvoyait rien : l'identité Git n'avait jamais été configurée. Solution : git config --global avec mon nom et mon e-mail.
Commandes collées au milieu de l'ancien texte du terminal : résultat illisible. Solution : cls, puis une commande à la fois.

Décisions

Terminer la phase 1 (envoi du dépôt sur GitHub, en privé), puis passer à la phase 2.

Reste à faire

Phase 2 : démarrer Oracle avec Docker Compose, créer le compte d'audit, tester SQLcl et la connexion Python.

Jour 5 - samedi 5 décembre

Fait
Conteneur oracle-bank démarré avec Docker Compose (image figée par son digest, port publié sur 127.0.0.1 seulement). 
Base vérifiée : Oracle AI Database 26ai Free 23.26.3.0.0, FREEPDB1 en READ WRITE. 
Compte d'audit SEC_AUDITOR créé dans FREEPDB1 avec CREATE SESSION, SELECT_CATALOG_ROLE et AUDIT_VIEWER, sans le rôle DBA. 
Java 21 (Temurin 21.0.13.1) et SQLcl 26.3.2.0 installés. 
Connexion de SEC_AUDITOR validée avec SQLcl et avec Python (oracledb 26.2.0, environnement virtuel .venv). 
Refus vérifiés : création de table (ORA-01031) et lecture de SYS.USER$ (ORA-00942). 
Preuves : docs/evidence/phase2_preuves.txt et 11 captures d'écran. 
Script setup/test_connexion.py et requirements.txt ajoutés au dépôt.

Problèmes
Messages d'horloge --ATTENTION-- au démarrage d'Oracle sous Docker Desktop : décalage inférieur à la limite de 5 secondes, sans conséquence. 
DB_USER valait audit_scan dans .env et .env.example, alors que la checklist impose SEC_AUDITOR : nom aligné dans les deux fichiers. 
Java et SQLcl n'étaient pas installés. Installation de Java bloquée, puis erreur 1618 (Windows Installer occupé) : la fenêtre d'autorisation Windows était cachée dans la barre des tâches. 
Une fois la fenêtre traitée, Java s'est installé. Le mode « Sélection » de PowerShell (clic dans la fenêtre) a mis un script en pause.

Décisions
Nom du compte d'audit : SEC_AUDITOR (checklist). Ne pas réutiliser l'ancien conteneur oracle-free. 
Installer SQLcl dans C:\Users\KH\tools\sqlcl, hors du dépôt. Utiliser un environnement virtuel .venv et figer les versions dans requirements.txt. 
Ranger les scripts de test dans setup/.

## Jour 6 – 6 décembre 2026 – Phase 3 (base cible)

**Fait**
- Scripts 01 à 05 : compte d'audit, schéma bancaire, données de test, comptes légitimes, vulnérabilités V01 à V09.
- Données reproductibles : 300 clients, 480 comptes, 1 440 transactions (graine fixe 2026, date de référence fixe).
- reset_env.ps1 : reconstruction complète en 58 s, puis 67 s à la seconde exécution, résultats identiques (étape 11 validée).

**Problèmes rencontrés**
- Seulement 300 comptes au lieu de 480 : DBMS_RANDOM dans un WHERE donne un résultat non reproductible. Corrigé avec MOD(customer_id, 5) < 3.
- Fichiers de preuve en UTF-16 (Tee-Object sous PowerShell 5) : convertis en UTF-8.
- Commandes lancées depuis le mauvais dossier : toujours se placer dans oracle-bank-hardening d'abord.

**Décisions**
- Mots de passe uniquement dans .env, jamais dans Git.
- SCOTT/tiger conservé volontairement (V01), à documenter comme exception.

Jour 7 -14 décembre 2026 -Phase 4 : baseline de sécurité

Objectif
Établir l'état de référence de la base cible avant tout durcissement : 18 contrôles du catalogue officiel (SEC-01 à SEC-18), exécutés en lecture seule avec le compte SEC_AUDITOR.

Fait
- Liste des contrôles alignée sur le catalogue de docs/checklist_finale.md. La numérotation interne C01 à C17 est conservée et reliée aux SEC-xx par un tableau de correspondance (audit/baseline.md).
- audit/baseline_queries.sql (18 contrôles) et audit/run_baseline.ps1 (requêtes SQLcl avec SEC_AUDITOR, état de l'écouteur et ports publiés par Docker).
- audit/baseline.md : constat et verdict par contrôle, correspondance V01 à V09, observations.

Résultats
| Verdict | Contrôles | Nombre |
|---|---|---|
| Conforme | SEC-05, SEC-08, SEC-13, SEC-16, SEC-17 | 5 |
| À justifier | SEC-07 | 1 |
| Non conforme | SEC-01, SEC-02, SEC-03, SEC-04, SEC-06, SEC-09, SEC-10, SEC-11, SEC-12, SEC-14, SEC-15, SEC-18 | 12 |

Taux de conformité initial : 5 / 18 = 27,8 %. Les neuf vulnérabilités injectées V01 à V09 sont toutes détectées par la baseline.

Problèmes et résolutions
- ORA-00942 sur DBA_USERS_WITH_DEFPWD. Cause : SELECT_CATALOG_ROLE ne couvre pas cette vue. Solution : GRANT SELECT sur cette seule vue à SEC_AUDITOR, ajouté au script 01.
- Accents illisibles dans la sortie. Cause : SQLcl en UTF-8, console PowerShell en OEM. Solution : console passée en UTF-8 avant l'exécution.
- SEC-14 et SEC-15 sans aucune politique d'audit. Doute entre droits insuffisants et vrai constat. Solution : recoupé en SYSDBA, aucune politique active, constat confirmé.
- SEC-12 non conforme aussi pour BANK_PROFILE. Cause : il hérite du profil DEFAULT (réutilisation, complexité). À traiter dans le durcissement H06.

Décisions
- Droit minimal sur une seule vue plutôt qu'un rôle DBA pour SEC_AUDITOR (moindre privilège).
- Les comptes créés par Oracle (PDBADMIN, SYS, SYSTEM, SYSRAC) sont à justifier et non à corriger.
- Indicateur K4 : seule la référence de la source est corrigée (scripts C04, C05, C06 remplacés par les contrôles SEC-04, SEC-05, SEC-06) ; formule et cible inchangées.

Preuves
docs/evidence/baseline_requetes.txt, docs/evidence/14_baseline_requetes_1.png à 14_baseline_requetes_4.png, audit/baseline.md.

Suite
Contrôle qualité de la baseline (valeur attendue par contrôle, cohérence des indicateurs), puis phase 5 : audit AVANT.

## Jour 8 — mardi 15 décembre (phase 5 : audit « avant »)

Fait : 
Scripts d'audit SEC-01 à SEC-18 et orchestrateur run_audit.py, règles figées
avant l'audit initial (commit 67054e6). 
Audit « avant » exécuté : 18 contrôles,5 conformes, 12 non conformes, 1 à justifier (SEC-07, PDBADMIN), conformité initiale
27,8 %. 
Résultats dans results/before (controls.json, controls.csv, full_audit.log,
18 fichiers de preuve). Commit 2fb5b24, tag audit-avant, poussé sur GitHub.
Problèmes : 
full_audit.log ignoré par la règle *.log du .gitignore ; ajout de
l'exception !results/**/full_audit.log pour le versionner.
Décisions : 
résultats figés par le tag audit-avant (jamais réécrits) ; les faux
positifs seront traités à part en phase 6, sans modifier results/before.


## Jour 9 - jeudi 17 décembre (phase 6 : non-conformités et risques)

Fait :
Règle SEC-01 corrigée (ajout de account_status = 'OPEN') : les comptes verrouillés ne sont plus signalés. Audit relancé : résultats identiques (5 conformes, 1 à justifier, 12 non conformes, 27,8 %). results/before régénéré, commit 1bdd11e, tag audit-avant-v2 (le tag audit-avant est conservé).
Tri des constats dans docs/non_conformites.md : 12 vrais problèmes, aucun faux positif, 1 exception justifiée (SEC-07, PDBADMIN).
Matrice de risques docs/risk_assessment_matrix.csv : 10 risques (3 critiques, 3 élevés, 3 moyens, 1 faible), score = probabilité x impact calculé par script.
Plan de remédiation docs/remediation_plan.csv : 10 actions avec priorité, responsable, date, scripts de durcissement, de retour arrière et de vérification, risque résiduel.
Échelle des niveaux de risque de docs/indicateurs.md alignée sur l'énoncé (Élevé 10 à 16, Critique 17 à 25) ; aucune cible K modifiée. Baseline copiée dans docs/security_baseline.md (FR-01).

Problèmes :
Règle SEC-01 trop large : elle ignorait le statut du compte, donc verrouiller un compte ne l'aurait jamais rendue conforme. Corrigée avant tout durcissement.
Écart d'échelle entre mon document (16 = critique) et l'énoncé (16 = élevé) ; aucun score concerné, échelle alignée.
Noms de fichiers : l'énoncé impose docs/risk_assessment_matrix.csv, docs/remediation_plan.csv et sql/hardening/SEC-xx_*.sql, différents de ma checklist initiale ; l'énoncé fait foi.

Décisions :
Les résultats AVANT n'ont pas changé de statut ; la régénération de results/before est tracée par le tag audit-avant-v2.
Scripts de durcissement nommés d'après l'énoncé (SEC-xx_nom.sql) à la place de H01 à H10.
Chiffrement TDE du tablespace USERS : tenté seulement si le temps le permet, sinon risque résiduel documenté (R-09).

## Jour 10 - vendredi 18 décembre 2026 (phase 7 : durcissement)

Fait :
- 10 scripts de durcissement (sql/hardening), 10 de retour arrière (sql/rollback),
  9 tests (sql/tests), lanceurs tools/apply_hardening.ps1 et rollback_all.ps1.
- Cycle validé : durcissement appliqué (audit : 17 conformes sur 18, 94,4 %,
  12 différences avec l'avant), retour arrière complet puis audit identique à
  l'avant (0 différence), réapplication propre.
- Preuves : docs/evidence/hardening_application.txt, rollback_application.txt,
  audit_apres_essai, audit_apres_rollback.

Problèmes et solutions :
- SEC-06 : le script fourni ajoutait des droits directs à BANK_APP en plus de
  son rôle. La vérification des droits avant durcissement a montré que
  BANK_APP_ROLE suffit : seul REVOKE SELECT ANY TABLE a été conservé.
- ORA-01109 (database not open) : audit lancé trop tôt après le redémarrage du
  conteneur. Solution : vérifier que la base répond avant d'auditer.
- Les tests SEC-01 et SEC-02 listent les comptes autorisés (PDBADMIN, comptes
  applicatifs et d'audit) ; l'audit officiel les ignore, d'où CONFORME.
- Console PowerShell désordonnée par du texte collé pendant l'exécution :
  Ctrl+C puis cls.

Décisions :
- TDE du tablespace USERS non appliqué (portefeuille et clé maître requis) :
  risque résiduel R-09 documenté.
- audit_sys_operations réglé depuis CDB$ROOT (paramètre de toute l'instance),
  les autres correctifs sont appliqués dans FREEPDB1.
- SCOTT : mot de passe aléatoire puis verrouillage, plutôt que suppression,
  pour garder un retour arrière simple.

## Jour 11 - samedi 19 décembre 2026 (phase 8 : audit après, tests, répétabilité)

Fait :
- Audit « après » officiel exécuté dans results/after : 17 conformes sur 18, 0 à justifier, 1 non conforme (SEC-18), taux 94,4 % contre 27,8 % avant ; infractions 25 -> 1.
- Comparaison automatique (tools/compare_before_after.py) : 12 contrôles améliorés, 0 régression, 6 inchangés (SEC-05, 08, 13, 16, 17, 18). Fichiers dans results/comparison.
- 11 tests d'accès (tests/run_access_tests.py) : 4 positifs, 7 négatifs, 11 réussis.
- Piste d'audit validée (tests/check_audit_trail.py) : A1 connexions échouées, A2 CREATE ROLE / GRANT / REVOKE / DROP ROLE, A3 SELECT sur BANK_OWNER : 3 réussis sur 3.
- Répétabilité : 3 exécutions identiques à results/after (statuts, nombre d'infractions, taux) ; résultat dans results/repeatability/comparison.txt.
- Commit 9039d97, tag audit-apres, poussé sur GitHub.

Problèmes et solutions :
- matplotlib non installable sur le PC (pip : aucune distribution trouvée) : les deux graphiques ont été produits dans un autre environnement Python puis copiés dans results/comparison.
- T-N02 : l'INSERT de BANK_MANAGER est refusé avec ORA-41900 et non ORA-01031 comme prévu. Le refus est confirmé ; le code attendu du test a été corrigé.
- Push GitHub : plusieurs échecs (connexion coupée, erreur 408). Diagnostic : réseau instable ; réessayé plus tard avec succès.

Décisions :
- SEC-18 reste non conforme : risque résiduel R-09 accepté (TDE non appliqué, portefeuille et clé maître requis).
- Tests à ajouter pour couvrir la checklist : T-N02 (TEST_DBA crée un utilisateur), T-N05 (verrouillage après échecs répétés), T-N06 (délégation non autorisée) et preuve réseau NET-11.

Preuves : results/after, results/comparison, results/tests, results/repeatability. Commit lié : 9039d97.

Suite : README, diagrammes, rapport en anglais, présentation, script de démo.