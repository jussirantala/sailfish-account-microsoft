// Used by .github/workflows/commit-lint.yml (Conventional Commits).
// config-conventional also limits body and footer lines to 100 characters.
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    // Subjects often start with a product name (Microsoft, RPM, Entra).
    'subject-case': [0],
    'type-enum': [2, 'always',
      ['feat', 'fix', 'docs', 'test', 'refactor', 'perf', 'build', 'ci', 'chore', 'revert']],
  },
};
