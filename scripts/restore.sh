#!/usr/bin/env bash
# Restore from a stopped-backup archive. Destroys current data.
set -euo pipefail

FORGE_ROOT="${FORGE_ROOT:-/opt/forge}"
ARCHIVE="${1:-}"

log() { printf '[restore] %s\n' "$*"; }

if [[ "$(id -u)" -ne 0 ]]; then
  echo "run as root" >&2
  exit 1
fi
if [[ -z "$ARCHIVE" || ! -f "$ARCHIVE" ]]; then
  echo "usage: $0 /path/to/forge-YYYYMMDDTHHMMSSZ.tar.gz" >&2
  exit 1
fi

cd "$FORGE_ROOT/compose"
log "stopping stack"
docker compose --env-file .env stop forgejo || true

log "backing up current data aside"
if [[ -d "$FORGE_ROOT/data" ]]; then
  mv "$FORGE_ROOT/data" "$FORGE_ROOT/data.pre-restore.$(date -u +%Y%m%dT%H%M%SZ)"
fi

log "extracting $ARCHIVE"
mkdir -p "$FORGE_ROOT"
tar -xzf "$ARCHIVE" -C "$FORGE_ROOT"
chown -R 1000:1000 "$FORGE_ROOT/data"
chmod 0600 "$FORGE_ROOT/compose/.env" 2>/dev/null || true

log "starting forgejo"
docker compose --env-file .env up -d forgejo
log "restore done — log in with the same admin + 2FA. forgejo dump is not used."
