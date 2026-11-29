#!/usr/bin/env bash
# =============================================================================
# Bonus A/B (membre 1, avec le membre 2) : deux modèles servis en même temps par l'API.
#
#   A = model-1.0.0 (régression logistique)  -> 80 % du trafic
#   B = model-2.0.0 (Random Forest)          -> 20 % du trafic
#
# Les deux modèles sont déjà dans l'image Docker (/app/models/) : on crée seulement une
# deuxième RÉVISION Container Apps qui charge l'autre fichier, puis on répartit le trafic.
# Chaque réponse de /predict indique « model_version » : on compte les réponses pour
# prouver la répartition, et Application Insights compare les latences (docs/kql/bonus-latence-ab.kql).
#
# Usage (Cloud Shell, rôle Contributor sur le groupe de ressources suffit) :
#   source infra/pipeline/env.sh
#   bash infra/api/ab_test.sh start     # crée la révision B et répartit 80/20
#   bash infra/api/ab_test.sh check     # 100 appels à /predict, compte les versions servies
#   bash infra/api/ab_test.sh stop      # 100 % sur A, retour au mode « une seule révision »
#
# Important : tant que l'A/B est actif (mode multiple), un déploiement automatique crée une
# nouvelle révision SANS trafic. Lancer « stop » avant de redéployer.
# =============================================================================
set -euo pipefail
RG="${RG:-rg-churn}"
APP="${API_APP:-api-churn}"
SUFFIX_B="${SUFFIX_B:-modelb}"
WEIGHT_A="${WEIGHT_A:-80}"
WEIGHT_B=$((100 - WEIGHT_A))
SAMPLE="$(dirname "$0")/../../api/dev/sample_request.json"
REV_B="$APP--$SUFFIX_B"

url() { echo "https://$(az containerapp show -g "$RG" -n "$APP" --query properties.configuration.ingress.fqdn -o tsv)"; }

# Révision A = la révision active la plus récente, autre que B
revision_a() {
  az containerapp revision list -g "$RG" -n "$APP" \
    --query "sort_by([?properties.active && name!='$REV_B'], &properties.createdTime)[-1].name" -o tsv
}

start() {
  local rev_a
  rev_a=$(revision_a)
  [[ -n "$rev_a" ]] || { echo "Aucune révision active trouvée pour $APP"; exit 1; }
  echo "== Révision A (modèle 1.0.0) : $rev_a"

  echo "== Mode « plusieurs révisions »"
  az containerapp revision set-mode -g "$RG" -n "$APP" --mode multiple -o none

  if az containerapp revision show -g "$RG" -n "$APP" --revision "$REV_B" -o none 2>/dev/null; then
    echo "== Révision B déjà présente : $REV_B (réactivée)"
    az containerapp revision activate -g "$RG" -n "$APP" --revision "$REV_B" -o none || true
  else
    echo "== Création de la révision B (modèle 2.0.0) : $REV_B"
    az containerapp update -g "$RG" -n "$APP" --revision-suffix "$SUFFIX_B" \
      --set-env-vars MODEL_PATH=/app/models/model-2.0.0.joblib MODEL_VERSION=2.0.0 -o none
  fi

  echo "== Répartition du trafic : A=$WEIGHT_A % / B=$WEIGHT_B %"
  az containerapp ingress traffic set -g "$RG" -n "$APP" \
    --revision-weight "$rev_a=$WEIGHT_A" "$REV_B=$WEIGHT_B" -o none

  az containerapp ingress traffic show -g "$RG" -n "$APP" -o table
  echo "OK. Lancer maintenant : bash infra/api/ab_test.sh check"
}

check() {
  local u n="${N:-100}"
  u=$(url)
  echo "== $n appels à $u/predict"
  # Réveil des deux révisions (elles peuvent être à 0 réplica)
  curl -s -o /dev/null --max-time 60 "$u/health" || true
  for _ in $(seq 1 "$n"); do
    curl -s --max-time 30 -X POST "$u/predict" -H 'Content-Type: application/json' -d @"$SAMPLE" \
      | python3 -c 'import json,sys; print(json.load(sys.stdin).get("model_version","erreur"))' 2>/dev/null \
      || echo "erreur"
  done | sort | uniq -c | awk -v n="$n" '{printf "   modèle %-8s : %3d réponses (%.0f %%)\n", $2, $1, 100*$1/n}'
  echo "Attendu : environ $WEIGHT_A % pour 1.0.0 et $WEIGHT_B % pour 2.0.0."
  echo "Latences comparées : docs/kql/bonus-latence-ab.kql dans Application Insights (après quelques minutes)."
}

stop() {
  local rev_a
  rev_a=$(revision_a)
  echo "== 100 % du trafic sur $rev_a"
  az containerapp ingress traffic set -g "$RG" -n "$APP" --revision-weight "$rev_a=100" -o none
  az containerapp revision deactivate -g "$RG" -n "$APP" --revision "$REV_B" -o none 2>/dev/null || true
  echo "== Retour au mode « une seule révision »"
  az containerapp revision set-mode -g "$RG" -n "$APP" --mode single -o none
  az containerapp ingress traffic show -g "$RG" -n "$APP" -o table
}

case "${1:-}" in
  start) start ;;
  check) check ;;
  stop) stop ;;
  *) echo "Usage : bash infra/api/ab_test.sh {start|check|stop}"; exit 1 ;;
esac
