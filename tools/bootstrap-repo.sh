#!/usr/bin/env bash
# bootstrap-repo.sh — one-shot new-repo creation script.
#
# Usage: ./bootstrap-repo.sh <team> <service> <type> [visibility]
#
# Example: ./bootstrap-repo.sh payments checkout svc private
#
# Creates <team>-<service>-<type>, applies org ruleset, seeds CODEOWNERS,
# commits issue/PR templates, and opens the graduation-checklist PR.
#
# Requirements:
#   - gh CLI authenticated to GHEC with repo:create scope.
#   - jq, curl.

set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "usage: $0 <team> <service> <type> [visibility]" >&2
  echo "  team:      team short name (e.g. payments)"
  echo "  service:   service short name (e.g. checkout)"
  echo "  type:      svc | app | lib | iac | ops | exp"
  echo "  visibility: private | internal | public (default: private)"
  exit 2
fi

TEAM="$1"
SERVICE="$2"
TYPE="$3"
VISIBILITY="${4:-private}"
ORG="${ORG:-<org>}"  # override with ORG=... env var
REPO="${TEAM}-${SERVICE}-${TYPE}"

if ! command -v gh >/dev/null; then
  echo "gh CLI not found in PATH" >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "gh not authenticated — run 'gh auth login' first" >&2
  exit 1
fi

echo "==> Creating ${ORG}/${REPO} (${VISIBILITY})"
gh repo create "${ORG}/${REPO}" \
  --"${VISIBILITY}" \
  --description "${TEAM} team's ${SERVICE} ${TYPE}" \
  --team "${TEAM}-team" \
  --add-labels "team:${TEAM},type:${TYPE},lifecycle:active" \
  --homepage "https://example.com/runbooks/${TEAM}-${SERVICE}"

echo "==> Cloning locally"
gh repo clone "${ORG}/${REPO}" "/tmp/${REPO}"
cd "/tmp/${REPO}"

echo "==> Setting default branch to main"
gh repo edit "${ORG}/${REPO}" --default-branch main --accept-visibility-policy-violation 2>/dev/null || true
git checkout -B main 2>/dev/null || git checkout main

echo "==> Seeding CODEOWNERS"
mkdir -p .github/ISSUE_TEMPLATE
sed -e "s/@<org>/@${ORG}/g" \
    -e "s/<team>/${TEAM}/g" \
    "${STANDARDS_DIR:-/root/plll/github-standards}/standards/CODEOWNERS" \
    > .github/CODEOWNERS

echo "==> Seeding issue / PR templates"
cp "${STANDARDS_DIR:-/root/plll/github-standards}/standards/issue-template.md" .github/ISSUE_TEMPLATE/README.md
cp "${STANDARDS_DIR:-/root/plll/github-standards}/standards/pr-template.md" .github/PULL_REQUEST_TEMPLATE.md

# Split issue-template.md into individual YAML files (see playbook §10).
# Implementation detail: extract fenced ```yaml blocks into separate files.
awk '
  /^```yaml$/ { in_yaml=1; n++; fname=sprintf(".github/ISSUE_TEMPLATE/%s.yml", sections[n]); next }
  /^```$/ && in_yaml { in_yaml=0; next }
  in_yaml { print > fname }
' .github/ISSUE_TEMPLATE/README.md

echo "==> Committing and pushing"
git add .
git commit -m "chore: seed from github-standards playbook"
git push -u origin main

echo "==> Applying org ruleset (floor)"
# The floor ruleset is enterprise-scoped and applies automatically.
# We add a repo-level ruleset for team-specific extras.
gh api \
  --method POST \
  -H "Accept: application/vnd.github+json" \
  "/repos/${ORG}/${REPO}/rulesets" \
  --input <(cat <<JSON
{
  "name": "${REPO} team rules",
  "target": "branch",
  "conditions": { "ref_name": { "include": ["refs/heads/main"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "required_signatures" },
    { "type": "pull_request", "parameters": { "required_approving_review_count": 2 } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": true,
        "required_status_checks": [
          { "context": "build" },
          { "context": "lint" },
          { "context": "test" },
          { "context": "secret-scan" },
          { "context": "code-scan" },
          { "context": "dependency-review" }
        ]
    }}
  ],
  "bypass_actors": [
    { "actor_id": "$(gh api /orgs/${ORG}/teams/github-admins --jq .id)", "actor_type": "Team", "bypass_mode": "always" }
  ]
}
JSON
)

echo "==> Enabling Dependabot, secret scanning, push protection, CodeQL"
gh api --method PATCH -H "Accept: application/vnd.github+json" "/repos/${ORG}/${REPO}" \
  --input <(cat <<JSON
{
  "security_and_analysis": {
    "secret_scanning": { "status": "enabled" },
    "secret_scanning_push_protection": { "status": "enabled" },
    "dependabot_security_updates": { "status": "enabled" },
    "codeql": { "status": "enabled" }
  }
}
JSON
)

echo "==> Creating environments (dev / staging / prod)"
for ENV in dev staging prod; do
  gh api --method PUT -H "Accept: application/vnd.github+json" \
    "/repos/${ORG}/${REPO}/environments/${ENV}" \
    --input <(cat <<JSON
{
  "reviewers": [],
  "deployment_branch_policy": { "protected_branches": true, "custom_branch_policies": false }
}
JSON
)
done

# prod: 2 required reviewers from owning team
OWNING_TEAM_ID=$(gh api "/orgs/${ORG}/teams/${TEAM}-team" --jq .id)
gh api --method PUT -H "Accept: application/vnd.github+json" \
  "/repos/${ORG}/${REPO}/environments/prod" \
  --input <(cat <<JSON
{
  "reviewers": [{ "id": ${OWNING_TEAM_ID}, "type": "Team" }],
  "wait_timer": 5,
  "prevent_self_review": true
}
JSON
)

echo "==> Repo ${ORG}/${REPO} ready."
echo "Next steps:"
echo "  1. Open ${ORG}/${REPO} in your browser."
echo "  2. Tick off standards/repo-checklist.md and open the graduation PR."
echo "  3. Configure OIDC trust to your target cloud."
echo "  4. Configure environment secrets in dev / staging / prod."
