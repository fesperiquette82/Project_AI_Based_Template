#!/usr/bin/env bash
# ai-validate.sh
# Point d'entree unique de validation. Fonctionne en deux modes :
#   - profile-driven : lit .ai/project-profile.json
#   - auto-detect : si pas de profil, detecte les stacks presentes
#
# Usage :
#   ./scripts/ai-validate.sh            # validation complete
#   ./scripts/ai-validate.sh --quick    # sans tests (lint+typecheck seulement)
#   ./scripts/ai-validate.sh --stacks node-ts,python-fastapi   # override

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROFILE_FILE="${REPO_ROOT}/.ai/project-profile.json"

# shellcheck source=lib/read-profile.sh
source "${SCRIPT_DIR}/lib/read-profile.sh"

# ---------- parse args ----------
QUICK=0
STACKS_OVERRIDE=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --quick) QUICK=1; shift ;;
    --stacks) STACKS_OVERRIDE="$2"; shift 2 ;;
    *) echo "Argument inconnu : $1" >&2; exit 2 ;;
  esac
done

# ---------- resolve stacks ----------
STACKS=""
if [[ -n "${STACKS_OVERRIDE}" ]]; then
  STACKS="${STACKS_OVERRIDE//,/ }"
  echo "[ai-validate] Stacks (override) : ${STACKS}"
elif [[ -f "${PROFILE_FILE}" ]]; then
  STACKS="$(read_profile_stacks "${PROFILE_FILE}")"
  echo "[ai-validate] Mode profile-driven : ${STACKS}"
else
  STACKS="$(autodetect_stacks "${REPO_ROOT}")"
  echo "[ai-validate] Mode auto-detect : ${STACKS}"
fi

if [[ -z "${STACKS// /}" ]]; then
  echo "[ai-validate] Aucune stack detectee ni declaree."
  echo "[ai-validate] Cree .ai/project-profile.json ou ajoute une stack connue."
  exit 0
fi

# ---------- dispatch ----------
FAIL=0
for stack in ${STACKS}; do
  validator="${SCRIPT_DIR}/lib/validate-${stack}.sh"
  if [[ ! -f "${validator}" ]]; then
    echo "[ai-validate] (skip) pas de validator pour la stack '${stack}' : ${validator}"
    continue
  fi
  echo ""
  echo "========================================"
  echo "[ai-validate] Stack : ${stack}"
  echo "========================================"
  if ! bash "${validator}" $([ "${QUICK}" = "1" ] && echo "--quick"); then
    echo "[ai-validate] ECHEC sur la stack ${stack}"
    FAIL=1
  fi
done

# ---------- verify tests added (global) ----------
if [[ "${QUICK}" != "1" ]]; then
  echo ""
  echo "========================================"
  echo "[ai-validate] Verification tests ajoutes"
  echo "========================================"
  if command -v node >/dev/null 2>&1; then
    if ! node "${SCRIPT_DIR}/verify-tests-added.mjs"; then
      FAIL=1
    fi
  else
    echo "[ai-validate] (skip) node indisponible, verify-tests-added non execute"
  fi
fi

# ---------- summary ----------
echo ""
if [[ "${FAIL}" = "0" ]]; then
  echo "[ai-validate] OK"
  exit 0
else
  echo "[ai-validate] ECHEC — voir messages ci-dessus"
  exit 1
fi
