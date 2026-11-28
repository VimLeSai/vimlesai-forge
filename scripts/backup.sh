#!/usr/bin/env bash
# Stop Forgejo, archive data + app.ini secrets, start again. Ship archive OFF the VPS.
set -euo pipefail

FORGE_ROOT="${FORGE_ROOT:-/opt/forge}"
OUT_DIR="${OUT_DIR:-/root/forge-backups}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
ARCHIVE="${OUT_DIR}/forge-${STAMP}.tar.gz"

log() { printf '[backup] %s\n' "$*"; }

if [[ "$(id -u)" -ne 0 ]]; then
  echo "run as root" >&2
  exit 1
fi

install -d -m 0700 "$OUT_DIR"
cd "$FORGE_ROOT/compose"

log "stopping forgejo (flush SQLite WAL)"
docker compose --env-file .env stop forgejo

# Include data dir + compose .env (SECRET_KEY / INTERNAL_TOKEN)
log "creating $ARCHIVE"
tar -czf "$ARCHIVE" \
  -C "$FORGE_ROOT" data \
  -C "$FORGE_ROOT/compose" .env \
  -C "$FORGE_ROOT" compose/runner-config.yaml \
  2>/dev/null || tar -czf "$ARCHIVE" -C "$FORGE_ROOT" data compose/.env

chmod 0600 "$ARCHIVE"

log "starting forgejo"
docker compose --env-file .env start forgejo

log "archive ready: $ARCHIVE"
log "SHA256: $(sha256sum "$ARCHIVE" | awk '{print $1}')"
log "Copy OFF this VPS, then shred the local copy:"
log "  scp $ARCHIVE operator@safe-host: && shred -u $ARCHIVE"
log "Do not leave backups where a CI job can mount them."
