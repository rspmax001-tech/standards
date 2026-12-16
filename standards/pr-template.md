# PR Template

Copy this file into `.github/PULL_REQUEST_TEMPLATE.md` in every repo. Conventional Commits bot reads PR titles, not bodies, so the body is for humans.

## `.github/PULL_REQUEST_TEMPLATE.md`

```markdown
## Linked issue

Fixes #<issue-number> / Relates to #<issue-number>

## Change summary

<!-- One short paragraph: what changed and why. -->

## Type of change

- [ ] Bug fix (non-breaking change that fixes an issue)
- [ ] New feature (non-breaking change that adds capability)
- [ ] Breaking change (fix or feature that would cause existing behavior to change)
- [ ] Refactor / chore (no user-facing change)
- [ ] Documentation
- [ ] Security
- [ ] CI / infrastructure

## How tested

- [ ] Unit tests added / updated
- [ ] Integration tests added / updated
- [ ] Manual testing on `dev` environment
- [ ] Manual testing on `staging` environment

## Test plan

<!-- What did you run, what did you see. Include curl outputs, screenshots, etc. -->

## Risk assessment

<!-- Likelihood × impact. Who is affected if this breaks? -->

## Rollback plan

<!-- How do we revert if this goes wrong in prod? Revert this PR? Disable feature flag? -->

## Screenshots / recordings

<!-- Required for UI / frontend PRs. -->

## Checklist

- [ ] CODEOWNERS reviewer assigned (bot will assign, but double-check the path coverage).
- [ ] PR title follows Conventional Commits (`feat:`, `fix:`, `chore:`, etc.).
- [ ] I have read [`standards/repo-checklist.md`](standards/repo-checklist.md) and confirmed nothing in this PR violates the playbook.
- [ ] No secrets in code, configs, or comments.
- [ ] Lockfile updated if dependencies changed.
- [ ] All new GitHub Actions pinned by SHA.
```

## Conventional Commits reminder (for `conventional-pr-title.yml`)

A bot posts this reminder on PRs whose title doesn't match the regex:

```
^(feat|fix|chore|docs|refactor|test|ci|security|perf|build|revert)(\([a-z0-9\-]+\))?!?: .+
```

After the **second** push without a conforming title, merge is blocked. Authors can bypass by adding the `skip-pr-title-check` label and an admin review.
