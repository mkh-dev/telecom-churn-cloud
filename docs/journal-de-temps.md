# Journal de temps

Une ligne par séance de travail. Total visé : environ 12 h par membre.

| Date | Membre | Tâche | Durée | Blocage |
|---|---|---|---|---|
| 2026-11-24 | Malek Khelil (membre 1) | Lancement : cahier des charges, création du dépôt GitHub, contrats d'interface, structure du projet | 1 h | Dépôt Azure for Students non encore choisi |
| 2026-11-24 | Malek Khelil (membre 1) | Modèle : préparation, entraînement LogReg (v1) et Random Forest (v2), évaluation, tests, fiche de soutenance | 1 h 15 | Versions de bibliothèques à aligner avec l'API (membre 2) |
| 2026-11-24 | Malek Khelil (membre 1) | Intégration de l'équipe : relecture et fusion des PR #7 à #13, schéma d'architecture, fins de ligne identiques Windows/Linux (.gitattributes), vérification du projet dans VS Code | 1 h 15 | PR #3 fermée après la réécriture de l'historique (rouverte en #6) |
| 2026-11-24 | Malek Khelil (membre 1) | Étude du sujet et des rôles des 4 membres, compréhension du modèle livré (dataset IBM Telco, préparation, ROC-AUC, rappel, seuil, choix LogReg contre Random Forest) | 1 h 15 | — |
| 2026-11-27 | Malek Khelil (membre 1) | Organisation de l'accès Azure de l'équipe avec le membre 2 (rôle Contributor sur rg-churn plutôt que partage d'identifiants), suivi de l'avancement des membres | 30 min | Le propriétaire de l'abonnement ne souhaitait pas partager ses identifiants |
| 2026-11-29 | Malek Khelil (membre 1) | Diagnostic de l'échec de Deploy (AADSTS700213, sujet OIDC au format immuable), première tentative d'A/B par révisions dans le Cloud Shell | 30 min | ExpressMultiRevisionModeNotSupported |
| 2026-11-29 | Malek Khelil (membre 1) | Bonus A/B dans l'API 0.4.0 (AB_MODEL_PATH, AB_WEIGHT, 3 tests), infra/api/ab_test.sh, correctif OIDC (format immuable des sujets GitHub, 2 identifiants fédérés), PR #15 | 1 h | Environnement Container Apps express : une seule révision active (ExpressMultiRevisionModeNotSupported), A/B déplacé dans l'API |
| 2026-11-29 | Malek Khelil (membre 1) | Deploy corrigé (sans --revision-suffix, nom d'hôte lu dans properties.defaultHostName, config.js du tableau de bord), environnement GitHub « production » limité à main, fusion des PR #16 à #18, PR #17 | 30 min | Tableau de bord en ligne cassé quelques minutes (adresse d'API vide) |
| 2026-11-29 | Malek Khelil (membre 1) | Bonus A/B lancé et mesuré (77,7 % / 22,3 %, 9,6 ms contre 29 ms), infra/monitoring.sh, captures 02 à 16, requêtes KQL 1 et bonus corrigées, relecture des PR #19 et #20 | 50 min | Métriques pipeline.* du worker Flex pas toujours exportées : KQL 1 basée sur les traces |
| 2026-11-30 | Malek Khelil (membre 1) | Relecture et fusion des PR #21 et #22 (métriques du worker, preuves texte), vérification du déploiement et de l'A/B en ligne | 20 min | — |
| 2026-12-03 | Malek Khelil (membre 1) | Préparation de la vidéo de présentation : diaporama de 21 slides (résultats, signification, conclusion et perspectives), script oral, parcours de démonstration dans VS Code, GitHub et Azure | 2 h | Soutenance en direct remplacée par une vidéo de 10 min |
| 2026-12-04 | Malek Khelil (membre 1) | Répétition et enregistrement de la vidéo, tests des trois parties (87 tests), relevé final des coûts (0,37 €) et rapport de coûts, préparation du rendu | 1 h 35 | — |
| 2026-11-24 | Théo Benguigui (membre 2) | API FastAPI (schémas, endpoints, télémétrie), 31 tests, Dockerfile multi-étapes, paramètres Container Apps et CI, alignement des versions ML, schéma d'architecture et choix de région | 4 h | Dépôt `main` réécrit (rebase), versions ML changées en cours de route |
| 2026-11-24 | Théo Benguigui (membre 2) | Déploiement de l'API sur Container Apps (France Central), SHA du commit dans /version, budget 23 € avec alertes, scripts de relevé des coûts et de suppression finale, captures | 3 h | Coupures réseau vers Azure pendant le déploiement (script relancé), limite de débit de Cost Management (429) |
| 2026-11-27 | Théo Benguigui (membre 2) | Accès de l'équipe : rôle Contributor limité au groupe rg-churn pour les membres 1, 3 et 4 (aucun identifiant partagé), ID d'abonnement et de tenant transmis | 30 min | — |
| 2026-11-29 | Théo Benguigui (membre 2) | Étape du propriétaire : 00_owner.sh (Event Grid, rôles de données sur stchurnpipe), github-oidc.sh (identité id-github-churn, identifiants fédérés), variables GitHub, relecture et fusion de la PR #14, relecture des PR #15 et #17 | 2 h | Environnement GitHub « production » réservé à l'admin du dépôt (créé par le membre 1) |
| 2026-11-24 | Abdou Mohamed Cherif (membre 3) | Pipeline : Function App (dispatcher, worker, recent), validation des fichiers, file + file poison, idempotence (nom_ETag, upsert Cosmos), métriques, 51 tests pytest, fausse API, scripts Azure (infra/pipeline), docs/pipeline.md ; PR #8 puis #10 (validation alignée sur le schéma de l'API, noms alignés sur l'équipe) | 1 h | Contrats figés différents du premier jet (format §2, partition /day) : code réaligné |
| 2026-11-28 | Abdou Mohamed Cherif (membre 3) | Déploiement sur Azure (rg-churn) : Cosmos DB Free Tier, stockage stchurnpipe, Function App func-churn (Flex), code publié, /api/recent vérifié ; script 00_owner.sh et PR #14 | 30 min | Rôle Contributor : enregistrement Event Grid et attributions de rôles refusés (AuthorizationFailed), confiés au propriétaire |
| 2026-11-29 | Abdou Mohamed Cherif (membre 3) | Scénarios de démo sur Azure (valide en 5 à 15 s, invalides, poison, API coupée + reprise sans doublon) ; réparation de l'API après l'incident d'ingress ; scénario « API coupée » sécurisé et PR #16 | 1 h 10 | Environnement Container Apps Express : ingress coupé puis rétabli → 404 persistant, restart et --revision-suffix refusés ; réparé par une nouvelle révision |
| 2026-11-24 | Anass Abarkane (membre 4) | Tableau de bord (Chart.js, mode démo, thème sombre, mobile), workflows `ci.yml` et `deploy.yml` (OIDC), supervision (`monitoring.sh`, 5 alertes), requêtes KQL, scripts de preuves et de captures, script de la vidéo | 5 h | Création d'application Entra ID refusée aux comptes étudiants (OIDC par identité managée à la place) |
| 2026-11-29 | Anass Abarkane (membre 4) | Accès Azure, vérification et scénarios du pipeline, Application Insights branché sur la Function App, groupe d'actions et 5 alertes, alerte déclenchée, preuves texte (docs/captures/preuves) ; correctifs : envoi forcé des métriques du worker, `preuves.sh` et capture mobile sous Windows | 3 h | Coupures réseau vers Azure (commandes relancées), Git Bash qui réécrit les chemins `/subscriptions/...` |

## Total par membre

| Membre | Total |
|---|---|
| Malek Khelil (membre 1) | 12 h |
| Théo Benguigui (membre 2) | 9 h 30 |
| Abdou Mohamed Cherif (membre 3) | 2 h 40 |
| Anass Abarkane (membre 4) | 8 h |
