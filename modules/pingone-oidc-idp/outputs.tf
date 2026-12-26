output "identity_provider_id" {
  description = "PingOne Identity Provider ID (UUID) of the created 23Pass external OIDC IdP."
  value       = pingone_identity_provider.pass23.id
}

output "pass23_setup_summary" {
  description = "Summary of the configured 23Pass external OIDC Identity Provider endpoints and callback URI."
  value = {
    environment_id                = var.environment_id
    identity_provider_id          = pingone_identity_provider.pass23.id
    identity_provider_name        = pingone_identity_provider.pass23.name
    expected_pingone_callback_uri = local.expected_pingone_callback_uri
    pass23_client_id              = var.pass23_client_id
    pass23_auth_origin            = var.pass23_auth_origin
    discovery_endpoint            = local.discovery_endpoint
    authorization_endpoint        = local.authorization_endpoint
    token_endpoint                = local.token_endpoint
    userinfo_endpoint             = local.userinfo_endpoint
    jwks_endpoint                 = local.jwks_endpoint
    token_endpoint_auth_method    = var.token_endpoint_auth_method
    pkce_method                   = var.pkce_method
    scopes                        = sort(tolist(var.oidc_scopes))
    mapped_attributes             = keys(var.attribute_mappings)
  }
}
