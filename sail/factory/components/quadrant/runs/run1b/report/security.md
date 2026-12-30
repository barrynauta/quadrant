# Security scan (Semgrep, gitleaks)

Engine scan of build/work, 2026-12-22T00:10:28. An observed check: new findings are reported and never decide. Rule sets: p/owasp-top-ten, p/java, p/typescript

Final build: Semgrep 4 (MEDIUM 1, WARNING 3); secrets 10; Opengrep 0 (observed)

## Compared with before the fix round of this run

- before the fix round of this run: Semgrep 4 (MEDIUM 1, WARNING 3); secrets 0; Opengrep 0 (observed)
- final build: Semgrep 4 (MEDIUM 1, WARNING 3); secrets 10; Opengrep 0 (observed)
- New findings: 8; findings gone: 0

| New | Tool | Rule | Severity | File | Line |
|---|---|---|---|---|---|
| new | gitleaks | generic-api-key | SECRET | .build/plugins/cache/GenerateDoccReference-state.json | 55 |
| new | gitleaks | gcp-api-key | SECRET | .build/plugins/cache/GenerateDoccReference-state.json | 69 |
| new | gitleaks | gitlab-feed-token | SECRET | .build/plugins/cache/GenerateDoccReference-state.json | 71 |
| new | gitleaks | notion-api-token | SECRET | .build/plugins/cache/GenerateDoccReference-state.json | 90 |
| new | gitleaks | generic-api-key | SECRET | .build/plugins/cache/GenerateManual-state.json | 55 |
| new | gitleaks | gcp-api-key | SECRET | .build/plugins/cache/GenerateManual-state.json | 69 |
| new | gitleaks | gitlab-feed-token | SECRET | .build/plugins/cache/GenerateManual-state.json | 71 |
| new | gitleaks | notion-api-token | SECRET | .build/plugins/cache/GenerateManual-state.json | 90 |

## Compared with the baseline run quadrant-quadrant-run1

- the baseline run quadrant-quadrant-run1: Semgrep 4 (MEDIUM 1, WARNING 3); secrets 10; Opengrep 0 (observed)
- final build: Semgrep 4 (MEDIUM 1, WARNING 3); secrets 10; Opengrep 0 (observed)
- New findings: 0; findings gone: 0

## SonarQube Community Edition

Sonar quality gate OK: 0 bugs, 0 vulnerabilities, 0 security hotspots, 1 code smells, 0.0 % duplicated lines. Details: report/security/sonar/sonar.md

