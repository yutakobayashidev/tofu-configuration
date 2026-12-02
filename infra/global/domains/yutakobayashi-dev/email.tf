# Send personal mail as hi@yutakobayashi.dev from Gmail ("Send mail as" over SMTP).
# Gmail removes "Send as" for third-party addresses in January 2027, so this is
# temporary. Cloudflare creates the cf-bounce MX, SPF, and DKIM records and a _dmarc
# record for the domain; they are not managed here.
resource "cloudflare_email_sending_subdomain" "apex" {
  zone_id = var.cloudflare_zone_id
  name    = "yutakobayashi.dev"
}
