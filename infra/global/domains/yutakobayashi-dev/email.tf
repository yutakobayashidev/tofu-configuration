# Send personal mail as hi@yutakobayashi.dev from Gmail ("Send mail as" over SMTP).
# Gmail removes "Send as" for third-party addresses in January 2027, so this is
# temporary. Onboarding made Cloudflare publish _dmarc with p=reject (declared in
# main.tf), so mail sent as @yutakobayashi.dev from any other server is rejected.
# Cloudflare creates and owns the cf-bounce MX, SPF, and DKIM records.
resource "cloudflare_email_sending_subdomain" "apex" {
  zone_id = var.cloudflare_zone_id
  name    = "yutakobayashi.dev"
}
