output "pingone_sso" {
  description = "Ephemeral PingOne Dashboard SSO application details created during live sandbox E2E."
  value       = module.pass23_pingone_e2e.pingone_sso
}

output "pingone_oidc_idp" {
  description = "Ephemeral PingOne External OIDC Identity Provider details created during live sandbox E2E."
  value       = module.pass23_pingone_e2e.pingone_oidc_idp
}
