#!/bin/sh
# Stop Forgejo, archive data + secrets, start again. Ship archive OFF the VPS.
set -eu

FORGE_ROOT="${FORGE_ROOT:-/opt/forge}"
OUT_DIR="${OUT_DIR:-/root/forge-backups}"
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
ARCHIVE="${OUT_DIR}/forge-${STAMP}.tar.gz"
STAGE="${OUT_DIR}/.stage-${STAMP}"

log() { printf '[backup] %s\n' "$*"; }

if [ "$(id -u)" -ne 0 ]; then
  echo "run as root" >&2
  exit 1
fi

mkdir -p -m 0700 "$OUT_DIR"
mkdir -p "$STAGE"
cd "$FORGE_ROOT/compose"

log "stopping forgejo (flush SQLite WAL)"
docker compose --env-file .env stop forgejo

log "staging data + secrets"
cp -a "$FORGE_ROOT/data" "$STAGE/data"
cp -a "$FORGE_ROOT/compose/.env" "$STAGE/compose.env"
cp -a "$FORGE_ROOT/compose/runner-config.yaml" "$STAGE/runner-config.yaml" 2>/dev/null || true

log "creating $ARCHIVE"
tar -czf "$ARCHIVE" -C "$STAGE" .
chmod 0600 "$ARCHIVE"
rm -rf "$STAGE"

log "starting forgejo"
docker compose --env-file .env start forgejo

log "archive ready: $ARCHIVE"
if command -v sha256sum >/dev/null 2>&1; then
  log "SHA256: $(sha256sum "$ARCHIVE" | awk '{print $1}')"
fi
log "Copy OFF this VPS, then shred the local copy"
log "Do not leave backups where a CI job can mount them."
