#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${ENV_FILE:-${SCRIPT_DIR}/.env}"
IMAGE_TAG="${1:-streamlit-app}"
DOCKERFILE="${DOCKERFILE:-${SCRIPT_DIR}/dockerfile}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Error: environment file not found: $ENV_FILE" >&2
  exit 1
fi

if [[ ! -f "$DOCKERFILE" ]]; then
  echo "Error: Dockerfile not found: $DOCKERFILE" >&2
  exit 1
fi

set -a
# shellcheck source=/dev/null
source "$ENV_FILE"
set +a

build_args=()
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%%#*}"
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  [[ -z "$line" ]] && continue

  [[ "$line" == export\ * ]] && line="${line#export }"

  if [[ "$line" =~ ^([A-Za-z_][A-Za-z0-9_]*)= ]]; then
    key="${BASH_REMATCH[1]}"
    if [[ -n "${!key+x}" ]]; then
      build_args+=(--build-arg "${key}=${!key}")
    fi
  fi
done < "$ENV_FILE"

docker build "${build_args[@]}" -t "$IMAGE_TAG" -f "$DOCKERFILE" "$SCRIPT_DIR"
