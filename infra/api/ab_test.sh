#!/usr/bin/env bash
# =============================================================================
# Bonus A/B (membre 1, avec le membre 2) : deux modèles servis en même temps par l'API.
#
#   A = model-1.0.0 (régression logistique)  -> 80 % des requêtes
#   B = model-2.0.0 (Random Forest)          -> 20 % des requêtes
#
# L'environnement Container Apps du projet (cae-churn) est de type « express » : il n'accepte
# qu'UNE seule révision active (erreur ExpressMultiRevisionModeNotSupported). Le partage du trafic
# se fait donc DANS l'API : elle charge les deux modèles et tire au sort pour chaque requête
# (variables AB_MODEL_PATH et AB_WEIGHT, API 0.4.0 ou plus récente). Chaque réponse de /predict
# indique « model_version », et Application Insights compare les latences (docs/kql/bonus-latence-ab.kql).
#
# Usage (Cloud Shell, rôle Contributor sur le groupe de ressources suffit) :
#   source infra/pipeline/env.sh
#   bash infra/api/ab_test.sh start     # active l'A/B (nouvelle révision, même image)
#   bash infra/api/ab_test.sh check     # 100 appels à /predict, compte les versions servies
#   bash infra/api/ab_test.sh stop      # désactive l'A/B (100 % sur le modèle A)
# Les variables restent en place lors des déploiements automatiques (seule l'image change).
# =============================================================================
set -euo pipefail
RG="${RG:-rg-churn}"
APP="${API_APP:-api-churn}"
AB_WEIGHT="${AB_WEIGHT:-0.2}"
MODEL_B="${MODEL_B:-/app/models/model-2.0.0.joblib}"
SAMPLE="$(dirname "$0")/../../api/dev/sample_request.json"

url() { echo "https://$(az containerapp show -g "$RG" -n "$APP" --query properties.configuration.ingress.fqdn -o tsv)"; }

wait_ready() {
  local u="$1" i
  for i in $(seq 1 30); do
    curl -fs --max-time 20 "$u/health" >/dev/null 2>&1 && return 0
    sleep 5
  done
  echo "L'API ne répond pas sur $u/health"; return 1
}

start() {
  echo "== Activation de l'A/B : $MODEL_B pour $AB_WEIGHT des requêtes"
  az containerapp update -g "$RG" -n "$APP" \
    --set-env-vars AB_MODEL_PATH="$MODEL_B" AB_WEIGHT="$AB_WEIGHT" -o none
  local u; u=$(url)
  wait_ready "$u"
  echo "== /version"
  curl -s "$u/version"; echo
  if ! curl -s "$u/version" | grep -q '"ab_weight"'; then
    echo "!! L'image déployée ne gère pas encore l'A/B (il faut l'API 0.4.0 ou plus) :"
    echo "   fusionner la pull request, attendre la CI puis le déploiement, et relancer « start »."
    exit 1
  fi
  echo "OK. Lancer maintenant : bash infra/api/ab_test.sh check"
}

check() {
  local u n="${N:-100}"
  u=$(url)
  wait_ready "$u"
  echo "== $n appels à $u/predict"
  for _ in $(seq 1 "$n"); do
    curl -s --max-time 30 -X POST "$u/predict" -H 'Content-Type: application/json' -d @"$SAMPLE" \
      | python3 -c 'import json,sys; print(json.load(sys.stdin).get("model_version","erreur"))' 2>/dev/null \
      || echo "erreur"
  done | sort | uniq -c | awk -v n="$n" '{printf "   modèle %-8s : %3d réponses (%.0f %%)\n", $2, $1, 100*$1/n}'
  echo "Attendu : environ $(awk -v w="$AB_WEIGHT" 'BEGIN{printf "%.0f", 100*(1-w)}') % pour 1.0.0 et $(awk -v w="$AB_WEIGHT" 'BEGIN{printf "%.0f", 100*w}') % pour 2.0.0."
  echo "Latences comparées : docs/kql/bonus-latence-ab.kql dans Application Insights (après quelques minutes)."
}

stop() {
  echo "== Désactivation de l'A/B"
  az containerapp update -g "$RG" -n "$APP" --remove-env-vars AB_MODEL_PATH AB_WEIGHT -o none
  local u; u=$(url)
  wait_ready "$u"
  curl -s "$u/version"; echo
}

case "${1:-}" in
  start) start ;;
  check) check ;;
  stop) stop ;;
  *) echo "Usage : bash infra/api/ab_test.sh {start|check|stop}"; exit 1 ;;
esac
