# Security checklist — forge.vimlesai.io

## Access

- [x] Registration disabled; OpenID sign-in/sign-up off
- [x] `REQUIRE_SIGNIN_VIEW` — anonymous explore blocked
- [x] `FORCE_PRIVATE` — all repos private
- [x] `MAX_CREATION_LIMIT=0` — only admin creates repos (raise temporarily when needed)
- [x] `GLOBAL_TWO_FACTOR_REQUIREMENT=all` — **operator must enroll TOTP + WebAuthn** at `/user/settings/security` before normal use (API returns 403 until enrolled)
- [ ] Recovery codes + `SECRET_KEY` stored off-box (copy `/root/forge-backups/forge-*.tar.gz` off VPS, then shred)
- [ ] Git SSH keys registered on account; passwords not used for git
- [ ] PATs scoped narrowly; rotate any token that appeared in bootstrap logs; `DISABLE_QUERY_AUTH_TOKEN=true`
- [x] Reverse-proxy auth off; trusted proxies only loopback
- [ ] Rotate bootstrap admin password after first 2FA enrollment

## Runner / shared VPS

- [x] No host `/var/run/docker.sock` on runner
- [x] `container.docker_host: "-"` — jobs cannot talk to DinD
- [x] `capacity: 1`, memory/cpu/pids caps on jobs and DinD
- [x] Runner registered at **user** scope (`forgeadmin`), not site-global
- [x] No Filori/eMiseo production secrets on this runner
- [x] `webhook.ALLOWED_HOST_LIST` not `*`; `migrations.ALLOW_LOCALNETWORKS=false`

## CI gate

- [x] Required status check contexts on `main`: `Security Gate / security`, `security`
- [x] Sample `hello-forge`: Gitleaks, Opengrep, Trivy, jactionlint, zizmor (green)
- [x] Every `uses:` pinned to commit SHA
- [ ] Renovate: drop `templates/renovate-config/` into watched repos; `requireConfig=required`; bot PAT repo-scoped

## Coolify

- [x] OAuth2 app **Coolify** created (read scopes). Match redirect URI from Coolify UI exactly, then Connect.
- [ ] Push webhook signed; Auto deploy on push; **no** PR preview apps

## Packages

- [x] Built-in packages enabled; `GET /v2/` returns 401 anon / 200 with PAT
- [ ] Opt-in GitHub push mirror per repo (code copy only) — see PACKAGES.md

## Patch watch

- Forgejo **17.0** support cited through **28 Jan 2027** (not LTS). Watch [security-announcements](https://codeberg.org/forgejo/security-announcements).
- Theme templates are version-bound to 17.0.2 / theme 1.6.0 — retest theme on every Forgejo bump (`docs/UPGRADE-THEME.md`).
- Prefer staying on `17.0.2-rootless` until a matching theme release exists.
