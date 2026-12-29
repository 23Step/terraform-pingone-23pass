locals {
  effective_display_name = coalesce(var.display_name, "23Pass (${var.org_slug})")

  region_tlds = {
    AP = "asia"
    AU = "com.au"
    CA = "ca"
    EU = "eu"
    NA = "com"
    SG = "sg"
  }
  pingone_auth_tld = local.region_tlds[var.pingone_region_code]
  oidc_issuer_url  = "https://auth.pingone.${local.pingone_auth_tld}/${var.environment_id}/as"

  oidc_redirect_uri = "${var.pass23_app_origin}/api/auth/dashboard/sso/oidc/callback"
  oidc_initiate_uri = "${var.pass23_app_origin}/api/auth/dashboard/sso/oidc/start?org=${var.org_slug}"
  logout_url        = "${var.pass23_app_origin}/admin"
  direct_sso_url    = "${var.pass23_app_origin}/admin?org=${var.org_slug}"

  saml_entity_id = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/metadata/${var.org_slug}"
  saml_acs_url   = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/acs/${var.org_slug}"
  saml_start_url = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/start?org=${var.org_slug}"
  scim_base_url  = "${var.pass23_app_origin}/api/scim/v2"

  # Complete 15 canonical RBAC v2 groups for 23Pass, 23Verify, 23Vault, and 23AML.
  rbac_groups = {
    owner = {
      name        = "23pass-owners"
      description = "Full 23Pass, 23Verify, and 23Vault organisation owner access."
    }
    admin = {
      name        = "23pass-admins"
      description = "Full 23Pass product and team operations administrator access."
    }
    developer = {
      name        = "23pass-developers"
      description = "Configure projects, Site Guard routes, SDK/API keys, Identity, Login/OIDC, and Identity Lab."
    }
    identity_operator = {
      name        = "23pass-identity-operators"
      description = "Operate 23Pass Identity KYC verification sessions and webhook replays without secret key access."
    }
    auditor = {
      name        = "23pass-auditors"
      description = "Read-only compliance access to Audit Logs, Cyber Insurance packs, Monitor PDFs, and team roster."
    }
    sso_admin = {
      name        = "23pass-sso-admins"
      description = "Manage Enterprise SSO rollout, SAML certs, workspace login policy, OIDC apps, and non-privileged group mappings."
    }
    billing_admin = {
      name        = "23pass-billing-admins"
      description = "Manage subscriptions, payment methods, GST invoices, and ecosystem add-on tiers."
    }
    billing_viewer = {
      name        = "23pass-billing-viewers"
      description = "Read-only visibility into subscriptions, monthly usage, GST cost estimates, and Partner Fleet billing."
    }
    member = {
      name        = "23pass-members"
      description = "Standard read-only 23Pass workspace member access (secret keys and PII redacted)."
    }
    verify_admin = {
      name        = "23pass-verify-admins"
      description = "Administer 23Verify helpdesk caller verification and identity checks."
    }
    verify_viewer = {
      name        = "23pass-verify-viewers"
      description = "Read-only auditor access to 23Verify verification logs and reports."
    }
    vault_admin = {
      name        = "23pass-vault-admins"
      description = "Administer 23Vault zero-knowledge document rooms and access policies."
    }
    vault_viewer = {
      name        = "23pass-vault-viewers"
      description = "Read-only access to authorised 23Vault document rooms."
    }
    aml_admin = {
      name        = "23pass-aml-admins"
      description = "Administer 23AML compliance checks, DVS workflows, and AUSTRAC reporting."
    }
    aml_viewer = {
      name        = "23pass-aml-viewers"
      description = "Read-only auditor access to 23AML compliance cases and reports."
    }
  }
}

# ---------------------------------------------------------------------------
# OIDC Application (protocol = "oidc")
# ---------------------------------------------------------------------------

resource "pingone_application" "oidc" {
  count = var.protocol == "oidc" ? 1 : 0

  environment_id         = var.environment_id
  name                   = local.effective_display_name
  description            = var.description
  enabled                = var.enabled
  hidden_from_app_portal = var.hidden_from_app_portal

  oidc_options = {
    type                       = "WEB_APP"
    grant_types                = ["AUTHORIZATION_CODE"]
    response_types             = ["CODE"]
    token_endpoint_auth_method = "CLIENT_SECRET_BASIC"
    pkce_enforcement           = "S256_REQUIRED"
    redirect_uris              = [local.oidc_redirect_uri]
    post_logout_redirect_uris  = [local.logout_url]
    initiate_login_uri         = local.oidc_initiate_uri
    home_page_url              = local.direct_sso_url
  }
}

