# Security scan around the fix round

## Fix round (step 55)

- before the fix round: Semgrep 4 (MEDIUM 1, WARNING 3); secrets 0; Opengrep 0 (observed)
- after it: Semgrep 4 (MEDIUM 1, WARNING 3); secrets 10; Opengrep 0 (observed)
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

