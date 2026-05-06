#!/usr/bin/env bash
# validate-e2e-maestro.sh
# Validator pour des flows E2E Maestro.
#
# Philosophie : les tests Maestro reels demandent un device/emulateur, donc
# ils ne tournent PAS dans la validation par defaut. Ce validator se limite a :
#   - verifier la presence de flows (.maestro/ ou *.maestro.yaml)
#   - valider la syntaxe YAML si possible (yamllint/python)
#   - si le binaire 'maestro' est present ET MAESTRO_RUN=1, lancer maestro test
#
# Contrat :
#   - exit 0 si OK ou si rien a valider (skip propre)
#   - exit != 0 si un check echoue
#   - accepte --quick (saute meme l'execution maestro si activee)

set -euo pipefail

QUICK=0
[[ "${1:-}" == "--quick" ]] && QUICK=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

# Collecte des flows.
FLOWS=()
if [[ -d ".maestro" ]]; then
  while IFS= read -r -d '' f; do FLOWS+=("$f"); done \
    < <(find .maestro -type f \( -name "*.yaml" -o -name "*.yml" \) -print0)
fi
while IFS= read -r -d '' f; do FLOWS+=("$f"); done \
  < <(find . -maxdepth 2 -type f -name "*.maestro.yaml" -print0 2>/dev/null || true)

if [[ "${#FLOWS[@]}" -eq 0 ]]; then
  echo "[e2e-maestro] (skip) aucun flow Maestro detecte (.maestro/ ou *.maestro.yaml)."
  exit 0
fi

echo "[e2e-maestro] ${#FLOWS[@]} flow(s) detecte(s)."

FAIL=0
run_step() {
  local label="$1"; shift
  echo "[e2e-maestro] > $*"
  if ! "$@"; then
    echo "[e2e-maestro] ECHEC : ${label}"
    FAIL=1
  fi
}

# Validation syntaxe YAML : yamllint prioritaire, sinon python.
if command -v yamllint >/dev/null 2>&1; then
  run_step "yamllint" yamllint -d "{extends: relaxed, rules: {line-length: disable}}" "${FLOWS[@]}"
elif command -v python3 >/dev/null 2>&1; then
  echo "[e2e-maestro] > python3 yaml.safe_load (x${#FLOWS[@]})"
  for f in "${FLOWS[@]}"; do
    if ! python3 -c "import sys,yaml; yaml.safe_load(open(sys.argv[1], 'r', encoding='utf-8'))" "$f"; then
      echo "[e2e-maestro] ECHEC parse YAML : $f"
      FAIL=1
    fi
  done
else
  echo "[e2e-maestro] (skip) ni yamllint ni python3 disponibles pour la validation YAML."
fi

# Execution reelle de maestro : opt-in explicite.
if [[ "${QUICK}" = "1" ]]; then
  echo "[e2e-maestro] (skip run, --quick)"
elif [[ "${MAESTRO_RUN:-0}" != "1" ]]; then
  echo "[e2e-maestro] (skip run) MAESTRO_RUN != 1 — execution des flows non demandee."
elif ! command -v maestro >/dev/null 2>&1; then
  echo "[e2e-maestro] (skip run) binaire 'maestro' indisponible."
else
  for f in "${FLOWS[@]}"; do
    run_step "maestro test ${f}" maestro test "$f"
  done
fi

exit "${FAIL}"
