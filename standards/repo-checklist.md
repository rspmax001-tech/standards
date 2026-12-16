# Repository Setup Checklist

Copy this file into every new repo as `/.github/REPO_CHECKLIST.md` and tick boxes as you go. The owning team should be able to merge a "graduation PR" with every box checked.

**Repo**: `<team>-<service>-<type>`
**Owning team**: `@<org>/<team>-team`
**Created on**: YYYY-MM-DD
**Graduated on**: YYYY-MM-DD

---

## Naming & metadata

- [ ] Repo name matches `<team>-<service>-<type>` per `standards/playbook.md §1`.
- [ ] Description filled, ≤ 140 chars, names the service.
- [ ] Website URL set (team Slack channel or runbook URL).
- [ ] Topics include `team:<team>`, `type:<svc|app|lib|iac|ops|exp>`, `lifecycle:<active|deprecated|experimental>`.
- [ ] Default branch is `main`.

## Org ruleset

- [ ] Org/enterprise floor ruleset applied to `main` (§3.1).
- [ ] Repo-level ruleset committed with team-specific additions (§3.2).
- [ ] No team-local bypasses — only `@<org>/github-admins` in the bypass list.
- [ ] Linear history required (squash or rebase-merge only).

## CODEOWNERS

- [ ] `/.github/CODEOWNERS` present.
- [ ] `*` maps to `@<org>/<team>-team`.
- [ ] `/infra/`, `/terraform/`, `/deploy/` map to `@<org>/platform-team`.
- [ ] `/SECURITY.md` and `/.github/workflows/security-*` map to `@<org>/security-team`.
- [ ] `/CODEOWNERS` itself maps to `@<org>/github-admins`.
- [ ] No individual handles anywhere in the file.

## Security

- [ ] Secret scanning enabled.
- [ ] Push protection enabled.
- [ ] Code scanning (CodeQL) default setup committed.
- [ ] `SECURITY.md` present with private disclosure channel.
- [ ] `LICENSE` present (Apache-2.0 internal / MIT for public libs).
- [ ] Dependabot enabled, `.github/dependabot.yml` committed (§8).
- [ ] All GitHub Actions pinned by SHA (§8).
- [ ] No long-lived secrets in CI; OIDC trust configured to target cloud.

## Templates

- [ ] `.github/ISSUE_TEMPLATE/` populated from [`standards/issue-template.md`](issue-template.md).
- [ ] `.github/PULL_REQUEST_TEMPLATE.md` populated from [`standards/pr-template.md`](pr-template.md).
- [ ] PR title bot reminder enabled (`conventional-pr-title.yml` workflow committed).

## CI/CD

- [ ] Reusable workflows called by SHA-pinned tag: `ci-build.yml@v1`, `security-scan.yml@v1`.
- [ ] Release workflow committed (`release.yml` calling `<org>/.github/.github/workflows/release.yml@v1`).
- [ ] Environments `dev`, `staging`, `prod` configured.
- [ ] `prod` has 2 required reviewers, both not-the-author.
- [ ] Environment secrets only — no repo-wide secrets.
- [ ] Self-hosted runner scope matches the service's cloud region (§12).

## Releases

- [ ] SemVer (lib) or CalVer (svc) tagging convention documented in `CONTRIBUTING.md`.
- [ ] `release.yml` workflow produces SBOM (CycloneDX) on every release.
- [ ] Releases signed by maintainer team (cosign or GPG).

## Audit

- [ ] Added to the org's services catalog.
- [ ] `tools/audit-repo-settings.sh <repo>` returns clean.
- [ ] Owning team notified in `#github-standards` channel.

---

**Graduation PR**: tick every box above, then open a PR titled `chore: graduate <repo> from sandbox`. Reviewers: `@<org>/github-admins` + `@<org>/<team>-team`.
