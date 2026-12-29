mock_provider "pingone" {
  mock_resource "pingone_application" {
    defaults = {
      id = "33333333-3333-3333-3333-333333333333"
    }
  }

  mock_resource "pingone_identity_provider" {
    defaults = {
      id = "44444444-4444-4444-4444-444444444444"
    }
  }

  mock_data "pingone_resource_scope" {
    defaults = {
      id = "55555555-5555-5555-5555-555555555555"
    }
  }
}

run "root_disabled_defaults" {
  command = apply

  variables {
    environment_id          = "11111111-1111-1111-1111-111111111111"
    enable_pingone_sso      = false
    enable_pingone_oidc_idp = false
  }

  assert {
    condition     = output.pingone_sso == null
    error_message = "Expected pingone_sso output to be null when enable_pingone_sso = false."
  }

  assert {
    condition     = output.pingone_oidc_idp == null
    error_message = "Expected pingone_oidc_idp output to be null when enable_pingone_oidc_idp = false."
  }
}

run "root_combined_oidc_sso_and_external_idp" {
  command = apply

  variables {
    environment_id           = "11111111-1111-1111-1111-111111111111"
    pingone_region_code      = "AU"
    enable_pingone_sso       = true
    sso_org_slug             = "acme-au"
    sso_protocol             = "oidc"
    sso_create_rbac_groups   = true
    enable_pingone_oidc_idp  = true
    idp_pass23_client_id     = "pass23-pingone-client"
    idp_pass23_client_secret = "pass23-pingone-secret"
  }

  assert {
    condition     = output.pingone_sso != null
    error_message = "Expected pingone_sso output to be populated when enable_pingone_sso = true."
  }

  assert {
    condition     = length(output.pingone_sso.rbac_group_ids) == 15
    error_message = "Expected all 15 RBAC groups to be created by default."
  }

  assert {
    condition     = output.pingone_sso.pass23_sso_endpoints.pingone_oidc_issuer == "https://auth.pingone.com.au/11111111-1111-1111-1111-111111111111/as"
    error_message = "Expected Australian PingOne OIDC issuer URL."
  }

  assert {
    condition     = output.pingone_sso.pass23_sso_endpoints.oidc_redirect_uri == "https://app.23pass.com.au/api/auth/dashboard/sso/oidc/callback"
    error_message = "Expected exact 23Pass OIDC redirect URI."
  }

  assert {
    condition     = output.pingone_oidc_idp != null
    error_message = "Expected pingone_oidc_idp output to be populated when enable_pingone_oidc_idp = true."
  }

  assert {
    condition     = output.pingone_oidc_idp.pass23_setup_summary.expected_pingone_callback_uri == "https://auth.pingone.com.au/11111111-1111-1111-1111-111111111111/rp/callback/openid_connect"
    error_message = "Expected Australian PingOne external OIDC callback URI."
  }
}
