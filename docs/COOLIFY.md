# Coolify ↔ Forgejo

Coolify on this VPS is **4.7.6** (Forgejo source needs ≥4.7.0).

## Add source

Coolify on this VPS listens on **`:8000`** (`coollabsio/coolify:4.7.6`).

1. Coolify → **Sources** → New → **Gitea / Forgejo App** → self-hosted.
2. Instance URL: `https://forge.vimlesai.io`  
   API URL: `https://forge.vimlesai.io/api/v1`  
   Git user: `git`  
   Git port: **2222**  
   System-wide: **off**.
3. Copy Coolify’s redirect URI (often `http://<coolify-host>:8000/source/gitea/callback`).
4. On Forgejo: Settings → Applications → OAuth2 → confidential client, exact redirect URI.  
   A starter app named **Coolify** already exists for `forgeadmin` — update its redirect URI to match Coolify’s copy-paste exactly, then paste Client ID/secret into Coolify.
5. Connect. Authorize scopes: `read:user`, `read:repository`, `read:organization` only.
6. Test connection (list private repos).

## Webhook (deploy on push)

1. Copy Coolify Webhook URL + secret from the source.
2. Forgejo (user/org/repo) → Webhooks → Forgejo type → POST JSON → secret → **Push** only.
3. Coolify app → Auto deploy = **Deploy on push**. Do **not** enable PR preview apps.

If Forgejo blocks the webhook as a private address, add the Coolify hostname only to `[webhook] ALLOWED_HOST_LIST` — never `*`.

## Roles

- Forgejo Actions = test + security gate (required checks on `main`).
- Coolify = build/deploy what already landed on `main`.
