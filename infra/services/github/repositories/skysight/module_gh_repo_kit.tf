module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=62f84bd600fa8ebca4aa2ee8fbcfaf49256904e8"

  name        = "skysight"
  description = "Survey and design notes for turning Linux and Android activity into agent-readable memory"
  visibility  = "public"

  # main accepts changes only through pull requests that pass ci-gate, the
  # aggregate job of the repository's CI workflow. The sole owner cannot
  # approve their own pull requests, so no approval is required.
  default_branch_ruleset = {
    required_approvals        = 0
    require_code_owner_review = false
    required_status_checks    = ["ci-gate"]
  }
}
