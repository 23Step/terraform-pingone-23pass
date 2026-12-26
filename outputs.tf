output "pingone_sso" {
  description = "Outputs from the pingone-sso submodule (null when enable_pingone_sso = false)."
  value = var.enable_pingone_sso ? {
    application_id       = module.pingone_sso[0].application_id
    oidc_client_id       = module.pingone_sso[0].oidc_client_id
    rbac_group_ids       = module.pingone_sso[0].rbac_group_ids
    pass23_sso_endpoints = module.pingone_sso[0].pass23_sso_endpoints
  } : null
}

output "pingone_oidc_idp" {
  description = "Outputs from the pingone-oidc-idp submodule (null when enable_pingone_oidc_idp = false)."
  value = var.enable_pingone_oidc_idp ? {
    identity_provider_id = module.pingone_oidc_idp[0].identity_provider_id
    pass23_setup_summary = module.pingone_oidc_idp[0].pass23_setup_summary
  } : null
}
