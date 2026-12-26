locals {
  region_tlds = {
    AP = "asia"
    AU = "com.au"
    CA = "ca"
    EU = "eu"
    NA = "com"
    SG = "sg"
  }
  pingone_auth_tld              = local.region_tlds[var.pingone_region_code]
  expected_pingone_callback_uri = "https://auth.pingone.${local.pingone_auth_tld}/${var.environment_id}/rp/callback/openid_connect"

  discovery_endpoint     = "${var.pass23_auth_origin}/.well-known/openid-configuration"
  authorization_endpoint = "${var.pass23_auth_origin}/oidc/authorize"
  token_endpoint         = "${var.pass23_auth_origin}/oidc/token"
  userinfo_endpoint      = "${var.pass23_auth_origin}/oidc/userinfo"
  jwks_endpoint          = "${var.pass23_auth_origin}/.well-known/oidc-jwks.json"
}

resource "pingone_identity_provider" "pass23" {
  environment_id             = var.environment_id
  name                       = var.name
  description                = var.description
  enabled                    = var.enabled
  registration_population_id = var.registration_population_id

  openid_connect = {
    client_id                              = var.pass23_client_id
    client_secret                          = var.pass23_client_secret
    discovery_endpoint                     = local.discovery_endpoint
    issuer                                 = var.pass23_auth_origin
    authorization_endpoint                 = local.authorization_endpoint
    token_endpoint                         = local.token_endpoint
    userinfo_endpoint                      = local.userinfo_endpoint
    jwks_endpoint                          = local.jwks_endpoint
    token_endpoint_auth_method             = var.token_endpoint_auth_method
    scopes                                 = var.oidc_scopes
    pkce_method                            = var.pkce_method
    external_idp_account_linking_attribute = var.external_idp_account_linking_attribute
  }
}

resource "pingone_identity_provider_attribute" "claims" {
  for_each = var.attribute_mappings

  environment_id       = var.environment_id
  identity_provider_id = pingone_identity_provider.pass23.id
  name                 = each.value.name
  value                = each.value.value
  update               = each.value.update
}
