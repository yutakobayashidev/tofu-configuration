# Zone-level settings, declared at their current values so dashboard changes show up in plan.

resource "cloudflare_zone_dnssec" "this" {
  zone_id = var.cloudflare_zone_id
  status  = "disabled"
}

resource "cloudflare_tiered_cache" "this" {
  zone_id = var.cloudflare_zone_id
  value   = "off"
}

resource "cloudflare_argo_tiered_caching" "this" {
  zone_id = var.cloudflare_zone_id
  value   = "off"
}

resource "cloudflare_leaked_credential_check" "this" {
  zone_id = var.cloudflare_zone_id
  enabled = false
}

resource "cloudflare_email_routing_settings" "this" {
  zone_id            = var.cloudflare_zone_id
  support_subaddress = false
}
