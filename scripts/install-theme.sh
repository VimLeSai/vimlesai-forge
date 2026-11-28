#!/usr/bin/env bash
# Install whereareiam/forgejo-github-theme 1.6.0 into Forgejo custom/ (rootless).
# Checksums pinned; refuse path traversal. Run as root on the VPS.
set -euo pipefail

FORGE_ROOT="${FORGE_ROOT:-/opt/forge}"
# Rootless image mounts data at /var/lib/gitea → custom is data/custom
CUSTOM="${CUSTOM:-$FORGE_ROOT/data/custom}"
VERSION="1.6.0"
BASE_URL="https://github.com/whereareiam/forgejo-github-theme/releases/download/${VERSION}"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

declare -A SHA=(
  [theme-github-base.tar.gz]=179d70644ebee77558f4e6e4c9f7e435e17c08755a8f3b9ae588e590de4f092f
  [theme-github-templates.tar.gz]=243829fc74438cbdc81679a9411f55ba2cbab054ceb879ef80bca0d8b94b844d
  [theme-github-wording.tar.gz]=efbe6cc734e6bd636c526e5a5e3135b0c91098026525cc3d236d04152524dede
)

log() { printf '[theme] %s\n' "$*"; }

refuse_traversal() {
  local archive="$1"
  if tar -tzf "$archive" | grep -E '(^|/)\.\.(/|$)|^/' >/dev/null; then
    echo "refusing $archive: path traversal or absolute path" >&2
    exit 1
  fi
}

verify() {
  local f="$1" expect="$2" got
  got=$(sha256sum "$f" | awk '{print $1}')
  if [[ "$got" != "$expect" ]]; then
    echo "checksum mismatch $f: got $got want $expect" >&2
    exit 1
  fi
}

install -d -o 1000 -g 1000 -m 0755 "$CUSTOM/public/assets/css"

cd "$WORKDIR"
for f in theme-github-base.tar.gz theme-github-templates.tar.gz theme-github-wording.tar.gz; do
  log "download $f"
  curl -fsSL -o "$f" "${BASE_URL}/${f}"
  verify "$f" "${SHA[$f]}"
  refuse_traversal "$f"
done

log "extract base CSS → custom/public/assets/css"
tar -xzf theme-github-base.tar.gz -C "$CUSTOM/public/assets/css"

log "extract templates → custom/"
tar -xzf theme-github-templates.tar.gz -C "$CUSTOM"

log "extract wording (replaces phrase.tmpl) → custom/"
tar -xzf theme-github-wording.tar.gz -C "$CUSTOM"

chown -R 1000:1000 "$CUSTOM"
log "restart forgejo"
cd "$FORGE_ROOT/compose"
docker compose --env-file .env restart forgejo
log "done — theme ${VERSION} (github-auto)"
