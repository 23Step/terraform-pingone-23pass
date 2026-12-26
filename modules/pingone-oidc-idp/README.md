# PingOne External OIDC Identity Provider — 23Pass Verified 3FA

Configures **23Pass** (`https://auth.23pass.com`) as an **External OpenID Connect Identity Provider** (`pingone_identity_provider`) in **PingOne** with PKCE `S256`, `CLIENT_SECRET_BASIC`, and `openid profile pass23:assurance` scopes, plus optional `pingone_identity_provider_attribute` mappings for verified claims (`kyc_strength`, `country`, `kyc_lane`, `hardware_key_verified`).

## Usage

```hcl
module "pingone_oidc_idp" {
  source  = "23Step/23pass/pingone//modules/pingone-oidc-idp"
  version = "~> 1.0"

  environment_id       = var.pingone_environment_id
  pingone_region_code  = "AU"
  pass23_client_id     = var.pass23_client_id
  pass23_client_secret = var.pass23_client_secret

  # Optional: map 23Pass assurance claims to custom PingOne user schema attributes
  attribute_mappings = {
    kyc_strength = {
      name   = "pass23KycStrength"
      value  = "$${providerAttributes.kyc_strength}"
      update = "ALWAYS"
    }
    country = {
      name   = "pass23Country"
      value  = "$${providerAttributes.country}"
      update = "ALWAYS"
    }
  }
}
```

Register `module.pingone_oidc_idp.pass23_setup_summary.expected_pingone_callback_uri` (`https://auth.pingone.com.au/<environment_id>/rp/callback/openid_connect` for AU tenants) as an allowed Redirect URI on your **23Pass OIDC 3FA Provider** client.
