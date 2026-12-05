module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=f438c079c02f87cce96f10a5edf7907e596f3f44"

  name        = "yosuga"
  description = "Turn business-card photos into contacts on Android, with your ChatGPT plan or any OpenAI-compatible API. Review before saving, sync to CardDAV, export vCard and CSV."
  visibility  = "public"

  general = {
    topics = [
      "android",
      "android-app",
      "kotlin",
      "jetpack-compose",
      "business-card",
      "business-card-scanner",
      "contacts",
      "vcard",
      "carddav",
      "llm",
      "openai",
      "obtainium",
    ]
  }

  # main accepts changes only through pull requests that pass ci-gate, the
  # aggregate job of the repository's CI workflow. The sole owner cannot
  # approve their own pull requests, so no approval is required.
  default_branch_ruleset = {
    required_approvals        = 0
    require_code_owner_review = false
    required_status_checks    = ["ci-gate"]
  }
}
