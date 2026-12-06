module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=62f84bd600fa8ebca4aa2ee8fbcfaf49256904e8"

  name        = "comore"
  description = ""
  visibility  = "public"

  general = {
    auto_init              = false
    has_projects           = true
    has_wiki               = true
    allow_merge_commit     = true
    allow_rebase_merge     = true
    delete_branch_on_merge = false
  }

  actions_permissions    = null
  default_branch_ruleset = null
}
