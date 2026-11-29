# Bonus A/B : deux modèles en production (membre 1, avec le membre 2)

L'API sert deux modèles en même temps : 80 % des requêtes vont au modèle v1, 20 % au modèle v2.
On compare ensuite leurs résultats et leurs latences sur du vrai trafic, sans rien redéployer.

| Variante | Modèle | ROC-AUC (jeu de test) | Taille | Latence (1 000 clients) | Trafic |
|---|---|---|---|---|---|
| **A** | `model-1.0.0.joblib`, régression logistique | 0,841 | 2,5 Ko | ≈ 16 ms | **80 %** |
| **B** | `model-2.0.0.joblib`, Random Forest | 0,840 | 4,2 Mo | ≈ 89 ms | **20 %** |

## Comment ça marche

- Les deux fichiers sont déjà dans l'image Docker de l'API (`/app/models/`).
- Azure Container Apps passe en mode **plusieurs révisions** : la révision A charge le modèle 1.0.0, la
  révision B (suffixe `modelb`) charge le modèle 2.0.0 grâce aux variables `MODEL_PATH` et `MODEL_VERSION`.
- L'entrée HTTP de l'application répartit le trafic : 80 % vers A, 20 % vers B.
- Chaque réponse de `POST /predict` contient `model_version`, et les métriques envoyées à Application
  Insights portent la dimension `model_version` : on sait toujours quel modèle a répondu.

## Lancer le test

Dans le Cloud Shell d'Azure (rôle Contributor sur `rg-churn` suffisant), à la racine du dépôt :

```bash
source infra/pipeline/env.sh
bash infra/api/ab_test.sh start   # crée la révision B, répartit 80/20
bash infra/api/ab_test.sh check   # 100 appels à /predict : nombre de réponses par modèle
bash infra/api/ab_test.sh stop    # 100 % sur A, retour à une seule révision
```

Exemple de sortie attendue pour `check` (la répartition exacte varie un peu, c'est aléatoire) :

```text
   modèle 1.0.0    :  81 réponses (81 %)
   modèle 2.0.0    :  19 réponses (19 %)
```

**Avant un nouveau déploiement automatique, lancer `stop`** : en mode « plusieurs révisions », une
nouvelle révision créée par GitHub Actions ne reçoit pas de trafic.

## Preuves à garder

1. La sortie de `ab_test.sh start` (tableau du trafic 80/20) : `docs/captures/14-ab-trafic.txt`.
2. La sortie de `ab_test.sh check` : `docs/captures/15-ab-repartition.txt`.
3. La requête [`docs/kql/bonus-latence-ab.kql`](kql/bonus-latence-ab.kql) dans Application Insights :
   latence moyenne et nombre d'appels par version, capture `docs/captures/16-ab-kql.png`.

## Ce qu'on en conclut (à dire en soutenance)

Les deux modèles ont la même qualité (ROC-AUC 0,841 contre 0,840). La Random Forest est environ 5 fois plus
lente et 1 700 fois plus lourde. Le test A/B confirme en production le choix de la régression logistique
comme modèle principal : à qualité égale, elle coûte moins cher en calcul et elle est explicable.
