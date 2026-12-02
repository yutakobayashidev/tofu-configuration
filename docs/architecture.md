# Architecture

## GitHub repository CI

GitHub repository settings follow "plan on pull request, apply on merge". To keep long-lived secrets out of GitHub, the GitHub App private keys stay inside Cloud KMS and never leave it. Each job authenticates to Google Cloud with OIDC, and `ghat` asks KMS to sign a JWT and exchanges it for a short-lived installation token. See [gcp-github-app-signing.md](gcp-github-app-signing.md) and [github-management.md](github-management.md) for details.

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant GH as GitHub
    participant Plan as github-plan
    participant Apply as github-apply
    participant WIF as Google Cloud WIF
    participant KMS as Cloud KMS
    participant Discord

    Dev->>GH: Open a pull request
    GH->>Plan: pull_request
    Plan->>WIF: OIDC token (Environment github-plan)
    WIF-->>Plan: Authenticated as github-app-plan
    Plan->>KMS: Sign JWT (key tofu-plan)
    KMS-->>Plan: Signed JWT
    Plan->>GH: Plan with the Plan App's read-only token (-refresh=false)
    Plan-->>GH: Report plan-gate

    Dev->>GH: Merge
    GH->>Apply: push to main
    Apply->>WIF: OIDC token (main, Environment github-apply)
    WIF-->>Apply: Authenticated as github-app-apply
    Apply->>KMS: Sign JWT (key tofu-apply)
    Apply->>GH: Apply with the apply App's token
    Apply-->>Discord: Notify on failure only (also comments on the PR)
```

### Creating a new repository

The [`init-project`](https://github.com/yutakobayashidev/skills/blob/main/skills/init-project/SKILL.md) skill in yutakobayashidev/skills drives this flow for agents, then clones the new repository and scaffolds it.

```mermaid
flowchart TD
    A["workflow_dispatch: github-new-repository"] --> B["Pull request that adds the root"]
    B --> C["Plan in github-plan"]
    C --> D["Merge"]
    D --> E["github-apply: detect roots without state"]
    E --> F["Create the repository with an installation-wide token"]
    F --> G["Add it to the Plan App with installation_repositories"]
```
