module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=62f84bd600fa8ebca4aa2ee8fbcfaf49256904e8"

  name        = "tofu-configuration"
  description = "OpenTofu configuration for cloud infrastructure"
  visibility  = "public"

  general = {
    auto_init = false

    # Current GitHub settings that differ from the module defaults.
    # Align them with the defaults in later reviewed changes.
    has_projects       = true
    has_wiki           = true
    allow_merge_commit = true
    allow_rebase_merge = true
  }

  # Changes to main go through pull requests that pass plan-gate, the aggregate
  # job of the github-plan workflow, so CI apply runs only on planned commits.
  # The sole owner cannot approve their own pull requests, so no approval is
  # required. The plan on a pull request is what gets applied after the merge,
  # so it has to be made against the latest main.
  default_branch_ruleset = {
    required_approvals        = 0
    require_code_owner_review = false
    required_status_checks    = ["plan-gate"]
    require_up_to_date_branch = true
  }
}
