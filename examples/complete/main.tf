module "pass23_pingone" {
  source = "../.."

  environment_id      = var.environment_id
  pingone_region_code = var.pingone_region_code

  # 1. Enterprise Dashboard SSO (OIDC + PKCE S256_REQUIRED) + all 9 RBAC groups
  enable_pingone_sso      = true
  sso_org_slug            = var.pass23_org_slug
  sso_protocol            = "oidc"
  sso_grant_openid_scopes = true
  sso_create_rbac_groups  = true

  # 2. External 23Pass OIDC 3FA Identity Provider
  enable_pingone_oidc_idp  = true
  idp_name                 = "23Pass Verified 3FA"
  idp_pass23_client_id     = var.pass23_oidc_client_id
  idp_pass23_client_secret = var.pass23_oidc_client_secret
}
