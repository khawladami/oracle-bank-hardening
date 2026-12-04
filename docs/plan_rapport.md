# Plan du rapport technique (25 à 40 pages hors annexes, en anglais)

Les 16 sections sont imposées par le sujet. La colonne « Source » indique où trouver la matière.

| # | Section | Pages cibles | Source principale | Rédigé |
|---|---|---|---|---|
| 1 | Cover Page (institution, Master, cours, titre, auteur, professeur, année) | 1 | - | [ ] |
| 2 | Abstract and Keywords | 1 | écrit en dernier | [ ] |
| 3 | General Introduction (contexte, motivation, problématique, objectifs) | 2 | `client.md` | [ ] |
| 4 | Client Company Presentation | 2 | `client.md` | [ ] |
| 5 | Requirements Analysis and Project Specifications | 2 | `exigences.md`, baseline | [ ] |
| 6 | Technology Assessment and Justification (Oracle Free vs XE/SE, SQLcl vs SQL*Plus, Python, référentiels Oracle/CIS) | 3 | notes de choix | [ ] |
| 7 | System Design and Architecture (schémas : architecture, flux audit-risque-correction, comptes avant/après) | 4 | diagrammes | [ ] |
| 8 | Implementation Environment (Windows, Docker, image par digest, versions) | 2 | `journal.md` jours 1-2, README | [ ] |
| 9 | Solution Implementation (baseline, scripts d'audit, hardening : extraits seulement) | 6 | `audit/`, `hardening/` | [ ] |
| 10 | Practical Usage Examples (commandes, captures commentées) | 3 | `docs/evidence/` | [ ] |
| 11 | Testing and Validation (méthode, scénarios, critères A1 à A4) | 3 | `tests/` | [ ] |
| 12 | Performance and Reliability Evaluation (K1 à K10, tableaux, graphiques) | 3 | `results/`, `indicateurs.md` | [ ] |
| 13 | Challenges Encountered and Solutions | 2 | `journal.md` | [ ] |
| 14 | Discussion and Future Improvements (limites : Database Vault, TDE, etc.) | 2 | limites relevées | [ ] |
| 15 | General Conclusion | 1 | - | [ ] |
| 16 | References and Appendices (docs Oracle, CIS, `gvenzl`, usage de l'IA) | 2+ | - | [ ] |

Total visé : environ 30 à 35 pages.

## Règles de rédaction

- Anglais académique et professionnel.
- Chaque capture d'écran est commentée ; aucune capture sans explication.
- Les longs scripts restent dans Git ; le rapport n'en cite que les extraits utiles.
- Chaque affirmation de sécurité s'appuie sur une preuve (log, commande, tableau, graphique).
- Citer les ressources consultées, y compris l'usage d'outils d'IA.
