# Releases are signed APKs on GitHub Releases (yosuga docs/adr/0020). The signing
# key lives in the `release` environment, so a job reads it only after the owner
# approves the run, and only when the run was started by a `v*` tag.
data "github_user" "owner" {
  username = "yutakobayashidev"
}

resource "github_repository_environment" "release" {
  repository  = module.repository.name
  environment = "release"

  # The sole owner both pushes the tag and approves the run.
  prevent_self_review = false

  reviewers {
    users = [data.github_user.owner.id]
  }

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "release_tags" {
  repository  = module.repository.name
  environment = github_repository_environment.release.environment
  tag_pattern = "v*"
}

# A release tag names one commit for good: it can be created, but not moved or
# deleted. Obtainium and the release attestation both identify a version by tag.
resource "github_repository_ruleset" "release_tags" {
  name        = "release tags"
  repository  = module.repository.name
  target      = "tag"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/tags/v*"]
      exclude = []
    }
  }

  rules {
    update           = true
    deletion         = true
    non_fast_forward = true
  }
}
