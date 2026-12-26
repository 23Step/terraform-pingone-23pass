output "application_id" {
  description = "PingOne Application ID (UUID) of the created 23Pass OIDC or SAML application."
  value       = var.protocol == "oidc" ? pingone_application.oidc[0].id : pingone_application.saml[0].id
}

output "oidc_client_id" {
  description = "PingOne OIDC Client ID to paste into 23Pass Dashboard -> Enterprise SSO (null when protocol = \"saml\")."
  value       = var.protocol == "oidc" ? pingone_application.oidc[0].oidc_options.client_id : null
}

output "rbac_group_ids" {
  description = "Map of standard 23Pass, 23Verify, and 23Vault RBAC group names to their PingOne group IDs."
  value       = { for _, g in pingone_group.rbac : g.name => g.id }
}

output "pass23_sso_endpoints" {
  description = "23Pass SSO, PingOne issuer, and SCIM 2.0 endpoints configured for this organisation."
  value = {
    protocol              = var.protocol
    pingone_oidc_issuer   = local.oidc_issuer_url
    direct_sso_url        = local.direct_sso_url
    oidc_redirect_uri     = local.oidc_redirect_uri
    oidc_post_logout_uri  = local.logout_url
    oidc_initiate_uri     = local.oidc_initiate_uri
    saml_entity_id        = local.saml_entity_id
    saml_acs_url          = local.saml_acs_url
    saml_metadata_url     = local.saml_entity_id
    saml_start_url        = local.saml_start_url
    scim_base_url         = local.scim_base_url
    oidc_groups_claim     = var.oidc_groups_claim_name
    saml_groups_attribute = var.saml_groups_attribute_name
  }
}
