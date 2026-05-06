#!/usr/bin/env bash
# validate-python-fastapi.sh
# Validator pour un backend Python/FastAPI a la RACINE du repo.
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

# Skip propre si aucun manifeste Python detecte.
if [[ ! -f "pyproject.toml" ]] && [[ ! -f "requirements.txt" ]]; then
  echo "[python-fastapi] (skip) ni pyproject.toml ni requirements.txt."
  exit 0
fi

# Verifie qu'il s'agit bien d'un projet FastAPI (heuristique).
FOUND_FASTAPI=0
grep -qi "fastapi" pyproject.toml 2>/dev/null && FOUND_FASTAPI=1
grep -qi "fastapi" requirements.txt 2>/dev/null && FOUND_FASTAPI=1
if [[ "${FOUND_FASTAPI}" = "0" ]]; then
  echo "[python-fastapi] (skip) 'fastapi' introuvable dans les manifestes."
  exit 0
fi

# Choix de l'executable Python.
PY=""
if command -v python3 >/dev/null 2>&1; then
  PY="python3"
elif command -v python >/dev/null 2>&1; then
  PY="python"
else
  echo "[python-fastapi] ECHEC : python introuvable."
  exit 1
fi

FAIL=0
run_step() {
  local label="$1"; shift
  echo "[python-fastapi] > $*"
  if ! "$@"; then
    echo "[python-fastapi] ECHEC : ${label}"
    FAIL=1
  fi
}

has_module() {
  "${PY}" -c "import importlib,sys; sys.exit(0 if importlib.util.find_spec('$1') else 1)" 2>/dev/null
}

# Lint : ruff prioritaire, sinon flake8.
if has_module ruff; then
  run_step "ruff" "${PY}" -m ruff check .
elif command -v ruff >/dev/null 2>&1; then
  run_step "ruff" ruff check .
elif has_module flake8; then
  run_step "flake8" "${PY}" -m flake8 .
else
  echo "[python-fastapi] (skip) ni ruff ni flake8 installe."
fi

# Format check : black si dispo (non bloquant en mode --check).
if has_module black; then
  run_step "black --check" "${PY}" -m black --check .
else
  echo "[python-fastapi] (skip) black absent."
fi

# Typecheck : mypy si dispo.
if has_module mypy; then
  run_step "mypy" "${PY}" -m mypy .
else
  echo "[python-fastapi] (skip) mypy absent."
fi

# Tests : pytest sauf --quick.
if [[ "${QUICK}" = "1" ]]; then
  echo "[python-fastapi] (skip tests, --quick)"
else
  if has_module pytest; then
    run_step "pytest" "${PY}" -m pytest -q
  else
    echo "[python-fastapi] (skip) pytest absent."
  fi
fi

exit "${FAIL}"
