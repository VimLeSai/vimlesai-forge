# vimlesai-forge

Hardened **Forgejo 17.0.2-rootless** + DinD runner for [forge.vimlesai.io](https://forge.vimlesai.io) on the shared Hostinger Coolify VPS.

| Piece | Pin |
|-------|-----|
| Forgejo | `codeberg.org/forgejo/forgejo:17.0.2-rootless` |
| Theme | `whereareiam/forgejo-github-theme` 1.6.0 |
| Runner | `code.forgejo.org/forgejo/runner:13.2.1` + `docker:29-dind` |

## Quick start

See [docs/DEPLOY.md](docs/DEPLOY.md).

```bash
# on VPS
git clone https://github.com/VimLeSai/vimlesai-forge.git /opt/forge
/opt/forge/scripts/bootstrap.sh
```

## Layout

- `compose/` — Forgejo + DinD + runner (jobs have **no** Docker socket)
- `ingress/coolify-forge.yaml` → `/data/coolify/proxy/dynamic/forge.yaml`
- `templates/security.yml` — AppSec gate
- `templates/renovate-config/` — Dependabot replacement
- `scripts/` — bootstrap, theme, backup, restore
- `docs/` — deploy, security, Coolify, packages, runbook

## Security highlights

Closed registration, mandatory 2FA, `FORCE_PRIVATE`, HTTPS + key-only git SSH `:2222`, user-scoped runner, Coolify read-only Forgejo App, built-in container/npm registries. See [docs/SECURITY.md](docs/SECURITY.md).
