module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=62f84bd600fa8ebca4aa2ee8fbcfaf49256904e8"

  name        = "dotnix"
  description = ""
  visibility  = "public"

  general = {
    auto_init = false

    # Current GitHub settings that differ from the module defaults.
    # Align them with the defaults in later reviewed changes.
    has_projects       = true
    has_wiki           = true
    allow_merge_commit = true
    allow_rebase_merge = true

    # The flake input updater reserves the merge with `gh pr merge --auto`.
    allow_auto_merge = true
  }

  # Flake input updates merge only after build-gate, the aggregate job of the
  # nix-build workflow, has passed. Without a required check, `--auto` merged
  # them at once, unbuilt. The owner still pushes to main, so admins bypass
  # the ruleset. Several update pull requests arrive each day; requiring an
  # up-to-date branch would rebuild all of them after every merge.
  default_branch_ruleset = {
    required_approvals        = 0
    require_code_owner_review = false
    required_status_checks    = ["build-gate"]
    admin_bypass              = true
  }
}
