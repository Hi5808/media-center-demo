#!/bin/bash
# Bring up the media center demo. Requires Docker Compose and a clone of media-center-guide.
set -euo pipefail
cd "$(dirname "$0")"

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "Wrote .env. Set BIND_IP and HOMEPAGE_ALLOWED_HOSTS, then run ./up.sh again."
  exit 1
fi

set -a
# shellcheck disable=SC1091
source .env
set +a

: "${BIND_IP:?Set BIND_IP in .env}"
: "${CONFIG_ROOT:?Set CONFIG_ROOT in .env}"
: "${DATA_ROOT:?Set DATA_ROOT in .env}"
GUIDE_DIR="${GUIDE_DIR:-../media-center-guide}"

if [[ ! -f "$GUIDE_DIR/docker-compose/compose.yaml" ]]; then
  echo "media-center-guide compose file not found at $GUIDE_DIR" >&2
  echo "Clone https://github.com/Hi5808/media-center-guide and set GUIDE_DIR." >&2
  exit 1
fi

mkdir -p "$CONFIG_ROOT/homepage" "$DATA_ROOT" state
if [[ ! -f "$CONFIG_ROOT/homepage/settings.yaml" ]]; then
  cp -a homepage/. "$CONFIG_ROOT/homepage/"
  echo "Seeded $CONFIG_ROOT/homepage from homepage/."
fi

docker compose \
  -p media-center-demo \
  -f "$GUIDE_DIR/docker-compose/compose.yaml" \
  -f compose.demo.yaml \
  --env-file .env \
  --profile extras \
  up -d --build "$@"
