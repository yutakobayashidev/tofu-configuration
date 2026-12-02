# Account-level Cloudflare objects that belong to no single zone.

# Email Routing forwards here (verified destination).
resource "cloudflare_email_routing_address" "gmail" {
  account_id = var.cloudflare_account_id
  email      = "yutakobayashi0924@gmail.com"
}

# AI Gateway endpoints used by applications outside this repository.
resource "cloudflare_ai_gateway" "this" {
  for_each = {
    "kotobade-asobou" = { log_management = 10000000 }
    "ai-tools"        = { log_management = 100000 }
  }

  account_id                 = var.cloudflare_account_id
  id                         = each.key
  cache_invalidate_on_update = false
  cache_ttl                  = 2628288
  collect_logs               = true
  log_management             = each.value.log_management
  log_management_strategy    = "DELETE_OLDEST"
  rate_limiting_interval     = 0
  rate_limiting_limit        = 0
  rate_limiting_technique    = "fixed"
}
