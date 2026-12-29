terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.18"
    }
  }
}

locals {
  zone_id = var.cloudflare_zone_id
  records = {
    mastodon_a = {
      content = var.mastodon_ip
      name    = "fedi.yutakobayashi.com"
      proxied = true
      type    = "A"
    }
    git = {
      content = "${cloudflare_zero_trust_tunnel_cloudflared.b450m_pro4.id}.cfargotunnel.com"
      name    = "git.yutakobayashi.com"
      proxied = true
      type    = "CNAME"
    }
    git_ssh = {
      content = "${cloudflare_zero_trust_tunnel_cloudflared.b450m_pro4.id}.cfargotunnel.com"
      name    = "git-ssh.yutakobayashi.com"
      proxied = true
      type    = "CNAME"
    }
    niks3 = {
      content = "${cloudflare_zero_trust_tunnel_cloudflared.b450m_pro4.id}.cfargotunnel.com"
      name    = "niks3.yutakobayashi.com"
      proxied = true
      type    = "CNAME"
    }
    nostr = {
      content = "${cloudflare_zero_trust_tunnel_cloudflared.b450m_pro4.id}.cfargotunnel.com"
      name    = "nostr.yutakobayashi.com"
      proxied = true
      type    = "CNAME"
    }
    sts = {
      comment = "Octo STS on B450M-Pro4 (dotnix)"
      content = "${cloudflare_zero_trust_tunnel_cloudflared.b450m_pro4.id}.cfargotunnel.com"
      name    = "sts.yutakobayashi.com"
      proxied = true
      type    = "CNAME"
    }
    tag = {
      content = "${cloudflare_zero_trust_tunnel_cloudflared.b450m_pro4.id}.cfargotunnel.com"
      name    = "tag.yutakobayashi.com"
      proxied = true
      type    = "CNAME"
    }
    id = {
      comment = "Pocket ID on B450M-Pro4; ingress managed by dotnix"
      content = "${cloudflare_zero_trust_tunnel_cloudflared.b450m_pro4.id}.cfargotunnel.com"
      name    = "id.yutakobayashi.com"
      proxied = true
      type    = "CNAME"
    }
    bluesky = {
      comment = "Bluesky"
      content = "\"did=did:plc:vbnh7xdksftiiad7b2la4jqe\""
      name    = "_atproto.yutakobayashi.com"
      proxied = false
      type    = "TXT"
    }
    ses_mail_from_mx = {
      content  = "feedback-smtp.ap-northeast-1.amazonses.com"
      name     = "send.yutakobayashi.com"
      priority = 10
      proxied  = false
      ttl      = 3600
      type     = "MX"
    }
    ses_mail_from_spf = {
      content = "\"v=spf1 include:amazonses.com ~all\""
      name    = "send.yutakobayashi.com"
      proxied = false
      ttl     = 3600
      type    = "TXT"
    }
    letsencrypt = {
      data = {
        flags = 0
        tag   = "issue"
        value = "letsencrypt.org"
      }
      name    = "yutakobayashi.com"
      proxied = false
      type    = "CAA"
    }
    resend_dkim = {
      content = "\"p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDFRap4FHOA66lWS2sOqb4umU/3d20PZVnOTMdFFQ4D6myval+cBLORQODY+2MAy+JLmS4ahxIT7Qf3K8yDYWFm+OSVLTSnVsUOflbubzGmNjPW3vpA/os9ywpLOFK+7DGzei0R5tXVwaTzKEc30T4Y3CMCtdBt+MJC/9ztOrTS9wIDAQAB\""
      name    = "resend._domainkey.yutakobayashi.com"
      proxied = false
      ttl     = 3600
      type    = "TXT"
    }
    # rua is Cloudflare DMARC Management, enabled in the dashboard.
    dmarc = {
      content = "\"v=DMARC1; p=reject; rua=mailto:ace1a5fb77eb4ce0a70e8f5d47dcff27@dmarc-reports.cloudflare.net;\""
      name    = "_dmarc.yutakobayashi.com"
      proxied = false
      type    = "TXT"
    }
    # Cloudflare Email Sending published these when fedi. and git. were onboarded.
    dmarc_fedi = {
      content = "\"v=DMARC1; p=reject;\""
      name    = "_dmarc.fedi.yutakobayashi.com"
      proxied = false
      type    = "TXT"
    }
    dmarc_git = {
      content = "\"v=DMARC1; p=reject;\""
      name    = "_dmarc.git.yutakobayashi.com"
      proxied = false
      type    = "TXT"
    }
    email_routing_mx1 = {
      content  = "route1.mx.cloudflare.net"
      name     = "yutakobayashi.com"
      priority = 18
      proxied  = false
      type     = "MX"
    }
    email_routing_mx2 = {
      content  = "route2.mx.cloudflare.net"
      name     = "yutakobayashi.com"
      priority = 64
      proxied  = false
      type     = "MX"
    }
    email_routing_mx3 = {
      content  = "route3.mx.cloudflare.net"
      name     = "yutakobayashi.com"
      priority = 93
      proxied  = false
      type     = "MX"
    }
    cloudflare_dkim = {
      content = "\"v=DKIM1; h=sha256; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAiweykoi+o48IOGuP7GR3X0MOExCUDY/BCRHoWBnh3rChl7WhdyCxW3jgq1daEjPPqoi7sJvdg5hEQVsgVRQP4DcnQDVjGMbASQtrY4WmB1VebF+RPJB2ECPsEDTpeiI5ZyUAwJaVX7r6bznU67g7LvFq35yIo4sdlmtZGV+i0H4cpYH9+3JJ78k\" \"m4KXwaf9xUJCWF6nxeD+qG6Fyruw1Qlbds2r85U9dkNDVAS3gioCvELryh1TxKGiVTkg4wqHTyHfWsp7KD3WQHYJn0RyfJJu6YEmL77zonn7p2SRMvTMP3ZEXibnC9gz3nnhR6wcYL8Q7zXypKTMD58bTixDSJwIDAQAB\""
      name    = "cf2024-1._domainkey.yutakobayashi.com"
      proxied = false
      type    = "TXT"
    }
    cloudflare_spf = {
      content = "\"v=spf1 include:_spf.mx.cloudflare.net ~all\""
      name    = "yutakobayashi.com"
      proxied = false
      type    = "TXT"
    }
  }
}

# fedi-files CNAME is auto-managed by R2 custom domain (module.mastodon_media)
# nix-cache CNAME is auto-managed by R2 custom domain (module.nix_cache)

# Cloudflare Tunnel for B450M-Pro4
resource "cloudflare_zero_trust_tunnel_cloudflared" "b450m_pro4" {
  account_id    = var.cloudflare_account_id
  name          = "B450M-Pro4"
  tunnel_secret = var.tunnel_secret
}

resource "cloudflare_dns_record" "record" {
  for_each = local.records
  zone_id  = local.zone_id
  comment  = try(each.value.comment, null)
  content  = try(each.value.content, null)
  data     = try(each.value.data, null)
  name     = each.value.name
  priority = try(each.value.priority, null)
  proxied  = each.value.proxied
  ttl      = try(each.value.ttl, 1)
  type     = each.value.type
}
