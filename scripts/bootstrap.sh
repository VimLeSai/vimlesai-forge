#!/usr/bin/env bash
# Bootstrap /opt/forge on the Hostinger VPS (run as root).
set -euo pipefail

FORGE_ROOT="${FORGE_ROOT:-/opt/forge}"
REPO_URL="${REPO_URL:-https://github.com/VimLeSai/vimlesai-forge.git}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

log() { printf '[bootstrap] %s\n' "$*"; }

if [[ "$(id -u)" -ne 0 ]]; then
  echo "run as root" >&2
  exit 1
fi

install -d -o 1000 -g 1000 -m 0755 "$FORGE_ROOT"
if [[ ! -d "$FORGE_ROOT/.git" ]]; then
  if [[ -d "$SCRIPT_DIR/../compose" ]]; then
    # Running from a checked-out tree — copy into place
    rsync -a --exclude .git --exclude data --exclude 'compose/.env' \
      "$SCRIPT_DIR/../" "$FORGE_ROOT/"
  else
    git clone "$REPO_URL" "$FORGE_ROOT"
  fi
fi

install -d -o 1000 -g 1000 -m 0750 "$FORGE_ROOT/data"
install -d -o 1000 -g 1000 -m 0750 "$FORGE_ROOT/data/git" "$FORGE_ROOT/data/gitea" \
  "$FORGE_ROOT/data/ssh"

ENV_FILE="$FORGE_ROOT/compose/.env"
if [[ ! -f "$ENV_FILE" ]]; then
  log "generating SECRET_KEY / INTERNAL_TOKEN"
  SK=$(docker run --rm codeberg.org/forgejo/forgejo:17.0.2-rootless forgejo generate secret SECRET_KEY)
  IT=$(docker run --rm codeberg.org/forgejo/forgejo:17.0.2-rootless forgejo generate secret INTERNAL_TOKEN)
  umask 077
  cat >"$ENV_FILE" <<EOF
FORGEJO_SECRET_KEY=${SK}
FORGEJO_INTERNAL_TOKEN=${IT}
EOF
  chown root:root "$ENV_FILE"
  chmod 0600 "$ENV_FILE"
  log "wrote $ENV_FILE (mode 0600) — back up SECRET_KEY off-box"
else
  log "reusing existing $ENV_FILE"
fi

# Traefik route
install -m 0644 "$FORGE_ROOT/ingress/coolify-forge.yaml" \
  /data/coolify/proxy/dynamic/forge.yaml
log "installed Traefik forge.yaml"

cd "$FORGE_ROOT/compose"
docker compose --env-file .env pull
docker compose --env-file .env up -d forgejo
log "forgejo starting on 127.0.0.1:7300 — create admin via UI or:"
log "  docker compose exec forgejo forgejo admin user create --admin --username … --password … --email …"
log "Then enroll TOTP + WebAuthn before normal use (GLOBAL_TWO_FACTOR_REQUIREMENT=all)."
log "Theme: $FORGE_ROOT/scripts/install-theme.sh"
log "Runner: register user-scoped runner, then docker compose --env-file .env up -d docker runner"
