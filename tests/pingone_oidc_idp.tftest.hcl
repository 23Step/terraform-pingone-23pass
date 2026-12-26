mock_provider "pingone" {
  mock_resource "pingone_identity_provider" {
    defaults = {
      id = "44444444-4444-4444-4444-444444444444"
    }
  }
}

run "pingone_oidc_idp_defaults" {
  command = apply

  module {
    source = "./modules/pingone-oidc-idp"
  }

  variables {
    environment_id       = "11111111-1111-1111-1111-111111111111"
    pingone_region_code  = "AU"
    pass23_client_id     = "pass23-client-test"
    pass23_client_secret = "pass23-secret-test"
  }

  assert {
    condition     = pingone_identity_provider.pass23.openid_connect.issuer == "https://auth.23pass.com"
    error_message = "External OIDC IdP issuer must target https://auth.23pass.com."
  }

  assert {
    condition     = pingone_identity_provider.pass23.openid_connect.discovery_endpoint == "https://auth.23pass.com/.well-known/openid-configuration"
    error_message = "External OIDC IdP discovery_endpoint must target https://auth.23pass.com/.well-known/openid-configuration."
  }

  assert {
    condition     = pingone_identity_provider.pass23.openid_connect.pkce_method == "S256"
    error_message = "External OIDC IdP must enforce pkce_method = S256."
  }

  assert {
    condition     = pingone_identity_provider.pass23.openid_connect.token_endpoint_auth_method == "CLIENT_SECRET_BASIC"
    error_message = "External OIDC IdP must default to CLIENT_SECRET_BASIC."
  }

  assert {
    condition     = contains(pingone_identity_provider.pass23.openid_connect.scopes, "openid") && contains(pingone_identity_provider.pass23.openid_connect.scopes, "pass23:assurance")
    error_message = "External OIDC IdP must request openid and pass23:assurance scopes."
  }

  assert {
    condition     = length(pingone_identity_provider_attribute.claims) == 0
    error_message = "Expected zero attribute mappings when attribute_mappings is omitted."
  }

  assert {
    condition     = output.pass23_setup_summary.expected_pingone_callback_uri == "https://auth.pingone.com.au/11111111-1111-1111-1111-111111111111/rp/callback/openid_connect"
    error_message = "Expected AU PingOne RP callback URI."
  }
}

run "pingone_oidc_idp_with_attribute_mappings_and_na_region" {
  command = apply

  module {
    source = "./modules/pingone-oidc-idp"
  }

  variables {
    environment_id       = "11111111-1111-1111-1111-111111111111"
    pingone_region_code  = "NA"
    pass23_client_id     = "pass23-client-test"
    pass23_client_secret = "pass23-secret-test"
    attribute_mappings = {
      kyc_strength = {
        name   = "pass23KycStrength"
        value  = "$${providerAttributes.kyc_strength}"
        update = "ALWAYS"
      }
      country = {
        name   = "pass23Country"
        value  = "$${providerAttributes.country}"
        update = "EMPTY_ONLY"
      }
    }
  }

  assert {
    condition     = length(pingone_identity_provider_attribute.claims) == 2
    error_message = "Expected 2 pingone_identity_provider_attribute resources."
  }

  assert {
    condition     = pingone_identity_provider_attribute.claims["kyc_strength"].name == "pass23KycStrength" && pingone_identity_provider_attribute.claims["kyc_strength"].update == "ALWAYS"
    error_message = "Expected kyc_strength mapping with update = ALWAYS."
  }

  assert {
    condition     = pingone_identity_provider_attribute.claims["country"].name == "pass23Country" && pingone_identity_provider_attribute.claims["country"].update == "EMPTY_ONLY"
    error_message = "Expected country mapping with update = EMPTY_ONLY."
  }

  assert {
    condition     = output.pass23_setup_summary.expected_pingone_callback_uri == "https://auth.pingone.com/11111111-1111-1111-1111-111111111111/rp/callback/openid_connect"
    error_message = "Expected NA PingOne RP callback URI using auth.pingone.com."
  }
}

run "pingone_oidc_idp_rejects_invalid_region" {
  command = plan

  module {
    source = "./modules/pingone-oidc-idp"
  }

  variables {
    environment_id       = "11111111-1111-1111-1111-111111111111"
    pingone_region_code  = "ZZ"
    pass23_client_id     = "pass23-client-test"
    pass23_client_secret = "pass23-secret-test"
  }

  expect_failures = [
    var.pingone_region_code,
  ]
}
