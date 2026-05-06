#!/usr/bin/env bash
# read-profile.sh — helpers pour lire .ai/project-profile.json et detecter les stacks.
# Pas de dependance a jq (optionnelle) : fallback sed/grep si jq absent.

# Lit la cle "stacks" (tableau de strings) et renvoie une liste separee par espaces.
read_profile_stacks() {
  local file="$1"
  if [[ ! -f "${file}" ]]; then
    echo ""
    return 0
  fi

  if command -v jq >/dev/null 2>&1; then
    jq -r '.stacks[]' "${file}" 2>/dev/null | tr '\n' ' '
    return 0
  fi

  # Fallback sans jq : extraction naive du tableau "stacks".
  python3 - "$file" <<'PY' 2>/dev/null || true
import json, sys
try:
    with open(sys.argv[1], "r", encoding="utf-8") as f:
        data = json.load(f)
    print(" ".join(data.get("stacks", [])))
except Exception:
    pass
PY
}

# Lit une cle scalaire simple (ex: packageManager, frontendDir).
read_profile_key() {
  local file="$1"
  local key="$2"
  if [[ ! -f "${file}" ]]; then
    echo ""
    return 0
  fi
  if command -v jq >/dev/null 2>&1; then
    jq -r --arg k "${key}" '.[$k] // ""' "${file}" 2>/dev/null
    return 0
  fi
  python3 - "$file" "$key" <<'PY' 2>/dev/null || true
import json, sys
try:
    with open(sys.argv[1], "r", encoding="utf-8") as f:
        data = json.load(f)
    print(data.get(sys.argv[2], "") or "")
except Exception:
    pass
PY
}

# Detecte les stacks presentes en scannant les fichiers caracteristiques.
autodetect_stacks() {
  local root="$1"
  local stacks=()

  # Node/TS
  if [[ -f "${root}/package.json" ]]; then
    if grep -q "typescript" "${root}/package.json" 2>/dev/null; then
      stacks+=("node-ts")
    fi
    # React Native / Expo
    if grep -qE "\"(expo|react-native)\"" "${root}/package.json" 2>/dev/null; then
      stacks+=("react-native-expo")
    fi
    # Next.js
    if grep -q "\"next\"" "${root}/package.json" 2>/dev/null; then
      stacks+=("nextjs")
    fi
  fi

  # Python (FastAPI heuristique)
  if [[ -f "${root}/pyproject.toml" ]] || [[ -f "${root}/requirements.txt" ]]; then
    if grep -qi "fastapi" "${root}/pyproject.toml" "${root}/requirements.txt" 2>/dev/null; then
      stacks+=("python-fastapi")
    fi
  fi

  # Flutter
  if [[ -f "${root}/pubspec.yaml" ]]; then
    stacks+=("flutter")
  fi

  # Maestro E2E
  if [[ -d "${root}/.maestro" ]] || ls "${root}"/*.maestro.yaml >/dev/null 2>&1; then
    stacks+=("e2e-maestro")
  fi

  # dedoublonnage
  printf "%s\n" "${stacks[@]}" | awk '!seen[$0]++' | tr '\n' ' '
}
