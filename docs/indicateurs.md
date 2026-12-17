# Indicateurs de mesure (définis avant les tests)

Le sujet exige de définir les indicateurs **avant** de tester. Les cibles ci-dessous sont des
propositions à ajuster avant l'audit initial (jour 6), puis à figer. Ne pas les modifier après
avoir vu les résultats.

| # | Indicateur | Formule / méthode de mesure | Cible après hardening | Source de la preuve |
|---|---|---|---|---|
| K1 | Taux de conformité global | contrôles conformes / contrôles évalués x 100 | au moins 90 % (100 % pour les contrôles critiques) | `results/avant.json`, `results/apres.json` |
| K2 | Taux de conformité par catégorie | idem, par catégorie (comptes, privilèges, authentification, audit, réseau, configuration) | pas de catégorie sous 80 % | JSON + tableau comparatif |
| K3 | Non-conformités critiques et élevées | nombre de constats classés Critique ou Élevé | 0 critique, 0 élevé non justifié | matrice de risques |
| K4 | Comptes avec privilèges excessifs | nombre de comptes avec rôle `DBA`, privilèges `ANY` ou `GRANT ANY` hors liste autorisée | 0 | contrôles SEC-04, SEC-05, SEC-06 |
| K5 | Tentatives d'accès non autorisées bloquées | tentatives refusées / tentatives lancées | 100 % | scripts `tests/` |
| K6 | Tentatives tracées dans l'audit | événements trouvés dans la piste d'audit / tentatives lancées | 100 % | requête sur la piste d'audit unifiée |
| K7 | Répétabilité | résultats identiques sur 3 exécutions consécutives | 3 sur 3 | `tests/` |
| K8 | Durée d'exécution de l'audit | secondes pour exécuter tous les contrôles | mesurée (pas de cible) | log du script Python |
| K9 | Réduction des opérations manuelles | nombre d'étapes manuelles avant / nombre de commandes scriptées après | mesurée | journal + README |
| K10 | Retour arrière | corrections dont le rollback fonctionne / corrections totales | 100 % | scripts de rollback testés |

## Échelle de risque (à reprendre dans la matrice)

- Impact : 1 (négligeable) à 5 (catastrophique).
- Probabilité : 1 (rare) à 5 (quasi certaine).
- Score = impact x probabilité. Niveaux : Faible (1 à 4), Moyen (5 à 9), Élevé (10 à 16), Critique (17 à 25).

