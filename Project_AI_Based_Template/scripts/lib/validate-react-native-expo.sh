#!/usr/bin/env bash
# validate-react-native-expo.sh
# Validator pour une app React Native / Expo a la RACINE du repo.
#
# Contrat :
#   - exit 0 si OK ou si rien a valider (skip propre)
#   - exit != 0 si un check echoue
#   - accepte --quick (saute les tests)

set -euo pipefail

QUICK=0
[[ "${1:-}" == "--quick" ]] && QUICK=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

if [[ ! -f "package.json" ]]; then
  echo "[react-native-expo] (skip) pas de package.json a la racine."
  exit 0
fi

# Detecte expo ou react-native dans package.json.
if ! grep -qE "\"(expo|react-native)\"" package.json 2>/dev/null; then
  echo "[react-native-expo] (skip) ni expo ni react-native dans package.json."
  exit 0
fi

INSTALL_CMD="npm install"
if [[ -f "package-lock.json" ]]; then
  INSTALL_CMD="npm ci"
elif [[ -f "yarn.lock" ]]; then
  INSTALL_CMD="yarn install --frozen-lockfile"
elif [[ -f "pnpm-lock.yaml" ]]; then
  INSTALL_CMD="pnpm install --frozen-lockfile"
fi

FAIL=0
run_step() {
  local label="$1"; shift
  echo "[react-native-expo] > $*"
  if ! "$@"; then
    echo "[react-native-expo] ECHEC : ${label}"
    FAIL=1
  fi
}

if [[ ! -d "node_modules" ]]; then
  echo "[react-native-expo] install (${INSTALL_CMD})"
  # shellcheck disable=SC2086
  if ! ${INSTALL_CMD}; then
    echo "[react-native-expo] ECHEC : install"
    exit 1
  fi
fi

# Typecheck (tsc) si tsconfig present.
if [[ -f "tsconfig.json" ]] && npm run | grep -qE "^  typecheck$"; then
  run_step "typecheck" npm run typecheck --silent
else
  echo "[react-native-expo] (skip) typecheck indisponible."
fi

# Lint.
if npm run | grep -qE "^  lint$"; then
  run_step "lint" npm run lint --silent
else
  echo "[react-native-expo] (skip) pas de script 'lint'."
fi

# Expo doctor (informatif, n'echoue pas la validation si absent).
if command -v npx >/dev/null 2>&1 && grep -q "\"expo\"" package.json 2>/dev/null; then
  echo "[react-native-expo] > npx expo-doctor (informatif)"
  npx --yes expo-doctor || echo "[react-native-expo] (warn) expo-doctor a signale des points, non bloquant"
fi

if [[ "${QUICK}" = "1" ]]; then
  echo "[react-native-expo] (skip tests, --quick)"
else
  if npm run | grep -qE "^  test$"; then
    run_step "test" npm test --silent -- --watchAll=false || true
    # Certains setups RN exigent --watchAll=false ; si la commande custom gere deja, le '|| true' ci-dessus
    # serait un faux ami. On relance donc proprement :
    run_step "test" npm test --silent
  else
    echo "[react-native-expo] (skip) pas de script 'test'."
  fi
fi

exit "${FAIL}"
