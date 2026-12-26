module "pingone_sso" {
  source = "./modules/pingone-sso"
  count  = var.enable_pingone_sso ? 1 : 0

  environment_id             = var.environment_id
  pingone_region_code        = var.pingone_region_code
  org_slug                   = var.sso_org_slug
  display_name               = var.sso_display_name
  description                = var.sso_description
  enabled                    = var.sso_enabled
  hidden_from_app_portal     = var.sso_hidden_from_app_portal
  protocol                   = var.sso_protocol
  pass23_app_origin          = var.sso_pass23_app_origin
  grant_openid_scopes        = var.sso_grant_openid_scopes
  oidc_grant_scope_names     = var.sso_oidc_grant_scope_names
  oidc_groups_claim_name     = var.sso_oidc_groups_claim_name
  saml_groups_attribute_name = var.sso_saml_groups_attribute_name
  saml_assertion_duration    = var.sso_saml_assertion_duration
  saml_idp_signing_key_id    = var.sso_saml_idp_signing_key_id
  saml_signing_algorithm     = var.sso_saml_signing_algorithm
  create_rbac_groups         = var.sso_create_rbac_groups
  rbac_group_population_id   = var.sso_rbac_group_population_id
}

module "pingone_oidc_idp" {
  source = "./modules/pingone-oidc-idp"
  count  = var.enable_pingone_oidc_idp ? 1 : 0

  environment_id                         = var.environment_id
  pingone_region_code                    = var.pingone_region_code
  name                                   = var.idp_name
  description                            = var.idp_description
  enabled                                = var.idp_enabled
  registration_population_id             = var.idp_registration_population_id
  pass23_auth_origin                     = var.idp_pass23_auth_origin
  pass23_client_id                       = var.idp_pass23_client_id
  pass23_client_secret                   = var.idp_pass23_client_secret
  oidc_scopes                            = var.idp_oidc_scopes
  token_endpoint_auth_method             = var.idp_token_endpoint_auth_method
  pkce_method                            = var.idp_pkce_method
  external_idp_account_linking_attribute = var.idp_external_account_linking_attribute
  attribute_mappings                     = var.idp_attribute_mappings
}
