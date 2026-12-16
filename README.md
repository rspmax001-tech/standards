# GitHub Repository Setup Standards

This repo is the **single source of truth** for how every repository in our GitHub Enterprise Cloud (GHEC) organization is set up. Every owning team treats `standards/playbook.md` as authoritative when creating a new repo, auditing an existing one, or onboarding a new service.

If something here conflicts with what a team has already done, **the playbook wins** — open a PR against this repo to propose a change.

## Contents

| Path | Purpose |
| --- | --- |
| [`standards/playbook.md`](standards/playbook.md) | The main standards playbook (sections 1–14). |
| [`standards/repo-checklist.md`](standards/repo-checklist.md) | Per-repo audit checklist — copy-paste into new repos. |
| [`standards/issue-template.md`](standards/issue-template.md) | Issue form YAMLs, ready to drop into `.github/ISSUE_TEMPLATE/`. |
| [`standards/pr-template.md`](standards/pr-template.md) | PR template, ready to drop into `.github/PULL_REQUEST_TEMPLATE.md`. |
| [`standards/CODEOWNERS`](standards/CODEOWNERS) | Starter CODEOWNERS — teams adapt paths. |
| [`tools/bootstrap-repo.sh`](tools/bootstrap-repo.sh) | One-shot new-repo creation script. |
| [`tools/audit-repo-settings.sh`](tools/audit-repo-settings.sh) | Org-wide compliance audit script. |
| [`.github/workflows/`](.github/workflows/) | Pinned reusable workflows that all service repos call. |

## Quick links

- **Creating a new repo?** Run `tools/bootstrap-repo.sh <team> <service> <type>` and follow the checklist.
- **Auditing the org?** Run `tools/audit-repo-settings.sh` from a machine with `gh` authed.
- **Proposing a change?** Open a PR here; require review from `@<org>/github-admins` and the affected owning team.

## Bar

- **Platform**: GitHub Enterprise Cloud (GHEC).
- **Compliance**: SOC2-style baseline (signed commits, secret scanning, Dependabot, CODEOWNERS, protected `main`).
- **Team model**: one team per service/product; CODEOWNERS paths map to GitHub team handles — never individuals.
