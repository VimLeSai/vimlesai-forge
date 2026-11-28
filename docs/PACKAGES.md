# Packages and GitHub push mirror

## Container registry

```bash
echo "$PAT" | docker login forge.vimlesai.io -u USERNAME --password-stdin
docker tag myimg:local forge.vimlesai.io/USERNAME/myimg:1.0.0
docker push forge.vimlesai.io/USERNAME/myimg:1.0.0
```

Use a PAT (2FA). Do not use the account password.

## npm registry

```bash
npm config set @scope:registry https://forge.vimlesai.io/api/packages/USERNAME/npm/
npm config set -- '//forge.vimlesai.io/api/packages/USERNAME/npm/:_authToken' "$PAT"
```

## Push mirror to GitHub (opt-in per repo)

Off-site **code** copy only — not a forge backup.

1. Create empty GitHub repo.
2. Fine-grained PAT: contents write on that repo only (workflows write if `.github/workflows` exists).
3. Forgejo repo → Settings → Repository → Mirror → Push mirror:
   - URL: `https://github.com/ORG/REPO.git`
   - Auth: GitHub username + PAT
   - Branch filter: `main` (or blank for all)
   - Optional: sync when new commits are pushed
4. Forgejo **force-pushes** the mirror — do not edit that GitHub repo separately.

This does **not** sync issues, PRs, Actions secrets, 2FA, or `SECRET_KEY`. Weekly `scripts/backup.sh` remains the restore path.
