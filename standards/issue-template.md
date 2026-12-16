# Issue Templates

Copy these files into `.github/ISSUE_TEMPLATE/` in every repo. Adjust the choices array per service if needed.

## File layout

```
.github/
├── ISSUE_TEMPLATE/
│   ├── bug_report.yml
│   ├── feature_request.yml
│   ├── rfc.yml
│   └── config.yml
```

## `.github/ISSUE_TEMPLATE/config.yml`

```yaml
blank_issues_enabled: false
contact_links:
  - name: Security disclosure
    url: https://github.com/<org>/<repo>/security/advisories/new
    about: Please do not file security issues here — use private disclosure.
  - name: Team support channel
    url: https://example.slack.com/archives/<team-channel>
    about: For urgent help, ping the team in Slack.
```

## `.github/ISSUE_TEMPLATE/bug_report.yml`

```yaml
name: Bug report
description: Report a defect in this service.
labels: ["bug", "triage"]
body:
  - type: markdown
    attributes:
      content: |
        Thanks for filing a bug. Please fill out the sections below — incomplete reports will be auto-closed after 14 days.
  - type: input
    id: environment
    attributes:
      label: Environment
      placeholder: prod / staging / dev
    validations:
      required: true
  - type: input
    id: version
    attributes:
      label: Service version / tag
      placeholder: v2025.11.04-abc1234
    validations:
      required: true
  - type: textarea
    id: expected
    attributes:
      label: Expected behavior
    validations:
      required: true
  - type: textarea
    id: actual
    attributes:
      label: Actual behavior
    validations:
      required: true
  - type: textarea
    id: repro
    attributes:
      label: Steps to reproduce
    validations:
      required: true
  - type: textarea
    id: logs
    attributes:
      label: Logs / traces / screenshots
    validations:
      required: false
```

## `.github/ISSUE_TEMPLATE/feature_request.yml`

```yaml
name: Feature request
description: Propose a new capability.
labels: ["enhancement"]
body:
  - type: textarea
    id: problem
    attributes:
      label: Problem
      placeholder: What user-facing problem does this solve?
    validations:
      required: true
  - type: textarea
    id: proposal
    attributes:
      label: Proposal
      placeholder: What does the solution look like?
    validations:
      required: true
  - type: textarea
    id: alternatives
    attributes:
      label: Alternatives considered
    validations:
      required: false
  - type: dropdown
    id: priority
    attributes:
      label: Priority
      options:
        - Low
        - Medium
        - High
    validations:
      required: true
```

## `.github/ISSUE_TEMPLATE/rfc.yml`

```yaml
name: RFC
description: Propose a significant design change.
labels: ["rfc"]
body:
  - type: input
    id: title
    attributes:
      label: RFC title
    validations:
      required: true
  - type: dropdown
    id: status
    attributes:
      label: Status
      options:
        - Draft
        - In review
        - Accepted
        - Rejected
        - Superseded
  - type: textarea
    id: summary
    attributes:
      label: Summary
    validations:
      required: true
  - type: textarea
    id: motivation
    attributes:
      label: Motivation
    validations:
      required: true
  - type: textarea
    id: detailed
    attributes:
      label: Detailed design
    validations:
      required: true
  - type: textarea
    id: drawbacks
    attributes:
      label: Drawbacks
    validations:
      required: true
  - type: textarea
    id: alternatives
    attributes:
      label: Alternatives
    validations:
      required: true
  - type: textarea
    id: rollout
    attributes:
      label: Rollout plan
    validations:
      required: true
```
