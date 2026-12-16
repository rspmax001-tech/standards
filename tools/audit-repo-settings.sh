#!/usr/bin/env bash
# audit-repo-settings.sh — org-wide compliance audit.
#
# Usage: ./audit-repo-settings.sh [org] [output.csv]
#
# Walks every repo in the org and checks conformance to standards/playbook.md
# §3 (ruleset on main), §5 (CODEOWNERS), §6 (secret scanning + push protection),
# §8 (Dependabot), §11 (LICENSE + SECURITY.md), §12 (environments).
#
# Output: CSV of non-conforming repos to stdout (or the path passed as $2).
# Exit code: number of non-conforming repos found.

set -euo pipefail

ORG="${1:-${ORG:-<org>}}"
OUT="${2:-/dev/stdout}"
TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT

echo "Auditing ${ORG} ..." >&2
gh repo list "${ORG}" --limit 1000 --json name,visibility,isArchived,url > "$TMP"

printf "repo,visibility,archived,ruleset_main,codeowners_present,secret_scanning,push_protection,dependabot,codeql,license,security_md,environments,issues\n" > "$OUT"

NONCONFORMING=0
TOTAL=$(jq length "$TMP")

for i in $(seq 0 $((TOTAL-1))); do
  REPO=$(jq -r ".[$i].name" "$TMP")
  ARCHIVED=$(jq -r ".[$i].isArchived" "$TMP")
  VIS=$(jq -r ".[$i].visibility" "$TMP")

  # Skip archived repos from most checks; still report them.
  if [[ "$ARCHIVED" == "true" ]]; then
    printf "%s,%s,archived,,,,,,,,,,\n" "$REPO" "$VIS" >> "$OUT"
    continue
  fi

  # Ruleset applied to main?
  RULESET=$(gh api "/repos/${ORG}/${REPO}/rulesets" --jq '[.[] | select(.target=="branch" and (.conditions.ref_name.include | index("refs/heads/main")))] | length' 2>/dev/null || echo "0")

  # CODEOWNERS present at /.github/CODEOWNERS?
  CO=$(gh api "/repos/${ORG}/${REPO}/contents/.github/CODEOWNERS" --jq '.name' 2>/dev/null && echo "yes" || echo "no")
  [[ "$CO" == "yes" ]] && CO_PRESENT="yes" || CO_PRESENT="no"

  # Security & analysis flags
  SA=$(gh api "/repos/${ORG}/${REPO}" --jq '.security_and_analysis // {}')
  SS=$(echo "$SA" | jq -r '.secret_scanning.status // "disabled"')
  PP=$(echo "$SA" | jq -r '.secret_scanning_push_protection.status // "disabled"')
  DB=$(echo "$SA" | jq -r '.dependabot_security_updates.status // "disabled"')
  CQ=$(echo "$SA" | jq -r '.codeql.status // "disabled"')

  # LICENSE + SECURITY.md
  LIC=$(gh api "/repos/${ORG}/${REPO}/license" --jq '.license.key // "none"' 2>/dev/null || echo "none")
  SEC=$(gh api "/repos/${ORG}/${REPO}/contents/SECURITY.md" --jq '.name' 2>/dev/null && echo "yes" || echo "no")
  [[ "$SEC" == "yes" ]] && SEC_PRESENT="yes" || SEC_PRESENT="no"

  # Environments
  ENVS=$(gh api "/repos/${ORG}/${REPO}/environments" --jq '.total_count // 0' 2>/dev/null || echo "0")

  # Issues enabled (default true; teams occasionally disable)
  ISSUES=$(gh api "/repos/${ORG}/${REPO}" --jq '.has_issues')

  ROW="${REPO},${VIS},active,${RULESET},${CO_PRESENT},${SS},${PP},${DB},${CQ},${LIC},${SEC_PRESENT},${ENVS},${ISSUES}"

  # Flag as non-conforming if any required check fails
  NONCONFORM=0
  [[ "$RULESET" == "0" ]] && NONCONFORM=1
  [[ "$CO_PRESENT" == "no" ]] && NONCONFORM=1
  [[ "$SS" != "enabled" ]] && NONCONFORM=1
  [[ "$PP" != "enabled" ]] && NONCONFORM=1
  [[ "$DB" != "enabled" ]] && NONCONFORM=1
  [[ "$CQ" != "enabled" ]] && NONCONFORM=1
  [[ "$LIC" == "none" ]] && NONCONFORM=1
  [[ "$SEC_PRESENT" == "no" ]] && NONCONFORM=1
  [[ "$ENVS" -lt 3 ]] && NONCONFORM=1

  printf "%s\n" "$ROW" >> "$OUT"
  if [[ "$NONCONFORM" == "1" ]]; then
    NONCONFORMING=$((NONCONFORMING+1))
  fi
done

echo "" >&2
echo "Audited ${TOTAL} repos; ${NONCONFORMING} non-conforming." >&2
echo "Report: ${OUT}" >&2
exit "$NONCONFORMING"
