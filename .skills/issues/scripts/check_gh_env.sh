#!/usr/bin/env bash
# Verifica que GitHub CLI (gh) esté instalado, autenticado y con acceso al repositorio.
# Uso: bash check_gh_env.sh [OWNER/REPO]

set -euo pipefail

TARGET_REPO="${1:-}"

if ! command -v gh >/dev/null 2>&1; then
  echo "ERROR: GitHub CLI ('gh') no está instalado o no está en el PATH." >&2
  exit 1
fi

GH_VERSION="$(gh --version | head -n 1)"

if ! gh auth status >/dev/null 2>&1; then
  echo "ERROR: 'gh' no está autenticado. Ejecuta 'gh auth login' para continuar." >&2
  exit 2
fi

REPO_ARGS=()
if [[ -n "$TARGET_REPO" ]]; then
  REPO_ARGS=(-R "$TARGET_REPO")
fi

if ! REPO_SLUG="$(gh repo view "${REPO_ARGS[@]}" --json nameWithOwner -q .nameWithOwner 2>/dev/null)"; then
  echo "ERROR: No se pudo resolver el repositorio GitHub${TARGET_REPO:+ ($TARGET_REPO)}." >&2
  echo "Asegúrate de estar dentro de un repo git con remoto GitHub o pasa OWNER/REPO como argumento." >&2
  exit 3
fi

echo "OK: $GH_VERSION"
echo "REPO: $REPO_SLUG"
