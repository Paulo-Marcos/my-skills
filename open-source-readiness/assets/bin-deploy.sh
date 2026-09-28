#!/usr/bin/env bash
# bin/deploy — standardized, idempotent deploy. The SAME script lives in every project;
# only config/deploy.env changes. This makes deploy executable documentation: an agent
# can run `bin/deploy` without memorizing a single command.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT}/config/deploy.env"

if [[ ! -f "${ENV_FILE}" ]]; then
  echo "✗ missing ${ENV_FILE} — copy config/deploy.env.example and fill it in" >&2
  exit 1
fi
# shellcheck disable=SC1090
source "${ENV_FILE}"   # provides: REGISTRY, IMAGE, VERSION, DEPLOY_HOST, DEPLOY_USER, COMPOSE_DIR

: "${REGISTRY:?}" "${IMAGE:?}" "${VERSION:?}" "${DEPLOY_HOST:?}" "${DEPLOY_USER:?}" "${COMPOSE_DIR:?}"
TAG="${REGISTRY}/${IMAGE}:${VERSION}"

echo "→ [1/3] build ${TAG}"
docker build -t "${TAG}" "${ROOT}"

echo "→ [2/3] push ${TAG}"
docker push "${TAG}"

echo "→ [3/3] deploy on ${DEPLOY_HOST}"
ssh "${DEPLOY_USER}@${DEPLOY_HOST}" \
  "cd '${COMPOSE_DIR}' && docker compose pull && docker compose up -d"

echo "✓ deployed ${TAG} to ${DEPLOY_HOST}"
