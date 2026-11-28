# Upgrade GitHub theme

Theme templates are **bound** to a Forgejo patch. Current pin:

| Component | Version |
|-----------|---------|
| Forgejo | `17.0.2-rootless` |
| Theme | `whereareiam/forgejo-github-theme` **1.6.0** |

## Steps

1. Read the theme release notes for the exact Forgejo version tested.
2. Update SHA256 digests in `scripts/install-theme.sh`.
3. If Forgejo must move first: upgrade image tag in `compose/compose.yaml`, bring up, smoke UI **without** new templates, then install matching theme.
4. Run `/opt/forge/scripts/install-theme.sh`.
5. Spot-check: home, repo, PR merge box, Actions run page, settings.

Never install templates from a different major/minor than the running Forgejo binary.
