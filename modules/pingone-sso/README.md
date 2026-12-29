# PingOne Enterprise Dashboard SSO — 23Pass, 23Verify & 23Vault

Provisions a **PingOne** application (`pingidentity/pingone` `v1.x`) for **23Pass Enterprise Dashboard SSO** (automatically inherited by linked **23Verify** and **23Vault** workspaces) in either **OIDC** or **SAML 2.0** mode, complete with `email` and `groups` attribute mappings, `openid`/`email`/`profile` resource grants, and optional creation of all **15 canonical RBAC PingOne groups**.

## Highlights

- **OIDC mode (`protocol = "oidc"`)**: Provisions a `WEB_APP` with `AUTHORIZATION_CODE`, `PKCE S256_REQUIRED`, `CLIENT_SECRET_BASIC`, `email` & `groups` (`${user.memberOfGroupNames}`) attribute mappings, and `OPENID_CONNECT` resource grants for `openid`, `email`, and `profile`.
- **SAML 2.0 mode (`protocol = "saml"`)**: Provisions signed SAML 2.0 assertions and responses (`SHA256withRSA`), `emailAddress` NameID format, and `saml_subject`, `email`, and `groups` attribute mappings.
- **All 15 Canonical RBAC Groups**: Optionally creates `23pass-owners`, `23pass-admins`, `23pass-sso-admins`, `23pass-billing-admins`, `23pass-members`, `23pass-verify-admins`, `23pass-verify-viewers`, `23pass-vault-admins`, and `23pass-vault-viewers`.

## Usage

```hcl
module "pingone_sso" {
  source  = "23Step/23pass/pingone//modules/pingone-sso"
  version = "~> 1.0"

  environment_id      = var.pingone_environment_id
  pingone_region_code = "AU"
  org_slug            = "acme-au"
  protocol            = "oidc"
  create_rbac_groups  = true
}
```
