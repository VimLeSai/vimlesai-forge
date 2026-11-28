# Runbook

## Backup (weekly)

```bash
/opt/forge/scripts/backup.sh
# scp archive off VPS, then shred local copy
```

Stops Forgejo briefly so SQLite WAL flushes. Archive includes `data/` and `compose/.env` (`SECRET_KEY`). Losing `SECRET_KEY` makes 2FA and Actions secrets undecryptable.

## Restore

```bash
/opt/forge/scripts/restore.sh /path/to/forge-….tar.gz
```

Do **not** use `forgejo dump` as the restore path.

## Theme upgrade

See [UPGRADE-THEME.md](./UPGRADE-THEME.md).

## DinD disk

```bash
cd /opt/forge/compose
docker compose --env-file .env exec docker docker system prune -af
```

Leftover images in DinD are visible to later jobs if Docker were ever exposed; prune on a schedule anyway.

## Resource watch

```bash
docker stats --no-stream | grep -E 'forge|filori|emiseo|coolify'
```

If Forgejo CI OOMs the host, park runner off-hours — do not raise `capacity` on one DinD.

## Admin MFA reset

```bash
cd /opt/forge/compose
docker compose --env-file .env exec forgejo \
  forgejo admin user reset-mfa --username ADMIN
```

Then re-enroll TOTP/WebAuthn immediately.