data "pingone_resource_scope" "openid" {
  for_each = var.protocol == "oidc" && var.grant_openid_scopes ? var.oidc_grant_scope_names : toset([])

  environment_id = var.environment_id
  resource_type  = "OPENID_CONNECT"
  name           = each.value
}

resource "pingone_application_resource_grant" "openid" {
  count = var.protocol == "oidc" && var.grant_openid_scopes && length(var.oidc_grant_scope_names) > 0 ? 1 : 0

  environment_id = var.environment_id
  application_id = pingone_application.oidc[0].id
  resource_type  = "OPENID_CONNECT"
  scopes         = [for scope in data.pingone_resource_scope.openid : scope.id]
}

resource "pingone_application_attribute_mapping" "oidc_email" {
  count = var.protocol == "oidc" ? 1 : 0

  environment_id        = var.environment_id
  application_id        = pingone_application.oidc[0].id
  name                  = "email"
  value                 = "$${user.email}"
  required              = true
  oidc_id_token_enabled = true
  oidc_userinfo_enabled = true
}

resource "pingone_application_attribute_mapping" "oidc_groups" {
  count = var.protocol == "oidc" ? 1 : 0

  environment_id        = var.environment_id
  application_id        = pingone_application.oidc[0].id
  name                  = var.oidc_groups_claim_name
  value                 = "$${user.memberOfGroupNames}"
  oidc_id_token_enabled = true
  oidc_userinfo_enabled = true
}

# ---------------------------------------------------------------------------
# SAML 2.0 Application (protocol = "saml")
# ---------------------------------------------------------------------------

resource "pingone_application" "saml" {
  count = var.protocol == "saml" ? 1 : 0

  environment_id         = var.environment_id
  name                   = local.effective_display_name
  description            = var.description
  enabled                = var.enabled
  hidden_from_app_portal = var.hidden_from_app_portal

  saml_options = {
    sp_entity_id             = local.saml_entity_id
    acs_urls                 = [local.saml_acs_url]
    assertion_duration       = var.saml_assertion_duration
    assertion_signed_enabled = true
    response_is_signed       = true
    nameid_format            = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress"
    home_page_url            = local.direct_sso_url
    default_target_url       = local.direct_sso_url

    idp_signing_key = {
      algorithm = var.saml_signing_algorithm
      key_id    = var.saml_idp_signing_key_id
    }
  }

  lifecycle {
    precondition {
      condition     = var.saml_idp_signing_key_id != null ? length(trimspace(var.saml_idp_signing_key_id)) > 0 : false
      error_message = "saml_idp_signing_key_id must be provided when protocol = \"saml\"."
    }
  }
}

resource "pingone_application_attribute_mapping" "saml_subject" {
  count = var.protocol == "saml" ? 1 : 0

  environment_id          = var.environment_id
  application_id          = pingone_application.saml[0].id
  name                    = "saml_subject"
  value                   = "$${user.email}"
  required                = true
  saml_subject_nameformat = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress"
}

resource "pingone_application_attribute_mapping" "saml_email" {
  count = var.protocol == "saml" ? 1 : 0

  environment_id = var.environment_id
  application_id = pingone_application.saml[0].id
  name           = "email"
  value          = "$${user.email}"
  required       = true
}

resource "pingone_application_attribute_mapping" "saml_groups" {
  count = var.protocol == "saml" ? 1 : 0

  environment_id = var.environment_id
  application_id = pingone_application.saml[0].id
  name           = var.saml_groups_attribute_name
  value          = "$${user.memberOfGroupNames}"
}

# ---------------------------------------------------------------------------
# Optional 9 Standard RBAC PingOne Groups
# ---------------------------------------------------------------------------

resource "pingone_group" "rbac" {
  for_each = var.create_rbac_groups ? local.rbac_groups : {}

  environment_id = var.environment_id
  name           = each.value.name
  description    = each.value.description
  population_id  = var.rbac_group_population_id
}
