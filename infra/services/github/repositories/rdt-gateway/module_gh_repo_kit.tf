module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=62f84bd600fa8ebca4aa2ee8fbcfaf49256904e8"

  name        = "rdt-gateway"
  description = "Headless, read-only gateway for public Reddit data with HTTP, CLI, and MCP interfaces. No Reddit account, API key, or HTML scraping required."
  visibility  = "public"

  general = {
    auto_init              = false
    has_projects           = true
    has_wiki               = true
    allow_merge_commit     = true
    allow_rebase_merge     = true
    delete_branch_on_merge = false
    topics                 = ["mcp-server", "reddit", "reddit-scraper"]
  }

  default_branch_ruleset = null
}
