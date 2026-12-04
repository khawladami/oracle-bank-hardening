# Exigences du projet 07 - checklist finale

Projet individuel, date limite : **12 décembre 2026** (samedi). Date de travail visée : vendredi 11.
Soutenance : 15 min (3 min contexte/architecture, 5 min démo, 2 min résultats, 5 min questions).

## 1. Livrables

| # | Livrable | Contenu exigé | Statut |
|---|---|---|---|
| 1 | Rapport technique (PDF) | 25 à 40 pages hors annexes, en anglais, 16 sections (voir `plan_rapport.md`), diagrammes de sécurité, exemples de configuration | [ ] |
| 2 | Présentation de soutenance | PPTX ou PDF, 12 à 15 slides, séparée du rapport | [ ] |
| 3 | Code source et scripts | Scripts SQL/PL-SQL, Python, Bash, hardening, tests, jeux de données de démonstration, instructions d'exécution | [ ] |
| 4 | Dépôt Git (GitHub/GitLab) | README, prérequis, installation, configuration, diagrammes, scénarios de test, résultats, rapport PDF et présentation inclus | [ ] |
| 5 | Démonstration technique | Fonctions principales, scripts, un scénario métier réaliste, un incident/erreur, résultats et indicateurs | [ ] |
| + | Matrice d'évaluation des risques | Impact x probabilité, niveau, priorité | [ ] |
| + | Scripts de hardening | Un script par correction, avec retour arrière | [ ] |
| + | Résultats de conformité avant/après | Même audit rejoué, tableau comparatif | [ ] |

## 2. Critères d'acceptation (sujet)

| # | Critère | Preuve prévue | Statut |
|---|---|---|---|
| A1 | Les 15 contrôles sélectionnés sont tous évalués (objectif : 18) | `results/avant.json` et `results/apres.json` | [ ] |
| A2 | Les mauvaises configurations critiques de l'environnement de test sont corrigées | Matrice de risques + résultats après | [ ] |
| A3 | Les tentatives d'accès non autorisées échouent | Scripts `tests/` + journal d'audit Oracle | [ ] |
| A4 | Les améliorations sont démontrées par des tests répétables | Même résultat sur 3 exécutions consécutives | [ ] |

## 3. Contraintes imposées

| Contrainte | Application dans mon projet |
|---|---|
| Aucun mot de passe en dur | Variables d'environnement via `.env` ; saisie masquée dans SQL*Plus/SQLcl |
| Aucun identifiant dans Git | `.env` dans `.gitignore`, `.env.example` avec valeurs fictives |
| Données de test uniquement | Schéma bancaire fictif (Atlas Banque) |
| Moindre privilège | Compte d'audit en lecture seule, jamais `SYS` |
| Journalisation des opérations importantes | Audit unifié Oracle + journaux des scripts |
| Respect des licences | Oracle Free Use Terms, Apache-2.0 pour l'image `gvenzl` |
| Indicateurs définis avant les tests | `docs/indicateurs.md` (jour 1) |
| Preuves vérifiables | Logs, captures, JSON dans `results/` et `docs/evidence/` |
| Usage de l'IA | Autorisé, mais je dois comprendre, tester et expliquer chaque script ; le citer dans les références |
| Les journaux de bord et décisions sont conservés | `docs/journal.md` |

## 4. Critères de réussite globaux (sujet, section 9)

- [ ] Problème métier compris et expliqué
- [ ] Architecture cohérente et justifiée
- [ ] Solution fonctionnelle
- [ ] Fonctionnalités démontrées
- [ ] Tests reproductibles et documentés
- [ ] Résultats concrets et mesurables
- [ ] Incidents, difficultés et limites analysés
- [ ] Tous les livrables remis
- [ ] Dépôt organisé, installation et usage documentés
- [ ] Je peux défendre chaque choix technique seul devant le jury

## Points à ne pas oublier (issus de checklist_finale.md)
- [ ] Rapport et présentation rédigés en anglais professionnel
- [ ] Compte d'audit sans le rôle DBA ; comptes de démonstration : BANK_APP, BANK_MANAGER, TEST_DBA, OLD_EMPLOYEE
