# GitHub management

Each repository has its own OpenTofu root in
`infra/services/github/repositories/<name>/` and keeps its state in its own
object in the `yuta-gh-signer-github-tfstate` Google Cloud Storage bucket.
A plan or apply therefore touches only one repository. New repositories use
[`zunoser/tfmodule-gh-repo-kit`](https://github.com/zunoser/tfmodule-gh-repo-kit).

| File | Contents |
| --- | --- |
| `backend.tf` | GCS backend with the prefix `repositories/<name>`, state and plan encryption with Cloud KMS |
| `provider.tf` | GitHub provider for `yutakobayashidev` |
| `versions.tf` | OpenTofu and provider constraints |
| `module_gh_repo_kit.tf` | Repository settings and module selection |
| `labels.tf` | Issue labels (`dotnix` only) |

The module is pinned to the head commit of zunoser/tfmodule-gh-repo-kit#4. When
that pull request is merged and tagged `v0.2.0`, switch every root to the tag:
the pinned commit lives on the pull request branch, which can be deleted after
the merge.

## Credentials

State access and encryption use Google Cloud credentials from
`gcloud auth application-default login`, so CI reaches them through Workload
Identity Federation without a static secret. See
[GitHub App signing](gcp-github-app-signing.md#github-repository-state).
Provide the GitHub provider token through the environment.

```bash
export GITHUB_TOKEN="$(gh auth token)"

tofu -chdir=infra/services/github/repositories/<name> init
tofu -chdir=infra/services/github/repositories/<name> plan
```

## CI

Pull requests that change a root are planned by GitHub Actions, and merges to
`main` are applied, without a static credential in GitHub. See
[GitHub App signing](gcp-github-app-signing.md#ci-workflows).
CI discovers roots under `infra/services/github/repositories/`.

## Current settings

The 11 active repositories were imported on 2026-11-22. Each root sets
`auto_init = false` and writes every setting that differs from the module
defaults as an override. The import therefore changed nothing on GitHub: after
the apply, every repository still matched the settings recorded before the
migration.

`default_branch_ruleset = null` leaves the default branches unprotected, as they
were. Move each repository toward the module defaults, including a ruleset, in
separate reviewed changes.

`tofu-configuration` itself requires pull requests for `main` that pass
`plan-gate`, the aggregate job of the github-plan workflow, with no required
approval because the sole owner cannot approve their own pull requests.
github-plan runs on every pull request so that `plan-gate` always reports. The
ruleset has no bypass actors, so direct pushes to `main` are rejected for
everyone. It prepares for CI that applies only commits merged to `main`.

Every root is pinned to the same module revision. That revision no longer
requires an up-to-date branch by default, so `beeper-agent-bridge`, `ori`,
`temari` and `yosuga`, which require `ci-gate`, stop requiring it. This root
sets `require_up_to_date_branch = true`: the plan made on a pull request is
what CI applies after the merge, so it must be made against the latest `main`.

`dotnix` and `nur-packages` allow auto-merge and require status checks on
`main`, so that pull requests from their update bots merge only after CI:
`build-gate` for dotnix, `tests` and `gha-lint / lint` for nur-packages. No
approval is required. Their owner still pushes to `main`, so
`admin_bypass = true` lets repository admins bypass the ruleset. Neither
requires an up-to-date branch, because several update pull requests arrive
each day and each merge would rebuild the others. These inputs come from
zunoser/tfmodule-gh-repo-kit#4, whose head commit every root pins.

Archived repositories (`grafanaconf`, `daily-report`) are not managed: the
GitHub provider cannot read vulnerability alerts on an archived repository.

The 15 repositories imported on November 27 use the repository kit.
Their merge methods, branch cleanup, and existing rulesets retain their
previous settings. All 15 roots enable Dependabot alerts. The kit requires
SHA pinning where the workflows already use full SHAs or a verified action
lockfile. Four roots with unpinned workflows leave Actions settings outside
OpenTofu until those workflows are ready.

All managed roots use the kit's default to suggest updating out-of-date pull
request branches. The kit preserves the template origin returned by GitHub
for repositories such as `nur-packages`. Private repository descriptions and
homepage URLs used by the kit are read from GitHub.

The previous root `infra/services/github/` and its HCP Terraform workspace
`github` were retired after the import. `removed` blocks forgot their resources
without changing GitHub, and the workspace was deleted.

## Adding a repository

Run the **github-new-repository** workflow from the Actions tab with the name,
description, and visibility, or run the script locally and open the pull
request yourself:

```bash
gh workflow run github-new-repository.yml -f name=<name> -f description="<description>" -f visibility=public
nix develop -c scripts/new-github-repository <name> "<description>" public
```

The workflow runs the script on `main`, opens the pull request with
`GITHUB_TOKEN`, and dispatches github-plan for its branch, because a pull
request opened with `GITHUB_TOKEN` triggers no workflow runs. Opening that
pull request requires letting GitHub Actions create pull requests, which the
`tofu-configuration` root enables in `workflow_permissions.tf`.

The script copies the module source and the provider lock from the
`tofu-configuration` root and writes a root that uses the module defaults, so
GitHub creates the repository with an initial commit (`auto_init`). For a
public repository, the root's ruleset requires pull requests for `main` that
pass the `ci-gate` check, with no required approval because a sole maintainer
cannot approve their own pull requests. GitHub Free has no rulesets for private
repositories (the API answers 403 "Upgrade to GitHub Pro or make this
repository public"), so a private root sets `default_branch_ruleset = null`
and `ci-gate` is not enforced.

Open a pull request with the root. CI plans the creation, and merging it lets
the apply workflow create the repository. The new repository then accepts
changes on `main` only through pull requests that pass `ci-gate`, so its first
commit needs a CI workflow with a `ci-gate` job.

## Archiving a repository

The module sets `archive_on_destroy`, so `tofu destroy` archives the repository
instead of deleting it. The provider reads this flag from state, not from the
configuration. Before destroying, confirm that
`tofu state show module.repository.github_repository.this` shows
`archive_on_destroy = true`; otherwise the destroy deletes the repository.

After the destroy, delete the root and its state object.

## Updating the module

Change `?ref=` in every `module_gh_repo_kit.tf`, then plan every root. New roots
follow the `tofu-configuration` root.
