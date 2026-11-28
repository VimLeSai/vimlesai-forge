#!/usr/bin/env bash
# Offline user-scoped runner registration (Forgejo Runner 13.2+).
# Prefer forgejo-cli shared secret + .runner (create-runner-file) or server.connections.
# Run on the VPS from /opt/forge/compose (root).
set -euo pipefail

SCOPE="${1:-forgeadmin}"
NAME="${2:-main-runner}"
INSTANCE="${INSTANCE:-https://forge.vimlesai.io}"
LABELS="${LABELS:-ubuntu-latest:docker://node:24-bookworm,docker:docker://ghcr.io/catthehacker/ubuntu:act-22.04}"

cd /opt/forge/compose
docker compose --env-file .env stop runner || true

SECRET=$(docker compose --env-file .env exec -T forgejo \
  forgejo forgejo-cli actions generate-secret | tr -d '\r\n')
if [[ "${#SECRET}" -ne 40 ]]; then
  echo "expected 40-char hex secret, got len=${#SECRET}" >&2
  exit 1
fi

UUID=$(printf '%s' "$SECRET" | docker compose --env-file .env exec -T -i forgejo \
  forgejo forgejo-cli actions register --secret-stdin \
  --name "$NAME" --scope "$SCOPE" --labels "$LABELS" | tr -d '\r\n')
echo "registered uuid=$UUID scope=$SCOPE"

docker compose --env-file .env run --rm --no-deps --entrypoint sh runner -ec "
  set -eu
  forgejo-runner create-runner-file --instance '$INSTANCE' --secret '$SECRET' --name '$NAME' --connect
  test -f /data/.runner
  chmod 600 /data/.runner || true
"

docker compose --env-file .env up -d runner
docker compose --env-file .env logs runner --tail 20
echo "runner registered (user-scoped). Prefer moving uuid+token into server.connections later."
