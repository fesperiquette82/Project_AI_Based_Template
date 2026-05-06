#!/usr/bin/env bash
# validate-nextjs.sh
# Validator pour une app Next.js a la RACINE du repo.
#
# Contrat :
#   - exit 0 si OK ou si rien a valider (skip propre)
#   - exit != 0 si un check echoue
#   - accepte --quick (saute les tests et le build)

set -euo pipefail

QUICK=0
[[ "${1:-}" == "--quick" ]] && QUICK=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

if [[ ! -f "package.json" ]]; then
  echo "[nextjs] (skip) pas de package.json a la racine."
  exit 0
fi

if ! grep -q "\"next\"" package.json 2>/dev/null; then
  echo "[nextjs] (skip) 'next' absent de package.json."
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
  echo "[nextjs] > $*"
  if ! "$@"; then
    echo "[nextjs] ECHEC : ${label}"
    FAIL=1
  fi
}

if [[ ! -d "node_modules" ]]; then
  echo "[nextjs] install (${INSTALL_CMD})"
  # shellcheck disable=SC2086
  if ! ${INSTALL_CMD}; then
    echo "[nextjs] ECHEC : install"
    exit 1
  fi
fi

# Typecheck.
if [[ -f "tsconfig.json" ]] && npm run | grep -qE "^  typecheck$"; then
  run_step "typecheck" npm run typecheck --silent
elif [[ -f "tsconfig.json" ]] && command -v npx >/dev/null 2>&1; then
  run_step "typecheck" npx --yes tsc --noEmit
else
  echo "[nextjs] (skip) typecheck indisponible."
fi

# Lint (next lint ou script custom).
if npm run | grep -qE "^  lint$"; then
  run_step "lint" npm run lint --silent
else
  echo "[nextjs] (skip) pas de script 'lint'."
fi

# Tests (sauf --quick).
if [[ "${QUICK}" = "1" ]]; then
  echo "[nextjs] (skip tests + build, --quick)"
else
  if npm run | grep -qE "^  test$"; then
    run_step "test" npm test --silent
  else
    echo "[nextjs] (skip) pas de script 'test'."
  fi

  # Build si script present.
  if npm run | grep -qE "^  build$"; then
    run_step "build" npm run build --silent
  else
    echo "[nextjs] (skip) pas de script 'build'."
  fi
fi

exit "${FAIL}"
