# Captures d'écran (membre 4)

Format PNG, nom `NN-sujet.png`. Masquer clés, chaînes de connexion, adresses e-mail et identifiants de souscription.

## Comment les produire (environ 20 min, une fois le pipeline déployé)

1. Remplir le système : `source infra/pipeline/env.sh`, puis `bash infra/pipeline/03_demo.sh valide` (3 fois),
   `bash infra/pipeline/03_demo.sh invalide` et `bash infra/declencher-alerte.sh`. Attendre 10 min.
2. Preuves texte (API, `/api/recent`, stockage, les 3 KQL, alertes) : `bash infra/preuves.sh`.
   Résultats dans [`preuves/`](preuves/), à relire puis commiter.
3. Tableau de bord, sous Windows (Edge suffit), avec l'URL de `preuves/dashboard-url.txt` :
   `.\docs\captures\capture-dashboard.ps1 -Url https://<site>/` produit 02 (et sa version sombre) et 03.
4. Captures du portail Azure et de GitHub (04 à 11) : `Win + Maj + S`, fenêtre du navigateur, zoom 100 %.
   Pour les KQL : *Application Insights > Journaux*, coller le fichier de `docs/kql/`, *Exécuter*, puis capturer
   la requête **et** son résultat.


| Fichier | Contenu | État |
|---|---|---|
| `01-dashboard-demo.png`, `-sombre`, `-mobile` | Tableau de bord en mode démo (données fictives) : bureau, thème sombre, téléphone | fait |
| `02-dashboard-live.png`, `-sombre` | Tableau de bord sur les vraies données (« En direct ») | fait (29/11) |
| `03-dashboard-mobile.png` | Tableau de bord sur téléphone (390 px) | fait (29/11) |
| `04-blob-input-output.png` | Conteneurs `input/`, `output/`, `rejected/` | fait (29/11) + `04a` (conteneurs) et `04b` (`rejected/`) |
| `05-cosmos-inferences.png` | Documents du conteneur `pipeline/inferences` | fait (29/11), document servi par le modèle 2.0.0 (A/B) |
| `06-appinsights-map.png` | Carte d'application (Functions → API → Cosmos) | fait (29/11) |
| `07-kql-1-inferences-heure.png` | Requête KQL 1 : nombre d'inférences par heure | fait (29/11) |
| `08-kql-2-fichiers-lents.png` | Requête KQL 2 : les 5 fichiers les plus lents | fait (29/11) |
| `09-kql-3-codes-http.png` | Requête KQL 3 : répartition des codes HTTP et des erreurs | fait (29/11) |
| `10-alertes.png` | Alerte `alert-fichier-rejete` déclenchée (`infra/declencher-alerte.sh`) + e-mail reçu | fait (29/11) : alerte déclenchée ; e-mail reçu à capturer par son destinataire |
| `11-github-actions.png` | Runs verts de `CI` et `Deploy` (résumé avec `/version` et le commit) | fait (29/11) + `11b` (liste des runs) |
| `12-api-curl-internet.txt` | API appelée depuis Internet : les 4 endpoints, erreurs 422, lot de 1 000 clients (membre 2) | fait |
| `13-api-0-replica.png` + `.txt` | API à 0 réplica au repos (portail + `az containerapp replica list`) (membre 2) | fait |
| `14-ab-activation.txt` | Bonus A/B : `ab_test.sh start` (`/version` avec `ab_weight`) (membre 1) | fait |
| `15-ab-repartition.txt` | Bonus A/B : `ab_test.sh check`, répartition sur 100 appels (membre 1) | fait |
| `16-ab-kql.png` | Bonus A/B : latence et part des appels par version dans Application Insights (membre 1) | fait |
| `17-ml-courbe-roc.png` | Modèle : courbes ROC de la régression logistique (AUC 0,841) et de la Random Forest (0,840) sur le jeu de test (membre 1, `python model/figures.py`) | fait |
| `18-ml-matrice-confusion.png` | Modèle retenu 1.0.0 : matrice de confusion au seuil 0,5 (293 départs détectés sur 374, 81 ratés) (membre 1) | fait |
| `19-couts-reels-30-11.png` | Cost Analysis du groupe `rg-churn` au 30/11 : 0,08 € cumulés, détail par service (rapport de coûts) | fait |
