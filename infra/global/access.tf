# Cloudflare Access (Zero Trust). The Radar webhook endpoint on radar.yutakobayashi.com
# only accepts requests that present the Radar service token.

resource "cloudflare_zero_trust_organization" "this" {
  account_id  = var.cloudflare_account_id
  name        = "yutakobayashi.cloudflareaccess.com"
  auth_domain = "yutakobayashi.cloudflareaccess.com"

  deny_unmatched_requests                     = false
  deny_unmatched_requests_exempted_zone_names = []

  # The API reports service_token_inactivity as {enabled = false}, which the provider
  # cannot express without action and inactivity_threshold_days.
  lifecycle {
    ignore_changes = [service_token_inactivity]
  }
}

resource "cloudflare_zero_trust_access_identity_provider" "onetimepin" {
  account_id = var.cloudflare_account_id
  name       = ""
  type       = "onetimepin"
  config     = {}
}


resource "cloudflare_zero_trust_access_policy" "radar_bridge" {
  account_id       = var.cloudflare_account_id
  name             = "radar-bridge"
  decision         = "non_identity"
  session_duration = "24h"
  connection_rules = {
    rdp = {}
  }
  include = [{
    service_token = {
      # The Radar service token stays dashboard-managed: any provider update can
      # rotate its secret, which only the Radar bridge holds. It expires 2027-02-28;
      # the access_service_token_expiration_alert notification warns first.
      token_id = "eafb480b-9b53-4235-ab63-9e6aed2770e1"
    }
  }]
}

resource "cloudflare_zero_trust_access_application" "radar_bridge_webhook" {
  account_id       = var.cloudflare_account_id
  name             = "radar-bridge-webhook"
  type             = "self_hosted"
  domain           = "radar.yutakobayashi.com/api/webhook-xnotif"
  session_duration = "24h"

  app_launcher_visible       = true
  auto_redirect_to_identity  = false
  enable_binding_cookie      = false
  http_only_cookie_attribute = false
  options_preflight_bypass   = false
  destinations = [{
    type = "public"
    uri  = "radar.yutakobayashi.com/api/webhook-xnotif"
  }]
  policies = [{
    id         = cloudflare_zero_trust_access_policy.radar_bridge.id
    precedence = 1
  }]
}
