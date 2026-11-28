/**
 * Self-hosted Renovate for Forgejo — place in renovate-config repo.
 * Secrets: RENOVATE_TOKEN (bot PAT), TOKEN_GITHUB (read-only GH PAT for changelogs).
 *
 * endpoint = instance base URL (no /api/v1). platformUrl is ignored.
 */
module.exports = {
  platform: 'forgejo',
  endpoint: 'https://forge.vimlesai.io/',
  gitAuthor: 'Renovate Bot <renovate@vimlesai.io>',
  autodiscover: true,
  optimizeForDisabled: true,
  onboarding: true,
  requireConfig: 'required',
  onboardingConfig: {
    extends: ['config:recommended'],
  },
};
