# Rapport de coûts

Abonnement **Azure for Students** (facturé en euros), région **France Central**, tout le projet dans le groupe
**`rg-churn`**, étiqueté `projet=dscc` et `equipe=churn`. Budget, scripts et choix d'architecture : membre 2 ;
relevé du 30/11 et mise en forme : membre 1.

## 1. Budget et choix qui limitent les coûts

| Élément | Valeur |
|---|---|
| Budget `budget-churn` | **23 € par mois** (≈ 25 $), portée abonnement, créé le 24/11 par [`infra/budget.sh`](../infra/budget.sh) |
| Alertes e-mail | réel > **20 %** (ajoutée le 30/11 par le membre 2), > 50 %, > 80 %, > 100 % ; prévu > 100 % (le sujet demande 20, 50 et 80 %) |
| Container Apps (API) | Consommation, 0,25 vCPU / 0,5 Gi, **0 réplica au repos** |
| Functions | Flex Consumption (facturé à l'exécution) |
| Cosmos DB | **Free Tier** (1 000 RU/s et 25 Go gratuits) |
| Log Analytics / App Insights | rétention 30 j, **plafond 0,1 Go/jour** (sujet : 0,2 maximum) |
| Image Docker | GHCR (gratuit), pas d'Azure Container Registry |

## 2. Estimation initiale (24/11)

Moins de **1 €** pour le projet : tous les services sont à la consommation et restent dans les octrois gratuits
mensuels pour quelques dizaines de fichiers de démo. Risque identifié : Cosmos DB à 400 RU/s sans Free Tier
(≈ 0,70 € par jour).

## 3. Coût réel (Cost Management, groupe `rg-churn`)

| Relevé | Période | Coût cumulé | Détail |
|---|---|---|---|
| 24/11/2026 | 01/11 → 24/11 | 0,00 € | coûts pas encore remontés (8 à 24 h de retard) |
| **30/11/2026 (J7)** | 01/11 → 30/11 | **0,08 €** | Azure Monitor 0,05 € ; Container Apps 0,03 € ; Storage et bande passante < 0,01 € ; Cosmos DB, Functions, Event Grid, Log Analytics : 0,00 € |
| **04/12/2026 (J11, relevé final avant suppression)** | 24/11 → 03/12 | **0,37 €** | novembre 0,08 € + décembre 0,29 € (Azure Monitor 0,28 € : les deux règles d'alerte `alert-echec-worker` et `alert-fichier-rejete`, 0,14 € chacune ; stockage 0,01 € ; Container Apps, Functions, Cosmos DB : 0,00 €) |
| Suppression | début → fin | *à relever* | relevé final fait par [`infra/teardown.sh`](../infra/teardown.sh) |

Captures : [`captures/19-couts-reels-30-11.png`](captures/19-couts-reels-30-11.png) (novembre 2026) et
[`captures/20-couts-reels-04-12.png`](captures/20-couts-reels-04-12.png) (décembre 2026, relevé du 04/12), Cost Analysis,
étendue `rg-churn`.

**Pourquoi le 04/12 et pas J15 (≈ 08/12)** : la soutenance a été remplacée par une vidéo remise le 04/12, et le
sujet impose de supprimer les ressources dans les 48 h qui suivent. Le dernier relevé utile est donc celui du 04/12 ;
après la suppression, il n'y a plus de coût à mesurer. Relevé en ligne de commande : [`infra/cost_report.sh`](../infra/cost_report.sh)
(un membre avec le seul rôle Contributor doit interroger l'étendue du groupe, pas celle de l'abonnement).

**Étiquettes** : seuls le groupe et 3 ressources portaient `projet=dscc` (l'API, l'environnement Container Apps
et l'identité GitHub). Le 30/11, les autres ressources (stockage, Cosmos DB, Function App, supervision, alertes) ont
été étiquetées `projet=dscc` et `equipe=churn`. Cost Management n'applique pas une étiquette aux coûts passés :
le filtre sur l'étiquette n'est complet qu'à partir du 30/11, d'où la capture du 30/11 par groupe de ressources.

## 4. Écart entre estimation et réel

Réel **0,37 €** au 04/12 pour une estimation **< 1 €** : écart favorable, budget utilisé à **1,6 %**.
- **Règles d'alerte sur journaux (0,28 € en 3 jours de décembre)** : c'est l'écart principal, non prévu dans
  l'estimation. Chaque règle évaluée toutes les 5 minutes coûte environ 0,05 € par jour ; Cost Management prévoyait
  1,36 € pour décembre si elles restaient actives. Leçon retenue : préférer une évaluation toutes les 15 minutes,
  comme le conseille le sujet, ou une alerte de métrique.
- **Azure Monitor en novembre (0,05 €)** : les mêmes règles d'alerte ; l'ingestion de journaux reste sous le
  plafond (Log Analytics : 0,00 €).
- **Container Apps (0,03 €)** : appels de démonstration et du bonus A/B (plusieurs centaines de `/predict`), avec
  deux modèles chargés ; l'API redescend à 0 réplica entre les tests.
- **Cosmos DB 0 €** : le Free Tier est bien actif (le risque identifié ne s'est pas produit).

## 5. Suppression (après la soutenance, sous 48 h)

`bash infra/teardown.sh` : relevé final, purge de Log Analytics, `az group delete -n rg-churn`, vérification
qu'aucune ressource `projet=dscc` ne subsiste. Puis supprimer les variables GitHub `AZURE_*`.

| Preuve | Commande | Résultat |
|---|---|---|
| Groupe supprimé | `az group exists -n rg-churn` | *à capturer* (`false`) |
| Aucun groupe résiduel | `az group list -o table` (pas de `DefaultResourceGroup-*`) | *à capturer* |
