output "pingone_sso" {
  description = "23Pass Dashboard SSO application ID, OIDC client ID, 9 RBAC group IDs, and configured endpoints."
  value       = module.pass23_pingone.pingone_sso
}

output "pingone_oidc_idp" {
  description = "Register expected_pingone_callback_uri on your 23Pass OIDC client."
  value       = module.pass23_pingone.pingone_oidc_idp
}
