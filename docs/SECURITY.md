# Security checklist — forge.vimlesai.io

## Access

- [ ] Registration disabled; OpenID sign-in/sign-up off
- [ ] `REQUIRE_SIGNIN_VIEW` — anonymous explore blocked
- [ ] `FORCE_PRIVATE` — all repos private
- [ ] `MAX_CREATION_LIMIT=0` — only admin creates repos (raise temporarily when needed)
- [ ] `GLOBAL_TWO_FACTOR_REQUIREMENT=all` — TOTP and/or WebAuthn enrolled for every account
- [ ] Recovery codes + `SECRET_KEY` stored off-box
- [ ] Git SSH keys registered; passwords not used for git
- [ ] PATs scoped narrowly; `DISABLE_QUERY_AUTH_TOKEN=true`
- [ ] Reverse-proxy auth off; trusted proxies only loopback

## Runner / shared VPS

- [ ] No host `/var/run/docker.sock` on runner
- [ ] `container.docker_host: "-"` — jobs cannot talk to DinD
- [ ] `capacity: 1`, memory/cpu/pids caps on jobs and DinD
- [ ] Runner registered at **user** scope, not site-global
- [ ] No Filori/eMiseo production secrets on this runner
- [ ] `webhook.ALLOWED_HOST_LIST` not `*`; `migrations.ALLOW_LOCALNETWORKS=false`

## CI gate

- [ ] Required status check: Security Gate (Gitleaks, Opengrep, Trivy, jactionlint, zizmor)
- [ ] Every `uses:` pinned to commit SHA
- [ ] Renovate `requireConfig=required`; bot PAT repo-scoped

## Coolify

- [ ] Forgejo OAuth app: read scopes only
- [ ] Push webhook signed; no PR preview apps

## Patch watch

- Forgejo **17.0** support cited through **28 Jan 2027** (not LTS). Watch [security-announcements](https://codeberg.org/forgejo/security-announcements).
- Theme templates are version-bound to 17.0.2 / theme 1.6.0 — retest theme on every Forgejo bump.
- Prefer staying on `17.0.2-rootless` until a matching theme release exists.
