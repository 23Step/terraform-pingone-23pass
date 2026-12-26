# Complete Example — PingOne Dashboard SSO + External 23Pass OIDC IdP

Deploys both PingOne integrations in a single Terraform configuration using `pingidentity/pingone` (`v1.x`):

1. **Enterprise Dashboard SSO (`modules/pingone-sso`)**: OIDC `WEB_APP` with `PKCE S256_REQUIRED`, `openid`/`email`/`profile` resource grants, `email` & `groups` attribute mappings, and all **9 standard RBAC PingOne groups** for **23Pass**, **23Verify**, and **23Vault**.
2. **External 23Pass OIDC 3FA Identity Provider (`modules/pingone-oidc-idp`)**: `pingone_identity_provider` pointing to `https://auth.23pass.com` with PKCE `S256` and `openid profile pass23:assurance` scopes.

## Usage

```bash
terraform init
terraform plan \
  -var="pingone_worker_environment_id=<ADMIN_ENV_UUID>" \
  -var="pingone_worker_client_id=<WORKER_CLIENT_ID>" \
  -var="pingone_worker_client_secret=<WORKER_CLIENT_SECRET>" \
  -var="pingone_region_code=AU" \
  -var="environment_id=<TARGET_ENV_UUID>" \
  -var="pass23_org_slug=acme-au" \
  -var="pass23_oidc_client_id=<23PASS_CLIENT_ID>" \
  -var="pass23_oidc_client_secret=<23PASS_CLIENT_SECRET>"
```
