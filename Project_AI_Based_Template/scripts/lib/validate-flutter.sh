#!/usr/bin/env bash
# validate-flutter.sh
# Validator pour une app Flutter a la RACINE du repo.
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

if [[ ! -f "pubspec.yaml" ]]; then
  echo "[flutter] (skip) pas de pubspec.yaml."
  exit 0
fi

if ! command -v flutter >/dev/null 2>&1; then
  echo "[flutter] (skip) binaire 'flutter' indisponible dans PATH."
  exit 0
fi

FAIL=0
run_step() {
  local label="$1"; shift
  echo "[flutter] > $*"
  if ! "$@"; then
    echo "[flutter] ECHEC : ${label}"
    FAIL=1
  fi
}

# Recupere les deps (equivalent install).
run_step "pub get" flutter pub get

# Format check.
run_step "format --set-exit-if-changed" dart format --output=none --set-exit-if-changed .

# Analyze (lint + typecheck Dart).
run_step "analyze" flutter analyze

# Tests.
if [[ "${QUICK}" = "1" ]]; then
  echo "[flutter] (skip tests, --quick)"
else
  if [[ -d "test" ]]; then
    run_step "test" flutter test
  else
    echo "[flutter] (skip) pas de dossier test/."
  fi
fi

exit "${FAIL}"
