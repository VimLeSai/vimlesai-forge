# Deploy forge.vimlesai.io

Host: Hostinger KVM `2194954` (Coolify Traefik + eMiseo + Filori).  
Path: `/opt/forge`. HTTP `127.0.0.1:7300`. Git SSH host `:2222`.

## Prerequisites

1. DNS `forge.vimlesai.io` **A** → `189.72.179.155` and **AAAA** → `2a02:4780:63:62d2::1`, **grey cloud**.
2. Hostinger firewall allows TCP **2222** (git SSH) and existing 80/443.
3. Clone this repo to the operator machine; push secrets never in git.

## Bootstrap

```bash
# on VPS as root
git clone https://github.com/VimLeSai/vimlesai-forge.git /opt/forge
chmod +x /opt/forge/scripts/*.sh
/opt/forge/scripts/bootstrap.sh
```

Create admin (before relying on UI if installer locked):

```bash
cd /opt/forge/compose
docker compose --env-file .env exec forgejo \
  forgejo admin user create --admin \
  --username ADMIN --password '…' --email you@vimlesai.io --must-change-password=false
```

1. Open `https://forge.vimlesai.io` — LE cert via Traefik.
2. Sign in → Settings → Security → enroll **TOTP** and **WebAuthn**. Store recovery codes offline with `SECRET_KEY` backup.
3. `/opt/forge/scripts/install-theme.sh`
4. Register a **user-scoped** Actions runner (offline secret + `forgejo-cli`):

```bash
# on VPS
/opt/forge/scripts/register-runner.sh forgeadmin main-runner
# or manually: generate-secret → actions register --scope USER → create-runner-file / server.connections
cd /opt/forge/compose
docker compose --env-file .env up -d docker runner
```

5. Copy `templates/security.yml` into a sample repo as `.forgejo/workflows/security.yml`. Require the check on `main`.

## Coolify source

See [COOLIFY.md](./COOLIFY.md).

## Packages + GitHub mirror

See [PACKAGES.md](./PACKAGES.md).

## Backup

See [RUNBOOK.md](./RUNBOOK.md). Weekly `/opt/forge/scripts/backup.sh`, then copy archive off-box.
