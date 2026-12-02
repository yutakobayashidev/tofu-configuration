# Zone-level settings. Both domains use Cloudflare Registrar, which publishes the
# DNSSEC DS record at the registry automatically.

resource "cloudflare_zone_dnssec" "this" {
  zone_id = var.cloudflare_zone_id
  status  = "active"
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

resource "cloudflare_bot_management" "this" {
  zone_id    = var.cloudflare_zone_id
  fight_mode = false
}

resource "cloudflare_total_tls" "this" {
  zone_id = var.cloudflare_zone_id
  enabled = false
}
