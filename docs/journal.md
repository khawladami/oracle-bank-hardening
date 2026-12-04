# Journal de bord

Une section par jour : fait / problèmes / décisions. Ce journal alimente la section
« Challenges encountered and solutions » du rapport. Corriger les informations ci-dessous si
elles ne correspondent pas à ce qui a été réellement fait.

## Jour 1 - mardi 1er décembre 2026

**Fait**
- Lecture du sujet (projet 07) et des consignes générales ; checklist dans `exigences.md`.
- Fiche client (Atlas Bank) et indicateurs rédigés.
- Structure du dépôt Git et `docker-compose.yml` créés.
- Image Docker `gvenzl/oracle-free` déjà présente en local : vérifiée.
  - Créée le 30/08/2026, architecture linux/amd64, auteur Gerald Venzl, licence de l'image Apache-2.0.
  - Digest : `sha256:7ed34d0ade89c91a553c9cbe9d42457c758fa29a762aaaa3137541ff30a2d1cb`.
  - Version de la base (relevée dans `v$version`) : Oracle AI Database 26ai Free Release 23.26.3.0.0.
  - Port 1521 libre, 8,2 Go de RAM disponibles pour Docker.
- Conteneur de test jetable (port 1522) : démarrage correct, `FREEPDB1` en `READ WRITE`.
- Vues nécessaires à l'audit : toutes accessibles.
  - 32 utilisateurs, 0 compte avec mot de passe par défaut, `SYS` seul dans le fichier de mots de passe, 54 lignes de profils.
  - Unified Auditing, Fine-grained Auditing, TDE : disponibles. Database Vault : indisponible.
  - `remote_login_passwordfile` = EXCLUSIVE ; `audit_sys_operations` = FALSE (à confirmer en C17).
- Preuve enregistrée : `docs/evidence/verification_image.txt`.

**Problèmes**
- Les labels de l'image ne donnent pas la version d'Oracle : relevée dans la base.
- Aucun statut `healthy` dans `docker ps` pour cette image : l'état de la base est vérifié avec les logs et une requête SQL.
- La base neuve n'a aucun compte avec mot de passe par défaut : il faudra en créer un volontairement (jour 3) pour avoir un « avant » détectable.

**Décisions**
- Ne pas retélécharger l'image du registre Oracle : l'image `gvenzl/oracle-free` locale est validée.
- Ne pas réutiliser l'ancien conteneur `oracle-free` (état et mot de passe inconnus) : nouveau conteneur `oracle-bank`.
- Figer l'image par son digest dans `docker-compose.yml`.
- Publier le port 1521 sur `127.0.0.1` seulement.
- Limite à documenter : Database Vault indisponible sur Oracle Free.
- Dans les contrôles, séparer les comptes maintenus par Oracle (`oracle_maintained = 'N'`) pour éviter les faux positifs.

## Jour 2 - mercredi 2 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 3 - jeudi 3 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 4 - vendredi 4 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 5 - samedi 5 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 6 - dimanche 6 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 7 - lundi 7 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 8 - mardi 8 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 9 - mercredi 9 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 10 - jeudi 10 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 11 - vendredi 11 décembre

**Fait** :
**Problèmes** :
**Décisions** :

## Jour 12 - samedi 12 décembre (marge)

**Fait** :
**Problèmes** :
**Décisions** :
