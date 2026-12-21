# Security Workflows

Reusable security scanning workflows with least-privilege permissions and full 40-character SHA pinning.

## `security-python.yml`

Runs three independent security checks for Python repositories:

1. `dependency-scan` (`contents: read`): Trivy filesystem vulnerability scan (`CRITICAL,HIGH`, fails build by default).
2. `codeql` (`actions: read`, `contents: read`, `security-events: write`): CodeQL Python static analysis.
3. `scorecard` (`contents: read`, `id-token: write`, `security-events: write`): OSSF Scorecard on non-PR events (`persist-credentials: false`, SARIF upload).

### Inputs

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `trivy_severity` | `string` | `"CRITICAL,HIGH"` | Comma-separated Trivy severity filter |
| `trivy_exit_code` | `string` | `"1"` | Exit code when Trivy detects matching vulnerabilities |
| `run_trivy` | `boolean` | `true` | Enable Trivy filesystem scan |
| `run_codeql` | `boolean` | `true` | Enable CodeQL Python scan |
| `run_scorecard` | `boolean` | `true` | Enable OSSF Scorecard on non-PR events |
| `scorecard_publish_results` | `boolean` | `true` | Publish Scorecard results to OpenSSF public API |

### Caller Example

```yaml
name: security

on:
  push:
    branches: ["main"]
  pull_request:
    branches: ["main"]
  schedule:
    - cron: "0 5 * * 1"
  workflow_dispatch:

permissions: {}

jobs:
  security:
    uses: psaintelligence/github-workflows-public/.github/workflows/security-python.yml@<40-char-sha> # v1.2.0
    permissions:
      actions: read
      contents: read
      id-token: write
      security-events: write
```
