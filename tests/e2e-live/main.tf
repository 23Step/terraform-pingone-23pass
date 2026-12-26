module "pass23_pingone_e2e" {
  source = "../.."

  environment_id           = var.pingone_environment_id
  pingone_region_code      = var.pingone_region_code
  enable_pingone_sso       = var.enable_pingone_sso
  sso_org_slug             = "e2e-${var.run_id}"
  sso_display_name         = "23Pass E2E ${var.run_id}"
  sso_protocol             = "oidc"
  sso_create_rbac_groups   = var.create_rbac_groups
  enable_pingone_oidc_idp  = var.enable_pingone_oidc_idp
  idp_name                 = "23Pass E2E ${var.run_id}"
  idp_pass23_client_id     = "e2e-client-${var.run_id}"
  idp_pass23_client_secret = var.e2e_client_secret
}
