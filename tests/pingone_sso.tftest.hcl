mock_provider "pingone" {
  mock_resource "pingone_application" {
    defaults = {
      id = "33333333-3333-3333-3333-333333333333"
    }
  }

  mock_data "pingone_resource_scope" {
    defaults = {
      id = "55555555-5555-5555-5555-555555555555"
    }
  }
}

run "pingone_sso_oidc_mode" {
  command = apply

  module {
    source = "./modules/pingone-sso"
  }

  variables {
    environment_id      = "11111111-1111-1111-1111-111111111111"
    pingone_region_code = "AU"
    org_slug            = "acme-au"
    protocol            = "oidc"
    create_rbac_groups  = true
  }

  assert {
    condition     = length(pingone_application.oidc) == 1 && length(pingone_application.saml) == 0
    error_message = "OIDC mode must create exactly one OIDC pingone_application and zero SAML applications."
  }

  assert {
    condition     = pingone_application.oidc[0].oidc_options.type == "WEB_APP"
    error_message = "PingOne OIDC app must use type = WEB_APP."
  }

  assert {
    condition     = contains(pingone_application.oidc[0].oidc_options.grant_types, "AUTHORIZATION_CODE")
    error_message = "PingOne OIDC app must use AUTHORIZATION_CODE grant type."
  }

  assert {
    condition     = pingone_application.oidc[0].oidc_options.pkce_enforcement == "S256_REQUIRED"
    error_message = "PingOne OIDC app must enforce pkce_enforcement = S256_REQUIRED."
  }

  assert {
    condition     = contains(pingone_application.oidc[0].oidc_options.redirect_uris, "https://app.23pass.com.au/api/auth/dashboard/sso/oidc/callback")
    error_message = "PingOne OIDC app must include exact 23Pass callback URI."
  }

  assert {
    condition     = contains(pingone_application.oidc[0].oidc_options.post_logout_redirect_uris, "https://app.23pass.com.au/admin")
    error_message = "PingOne OIDC app must include exact 23Pass logout URI."
  }

  assert {
    condition     = pingone_application.oidc[0].oidc_options.initiate_login_uri == "https://app.23pass.com.au/api/auth/dashboard/sso/oidc/start?org=acme-au"
    error_message = "PingOne OIDC app must configure exact 23Pass initiate login URI."
  }

  assert {
    condition     = length(pingone_application_attribute_mapping.oidc_groups) == 1 && pingone_application_attribute_mapping.oidc_groups[0].name == "groups" && pingone_application_attribute_mapping.oidc_groups[0].value == "$${user.memberOfGroupNames}"
    error_message = "PingOne OIDC app must map groups from $${user.memberOfGroupNames}."
  }

  assert {
    condition     = length(pingone_application_resource_grant.openid) == 1
    error_message = "PingOne OIDC app must grant OpenID Connect scopes by default."
  }

  assert {
    condition     = length(pingone_group.rbac) == 15
    error_message = "Expected exactly 15 RBAC PingOne groups."
  }

  assert {
    condition = toset([for _, g in pingone_group.rbac : g.name]) == toset([
      "23pass-owners",
      "23pass-admins",
      "23pass-developers",
      "23pass-identity-operators",
      "23pass-auditors",
      "23pass-sso-admins",
      "23pass-billing-admins",
      "23pass-billing-viewers",
      "23pass-members",
      "23pass-verify-admins",
      "23pass-verify-viewers",
      "23pass-vault-admins",
      "23pass-vault-viewers",
      "23pass-aml-admins",
      "23pass-aml-viewers",
    ])
    error_message = "Created PingOne RBAC groups must exactly match the 15 canonical 23Pass, 23Verify, 23Vault, and 23AML group names."
  }
}

run "pingone_sso_saml_mode" {
  command = apply

  module {
    source = "./modules/pingone-sso"
  }

  variables {
    environment_id          = "11111111-1111-1111-1111-111111111111"
    pingone_region_code     = "AU"
    org_slug                = "acme-au"
    protocol                = "saml"
    saml_idp_signing_key_id = "22222222-2222-2222-2222-222222222222"
    create_rbac_groups      = false
  }

  assert {
    condition     = length(pingone_application.saml) == 1 && length(pingone_application.oidc) == 0
    error_message = "SAML mode must create exactly one SAML pingone_application and zero OIDC applications."
  }

  assert {
    condition     = pingone_application.saml[0].saml_options.sp_entity_id == "https://app.23pass.com.au/api/auth/dashboard/sso/saml/metadata/acme-au"
    error_message = "SAML app must configure exact 23Pass SP Entity ID."
  }

  assert {
    condition     = contains(pingone_application.saml[0].saml_options.acs_urls, "https://app.23pass.com.au/api/auth/dashboard/sso/saml/acs/acme-au")
    error_message = "SAML app must configure exact 23Pass ACS URL."
  }

  assert {
    condition     = pingone_application.saml[0].saml_options.assertion_signed_enabled == true && pingone_application.saml[0].saml_options.response_is_signed == true
    error_message = "SAML app must sign both assertions and responses."
  }

  assert {
    condition     = pingone_application.saml[0].saml_options.idp_signing_key.algorithm == "SHA256withRSA"
    error_message = "SAML app must default to SHA256withRSA signing algorithm."
  }

  assert {
    condition     = length(pingone_application_attribute_mapping.saml_subject) == 1 && length(pingone_application_attribute_mapping.saml_email) == 1 && length(pingone_application_attribute_mapping.saml_groups) == 1
    error_message = "SAML app must create saml_subject, email, and groups attribute mappings."
  }

  assert {
    condition     = length(pingone_group.rbac) == 0 && output.oidc_client_id == null
    error_message = "SAML mode with create_rbac_groups = false must create zero groups and output null oidc_client_id."
  }
}

run "pingone_sso_saml_requires_signing_key" {
  command = plan

  module {
    source = "./modules/pingone-sso"
  }

  variables {
    environment_id = "11111111-1111-1111-1111-111111111111"
    org_slug       = "acme-au"
    protocol       = "saml"
  }

  expect_failures = [
    pingone_application.saml,
  ]
}

run "pingone_sso_rejects_invalid_environment_uuid" {
  command = plan

  module {
    source = "./modules/pingone-sso"
  }

  variables {
    environment_id = "not-a-uuid"
    org_slug       = "acme-au"
    protocol       = "oidc"
  }

  expect_failures = [
    var.environment_id,
  ]
}
