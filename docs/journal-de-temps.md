# Journal de temps

Une ligne par séance de travail. Total visé : environ 12 h par membre.

| Date | Membre | Tâche | Durée | Blocage |
|---|---|---|---|---|
| 2026-11-24 | Malek Khelil (membre 1) | Lancement : cahier des charges, création du dépôt GitHub, contrats d'interface, structure du projet | 1 h | Dépôt Azure for Students non encore choisi |
| 2026-11-24 | Malek Khelil (membre 1) | Modèle : préparation, entraînement LogReg (v1) et Random Forest (v2), évaluation, tests, fiche de soutenance | 1 h 15 | Versions de bibliothèques à aligner avec l'API (membre 2) |
| 2026-11-24 | Théo Benguigui (membre 2) | API FastAPI (schémas, endpoints, télémétrie), 31 tests, Dockerfile multi-étapes, paramètres Container Apps et CI, alignement des versions ML, schéma d'architecture et choix de région | 4 h | Dépôt `main` réécrit (rebase), versions ML changées en cours de route |
| 2026-11-24 | Théo Benguigui (membre 2) | Déploiement de l'API sur Container Apps (France Central), SHA du commit dans /version, budget 23 € avec alertes, scripts de relevé des coûts et de suppression finale, captures | 3 h | Coupures réseau vers Azure pendant le déploiement (script relancé), limite de débit de Cost Management (429) |
| 2026-11-27 | Théo Benguigui (membre 2) | Accès de l'équipe : rôle Contributor limité au groupe rg-churn pour les membres 1, 3 et 4 (aucun identifiant partagé), ID d'abonnement et de tenant transmis | 30 min | — |
| 2026-11-29 | Théo Benguigui (membre 2) | Étape du propriétaire : 00_owner.sh (Event Grid, rôles de données sur stchurnpipe), github-oidc.sh (identité id-github-churn, identifiants fédérés), variables GitHub, relecture et fusion de la PR #14, relecture des PR #15 et #17 | 2 h | Environnement GitHub « production » réservé à l'admin du dépôt (créé par le membre 1) |
| 2026-11-24 | Anass Abarkane (membre 4) | Tableau de bord (Chart.js, mode démo, thème sombre, mobile), workflows `ci.yml` et `deploy.yml` (OIDC), supervision (`monitoring.sh`, 5 alertes), requêtes KQL, scripts de preuves et de captures, script de la vidéo | 5 h | Création d'application Entra ID refusée aux comptes étudiants (OIDC par identité managée à la place) |
| 2026-11-29 | Anass Abarkane (membre 4) | Accès Azure, vérification et scénarios du pipeline, Application Insights branché sur la Function App, groupe d'actions et 5 alertes, alerte déclenchée, captures 02-03 et preuves texte ; correctifs : envoi forcé des métriques du worker, `preuves.sh` et capture mobile sous Windows | 3 h | Coupures réseau vers Azure (commandes relancées), Git Bash qui réécrit les chemins `/subscriptions/...` |

## Total par membre

| Membre | Total |
|---|---|
| Malek Khelil (membre 1) | 2 h 15 |
| Théo Benguigui (membre 2) | 9 h 30 |
| Membre 3 | |
| Anass Abarkane (membre 4) | 8 h |
