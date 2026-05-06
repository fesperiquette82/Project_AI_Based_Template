#!/usr/bin/env bash
# validate-node-ts.sh
# Validator pour une stack Node.js + TypeScript a la RACINE du repo.
# N'execute RIEN dans examples/ (opt-in futur via VALIDATE_EXAMPLES=1, non gere ici).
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

# Skip propre : pas de package.json a la racine = pas de stack node-ts active.
if [[ ! -f "package.json" ]]; then
  echo "[node-ts] (skip) pas de package.json a la racine."
  exit 0
fi

# Skip propre : package.json present mais pas de TypeScript declare.
if ! grep -q "typescript" package.json 2>/dev/null; then
  echo "[node-ts] (skip) package.json sans TypeScript."
  exit 0
fi

# Choix install : lockfile => npm ci, sinon npm install (idem plus tard pour examples).
INSTALL_CMD="npm install"
if [[ -f "package-lock.json" ]]; then
  INSTALL_CMD="npm ci"
fi

FAIL=0
run_step() {
  local label="$1"; shift
  echo "[node-ts] > $*"
  if ! "$@"; then
    echo "[node-ts] ECHEC : ${label}"
    FAIL=1
  fi
}

# Install (silencieux si deja fait, mais necessaire en CI froide).
if [[ ! -d "node_modules" ]]; then
  echo "[node-ts] install (${INSTALL_CMD})"
  # shellcheck disable=SC2086
  if ! ${INSTALL_CMD}; then
    echo "[node-ts] ECHEC : install"
    exit 1
  fi
fi

# Typecheck si script present.
if npm run | grep -qE "^  typecheck$"; then
  run_step "typecheck" npm run typecheck --silent
else
  echo "[node-ts] (skip) pas de script 'typecheck'."
fi

# Lint si script present.
if npm run | grep -qE "^  lint$"; then
  run_step "lint" npm run lint --silent
else
  echo "[node-ts] (skip) pas de script 'lint'."
fi

# Tests (sauf --quick).
if [[ "${QUICK}" = "1" ]]; then
  echo "[node-ts] (skip tests, --quick)"
else
  if npm run | grep -qE "^  test$"; then
    run_step "test" npm test --silent
  else
    echo "[node-ts] (skip) pas de script 'test'."
  fi
fi

exit "${FAIL}"
