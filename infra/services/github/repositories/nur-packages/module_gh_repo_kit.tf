module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=62f84bd600fa8ebca4aa2ee8fbcfaf49256904e8"

  name        = "nur-packages"
  description = ""
  visibility  = "public"

  general = {
    auto_init              = false
    has_projects           = true
    has_wiki               = true
    allow_merge_commit     = true
    allow_rebase_merge     = true
    delete_branch_on_merge = false

    # The package updater reserves the merge with `gh pr merge --auto`.
    allow_auto_merge = true
  }

  # Package updates merge only after every package has built and the workflow
  # lint has passed. The owner still pushes to main, so admins bypass the
  # ruleset.
  default_branch_ruleset = {
    required_approvals        = 0
    require_code_owner_review = false
    required_status_checks    = ["tests", "gha-lint / lint"]
    admin_bypass              = true
  }
}
