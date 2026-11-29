# Bonus A/B : deux modèles en production (membre 1, avec le membre 2)

L'API sert deux modèles en même temps : 80 % des requêtes vont au modèle v1, 20 % au modèle v2.
On compare ensuite leurs résultats et leurs latences sur du vrai trafic, sans rien redéployer.

| Variante | Modèle | ROC-AUC (jeu de test) | Taille | Latence (1 000 clients) | Trafic |
|---|---|---|---|---|---|
| **A** | `model-1.0.0.joblib`, régression logistique | 0,841 | 2,5 Ko | ≈ 16 ms | **80 %** |
| **B** | `model-2.0.0.joblib`, Random Forest | 0,840 | 4,2 Mo | ≈ 89 ms | **20 %** |

## Comment ça marche

- Les deux fichiers sont déjà dans l'image Docker de l'API (`/app/models/`).
- L'environnement Container Apps du projet est de type **express** : il n'accepte qu'une seule révision
  active, donc pas de partage du trafic entre deux révisions (erreur `ExpressMultiRevisionModeNotSupported`,
  constatée le 29/11/2026).
- Le partage se fait donc **dans l'API** (version 0.4.0) : avec `AB_MODEL_PATH` et `AB_WEIGHT=0.2`, elle charge
  aussi le modèle B et, pour chaque requête, tire au sort : 20 % des lots sont prédits par le modèle B.
- Chaque réponse de `POST /predict` contient `model_version`, `GET /version` affiche `ab_model_version` et
  `ab_weight`, et les métriques envoyées à Application Insights portent la dimension `model_version`.
- Sans ces variables, l'API se comporte exactement comme avant (un seul modèle).

## Lancer le test

Dans le Cloud Shell d'Azure (rôle Contributor sur `rg-churn` suffisant), à la racine du dépôt, une fois
l'image de l'API 0.4.0 déployée :

```bash
source infra/pipeline/env.sh
bash infra/api/ab_test.sh start   # active l'A/B : 20 % des requêtes sur le modèle B
bash infra/api/ab_test.sh check   # 100 appels à /predict : nombre de réponses par modèle
bash infra/api/ab_test.sh stop    # désactive l'A/B : 100 % sur le modèle A
```

Exemple de sortie attendue pour `check` (la répartition exacte varie un peu, c'est aléatoire) :

```text
   modèle 1.0.0    :  81 réponses (81 %)
   modèle 2.0.0    :  19 réponses (19 %)
```

Les variables restent en place lors des déploiements automatiques (seule l'image change) : penser à
lancer `stop` après la démonstration.

## Preuves à garder

1. La sortie de `ab_test.sh start` (`/version` avec `ab_weight`) : `docs/captures/14-ab-activation.txt`.
2. La sortie de `ab_test.sh check` : `docs/captures/15-ab-repartition.txt`.
3. La requête [`docs/kql/bonus-latence-ab.kql`](kql/bonus-latence-ab.kql) dans Application Insights :
   latence moyenne et nombre d'appels par version, capture `docs/captures/16-ab-kql.png`.

## Ce qu'on en conclut (à dire en soutenance)

Mesuré en production le 29/11/2026 (captures 15 et 16) : 237 appels au modèle 1.0.0 (77,7 %) et 68 au
modèle 2.0.0 (22,3 %) pour une cible de 80/20 ; latence moyenne du modèle 9,6 ms (1.0.0) contre 29 ms (2.0.0).

Les deux modèles ont la même qualité (ROC-AUC 0,841 contre 0,840). La Random Forest est environ 5 fois plus
lente et 1 700 fois plus lourde. Le test A/B confirme en production le choix de la régression logistique
comme modèle principal : à qualité égale, elle coûte moins cher en calcul et elle est explicable.
