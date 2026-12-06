data "github_repository" "existing" {
  full_name = "yutakobayashidev/yutakobayashi.dev"
}

module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=62f84bd600fa8ebca4aa2ee8fbcfaf49256904e8"

  name        = "yutakobayashi.dev"
  description = try(coalesce(data.github_repository.existing.description), "")
  visibility  = "private"

  general = {
    auto_init              = false
    has_projects           = true
    allow_merge_commit     = true
    allow_rebase_merge     = true
    delete_branch_on_merge = false
    homepage_url           = data.github_repository.existing.homepage_url
    topics                 = data.github_repository.existing.topics
  }

  actions_permissions    = null
  default_branch_ruleset = null
}
