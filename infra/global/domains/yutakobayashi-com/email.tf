resource "cloudflare_email_routing_catch_all" "this" {
  zone_id = var.cloudflare_zone_id

  actions = [{
    type  = "worker"
    value = ["core"]
  }]

  matchers = [{
    type = "all"
  }]

  enabled = true

  # The API returns an empty name; leaving it unset shows an in-place update on every plan.
  name = ""
}

# Onboarding a domain that has no _dmarc record makes Cloudflare publish
# "v=DMARC1; p=reject;", which rejects mail sent as that domain from any other server.
# Before adding a domain here, list every service that sends as it and declare its
# _dmarc record in main.tf first. Cloudflare creates and owns the cf-bounce MX, SPF,
# and DKIM records; they are not managed here.

# Each service sends mail from its own subdomain so that inbox providers track its
# deliverability reputation separately.
resource "cloudflare_email_sending_subdomain" "service" {
  for_each = toset([
    "fedi", # Mastodon
    "git",  # Gitea
  ])

  zone_id = var.cloudflare_zone_id
  name    = "${each.key}.yutakobayashi.com"
}

# Personal mail sent as @yutakobayashi.com.
resource "cloudflare_email_sending_subdomain" "apex" {
  zone_id = var.cloudflare_zone_id
  name    = "yutakobayashi.com"
}
