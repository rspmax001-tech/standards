# Reporting a vulnerability

We take security issues seriously. Please report vulnerabilities **privately** — do **not** file a public GitHub issue.

## How to disclose

Open a private security advisory:

> https://github.com/<org>/<repo>/security/advisories/new

Or email **<security>@<org-domain>** (PGP key on this page).

We aim to acknowledge new reports within **2 business days** and provide a triage assessment within **5 business days**.

## Scope

- Authentication, authorization, and access control.
- Injection (SQLi, command injection, template injection).
- Cross-site scripting, CSRF.
- Secrets (API keys, tokens, certificates) in code or commits.
- Dependency vulnerabilities in code we ship.
- Cryptographic misuse.

## Out of scope

- Theoretical issues without a concrete attack path.
- Denial-of-service without a clear exploitation path.
- Issues in third-party dependencies not affecting this repo (report upstream).

## Safe harbor

We will not pursue legal action against researchers who:
- Act in good faith and follow this policy.
- Avoid privacy violations, data destruction, or service disruption.
- Give us reasonable time to remediate before public disclosure.
