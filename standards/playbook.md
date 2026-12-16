# GitHub Repository Setup Standards — Playbook

**Status**: authoritative. Conflicts with team-local practice resolve in favor of this playbook.
**Owner**: `@<org>/github-admins`.
**Last reviewed**: 2026-12-16.
**Applies to**: every repository in the org, including private and internal.

---

## Table of contents

1. [Repository naming](#1-repository-naming)
2. [Org-level settings](#2-org-level-settings-set-once-inherited)
3. [Branch protection via Rulesets (GHEC)](#3-branch-protection--via-rulesets-ghec)
4. [Branching model](#4-branching-model)
5. [CODEOWNERS](#5-codeowners-one-team-per-service)
6. [Secrets & authentication](#6-secrets--authentication)
7. [CI/CD required workflows](#7-cicd-required-workflows-org-pinned)
8. [Dependency management](#8-dependency-management)
9. [Releases & versioning](#9-releases--versioning)
10. [Issue & PR templates](#10-issue--pr-templates)
11. [Repository settings checklist](#11-repository-settings-checklist-per-repo-audit)
12. [Runner strategy](#12-runner-strategy)
13. [Audit & compliance hooks](#13-audit--compliance-hooks)
14. [New-repo onboarding flow](#14-new-repo-onboarding-flow)

---

## 1. Repository naming

**Format**: `<team>-<service>-<type>`

Examples:
- `payments-api-svc` — Payments team's API service.
- `payments-checkout-app` — Payments team's checkout frontend.
- `payments-common-lib` — Payments team's shared Go library.
- `platform-vpc-iac` — Platform team's Terraform for shared VPC.
- `sre-runbooks-ops` — SRE team's runbook repo.

`<type>` ∈ `{svc, app, lib, iac, ops, exp}`:

| Token | Meaning |
| --- | --- |
| `svc` | Backend service (long-running process, API). |
| `app` | Frontend / user-facing application. |
| `lib` | Shared library consumed by other repos. |
| `iac` | Infrastructure-as-code (Terraform, Pulumi, Bicep). |
| `ops` | Operational tooling, runbooks, internal scripts. |
| `exp` | Experiments, proofs of concept — lower protection tier. |

**Rules**:
- All lowercase, hyphen-separated, **no underscores**.
- Reserved prefixes:
  - `*-archive-*` — deprecated repos, locked down to admins.
  - `*-sandbox-*` — non-prod experiments; only `exp` type uses this prefix.
- No emoji, no spaces, no version suffixes in the name (`payments-api-svc-v2` is wrong — bump, don't fork).

## 2. Org-level settings (set once, inherited)

Set these on the GHEC organization, **not** per repo:

| Setting | Value | Reason |
| --- | --- | --- |
| **Base permissions** | `Read` for org members | Teams elevate via explicit grants. |
| **Repository creation** | Restricted to `@<org>/repo-admins` | Everyone else files a request issue. |
| **Member visibility** | `Private` by default | Teams opt in to `Internal` or `Public` per repo. |
| **Pages** | Disabled org-wide | Explicit opt-in per repo. |
| **Discussions** | Enabled only when team commits to moderating | Avoids dead Discussions tabs. |
| **Forks** | Disabled org-wide | Use repo copy if you need a fork. |
| **Two-factor auth** | Required org-wide | Non-negotiable. |
| **SAML SSO** | Required | Enforced via enterprise policy. |

## 3. Branch protection — via Rulesets (GHEC)

We use **GitHub Rulesets**, not legacy branch protection. Rulesets support pattern targeting and enterprise/org inheritance.

### 3.1 Enterprise / org "floor" ruleset (applies to every repo)

Targets: `refs/heads/main` on every repo in the org.

Enforces:
- **Pull request before merge**: required, ≥1 approval.
- **Dismiss stale approvals** on push.
- **Require CODEOWNERS review** for any path with an owner; **block merge if requester is the sole owner** of the changed path.
- **Required status checks** (must pass before merge):
  - `build`
  - `lint`
  - `test`
  - `secret-scan`
  - `code-scan`
  - `dependency-review`
- **Block force pushes**.
- **Block deletions** of `main`.
- **Require linear history** (squash or rebase-merge only — no merge commits).
- **Require signed commits**.

### 3.2 Repo-level ruleset additions

Teams layer their own ruleset on top of the floor. Common additions:

- Extra reviewer count for production paths (e.g. 2 approvals on `/src/payments/**`).
- Extra required checks per service (`e2e`, `load-test`, `sbom`).
- Branch-pattern rules for `release/*` if the team cuts long-lived release branches.
- Bypass list: only `@<org>/github-admins` can bypass — no team-local bypasses.

### 3.3 Hotfix exception

A separate ruleset targets branch pattern `hotfix/*` with relaxed review count (1 approval) and shortened required check list, **but** CODEOWNERS review on changed paths is still required.

## 4. Branching model

**Default: trunk-based.**

- Short-lived feature branches off `main`, merged via PR, deleted on merge.
- Feature branch naming: `<ticket-id>-<kebab-summary>`
  - Example: `PAY-1423-fix-retry-backoff`
  - Example: `INFRA-88-add-alb-access-logs`
- Release branches (`release/2025.q1`): only for long-lived product releases — **discouraged**; prefer tag-based releases from `main`.
- Hotfixes: branch from the deployed tag, cherry-pick to `main`, tag and deploy.

## 5. CODEOWNERS (one team per service)

- Path-to-team mapping only — **never individual handles** (handles churn when people change teams).
- File location: `/.github/CODEOWNERS` (mandatory path).
- Required entries:
  - `*` → owning team handle (e.g. `@<org>/payments-team`)
  - `/infra/`, `/terraform/`, `/deploy/` → `@<org>/platform-team`
  - `/SECURITY.md`, `/.github/workflows/security-*` → `@<org>/security-team`
  - `/CODEOWNERS` itself → `@<org>/github-admins` (so ownership changes require admin review)

Starter file: see [`standards/CODEOWNERS`](CODEOWNERS).

## 6. Secrets & authentication

### 6.1 CI secrets
- **No long-lived secrets in CI.** Use GitHub OIDC to AWS / GCP / Azure.
- Example OIDC trust snippet in `.github/workflows/ci-build.yml` (see reusable workflow).

### 6.2 Dependabot / Renovate
- Configured for both OS packages and language manifests.
- Auto-merged for patch + minor on dependencies, with CODEOWNERS approval.
- Secrets are not stored in Dependabot config — Dependabot uses `dependabot.secrets` only.

### 6.3 Repo secrets
- **Environment secrets only.** No repo-wide secrets.
- Environments per service: `dev`, `staging`, `prod`.
- `prod` requires 2 approvals from non-author in the owning team.

### 6.4 Pre-commit & scanning
- Pre-commit hook: `gitleaks` (or `detect-secrets`).
- Org-wide secret scanning **enabled by default** on every new repo.
- Push protection **enabled by default** on every new repo.

### 6.5 PATs
- Scoped to single repo, minimum scopes, 30-day expiry, rotated quarterly.
- Use fine-grained PATs, never classic PATs.
- All PATs documented in the team's 1Password vault.

## 7. CI/CD required workflows (org-pinned)

Pinned reusable workflows live in the **org-level** `<org>/.github` repo, under `.github/workflows/`:

| Workflow | Purpose |
| --- | --- |
| `ci-build.yml` | Language-agnostic build/test/lint matrix. |
| `security-scan.yml` | CodeQL + secret-scan + dependency-review on PR. |
| `release.yml` | SemVer tag, signed release, SBOM artifact, changelog. |
| `dependabot-automerge.yml` | Auto-merge patch + minor with passing CI + CODEOWNERS approval. |

Service repos call these with:

```yaml
on: pull_request
jobs:
  ci:
    uses: <org>/.github/.github/workflows/ci-build.yml@v1
```

**Pinning**: teams pin to `vMAJOR`. Security team bumps the `vMAJOR` annually. Internal `vMAJOR.MINOR` revisions are cherry-picked across callers via automated PR.

## 8. Dependency management

- **Dependabot** enabled by default at repo creation.
- `.github/dependabot.yml` committed with:
  - Weekly schedule.
  - Grouped PRs (`dependencies` group for non-major).
  - Max 10 open PRs.
  - Auto-merge patch + minor on non-prod paths.
- **Lockfiles must be committed.** No `.gitignore` exemption.
- **GitHub Actions pinned by SHA**, not tag — protects against tag-republish attacks.

## 9. Releases & versioning

- **SemVer** (`vMAJOR.MINOR.PATCH`) for libraries.
- **CalVer** (`YYYY.MM.DD-<shortsha>`) optional for services that want deploy markers.
- Releases cut by **tagging from `main`**.
- Tag triggers `release.yml` workflow → builds artifact, generates SBOM (CycloneDX), creates GitHub Release with auto-generated notes.
- **Production deploys** happen via GitHub Environments — `prod` requires 2 approvals from non-author in the owning team.

## 10. Issue & PR templates

### 10.1 Issue forms
One **issue form** per repo category (`svc`, `app`, `iac`) plus a "Bug report", "Feature request", "RFC". YAML provided in [`standards/issue-template.md`](issue-template.md).

### 10.2 PR template
Must include: linked issue, change summary, test plan, rollback plan, risk assessment, screenshot/recording for UI PRs.

See [`standards/pr-template.md`](pr-template.md).

### 10.3 Conventional Commits
PR titles must follow Conventional Commits:
```
feat: add retry-with-jitter to payments client
fix(payments): correct idempotency key for refunds
chore(deps): bump aws-sdk-go to v1.55.3
docs: document deploy runbook
refactor: split invoice service into 3 modules
test: add contract test for refunds endpoint
ci: pin release workflow to v1.4.2
security: rotate IAM access keys
```
A bot posts a reminder on non-conforming titles; merge is blocked after the second reminder.

## 11. Repository settings checklist (per-repo audit)

Run this on every new repo and on every existing repo at least quarterly. File: [`standards/repo-checklist.md`](repo-checklist.md).

- [ ] Repo named per §1.
- [ ] Description filled, website URL set, topics include owning team name.
- [ ] Default branch `main`.
- [ ] Org/enterprise ruleset applied + repo-level additions committed.
- [ ] `/.github/CODEOWNERS` present with owning team on `*`.
- [ ] Dependabot config committed.
- [ ] Secret scanning + push protection on.
- [ ] Code scanning (CodeQL) default setup on.
- [ ] Issue + PR templates committed.
- [ ] `SECURITY.md` present (security disclosure policy).
- [ ] `LICENSE` present (Apache-2.0 internal / MIT for public libs).
- [ ] Environments `dev`/`staging`/`prod` configured; `prod` has required reviewers.
- [ ] OIDC trust configured to target cloud.
- [ ] No repo-level secrets (only environment secrets).

## 12. Runner strategy

- **GitHub-hosted runners** for untrusted/ephemeral jobs (PR builds, sandboxed experiments).
- **GHEC self-hosted runners** for prod builds and deploys.
  - One runner org per cloud region.
  - Scoped via `runner-group` to labels only deployable by specific teams.
  - **Ephemeral** where possible — one job, then destroyed.
- Runners live in the team's `*-ops` repo (config as code).

## 13. Audit & compliance hooks

- GHEC audit log streamed to org SIEM (Splunk / Datadog) via webhook.
- Quarterly review: org admins run `tools/audit-repo-settings.sh` from a machine with `gh` authed. Output is a CSV of non-conforming repos.
- Annual SOC2 evidence pack auto-generated from ruleset config + audit log diff.

## 14. New-repo onboarding flow

1. Team files an issue from the "Repo request" template → captured in `<org>/repo-requests`.
2. The `@<org>/repo-admins` team creates the repo with the template, applies the org ruleset, seeds CODEOWNERS stub.
3. Owning team runs [`standards/repo-checklist.md`](repo-checklist.md) and opens a PR to remove `[ ]` items.
4. Once all boxes checked, the repo is **graduated** — added to the owning team's roster, CI workflows activated, listed in the org's services catalog.

---

## Proposing changes

Open a PR against this playbook. Reviewers:
- `@<org>/github-admins` (always).
- The owning team whose workflow is most affected (judged by the PR author).

Changes to the SOC2 baseline (§3, §6, §8, §11) require a second approval from `@<org>/security-team`.
