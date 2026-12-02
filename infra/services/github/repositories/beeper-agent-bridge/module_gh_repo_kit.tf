module "repository" {
  source = "git::https://github.com/zunoser/tfmodule-gh-repo-kit.git?ref=f438c079c02f87cce96f10a5edf7907e596f3f44"

  name        = "beeper-agent-bridge"
  description = "Wake your AI agent when a new message arrives in a Beeper chat you chose. Self-hosted bridge delivering via MCP Events or webhooks to Hermes, Muse, Grok Bot and ChatGPT."
  visibility  = "public"

  general = {
    topics = [
      "beeper",
      "mcp",
      "model-context-protocol",
      "mcp-events",
      "ai-agents",
      "webhooks",
      "chat-automation",
      "self-hosted",
      "nix-flake",
      "docker",
      "typescript",
      "muse",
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
