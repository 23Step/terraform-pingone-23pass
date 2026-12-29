# Changelog

All notable changes to `terraform-pingone-23pass` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-29

### Added

- Expanded `modules/pingone-sso` from 9 to all **15 canonical 23Pass RBAC v2 PingOne groups** (`23pass-developers`, `23pass-identity-operators`, `23pass-auditors`, `23pass-billing-viewers`, `23pass-aml-admins`, and `23pass-aml-viewers` alongside the existing 9 groups).

## [1.0.0] - 2026-12-26

### Added

- Root module composing `pingone-sso` and `pingone-oidc-idp` behind `enable_pingone_sso` and `enable_pingone_oidc_idp` feature toggles using `pingidentity/pingone` (`>= 1.0.0, < 2.0.0`).
- `modules/pingone-sso`: Provisions Enterprise Dashboard SSO for 23Pass, 23Verify, and 23Vault in either `oidc` mode (`pingone_application` with `WEB_APP`, `AUTHORIZATION_CODE`, `PKCE S256_REQUIRED`, `email` & `groups` attribute mappings, and optional `openid`/`email`/`profile` resource grants) or `saml` mode (`pingone_application` with signed SAML 2.0 assertions & responses + `saml_subject`, `email`, and `groups` mappings), plus optional creation of all 9 standard RBAC PingOne groups.
- `modules/pingone-oidc-idp`: Provisions 23Pass as an external OpenID Connect Identity Provider (`pingone_identity_provider`) with PKCE `S256`, `openid profile pass23:assurance` scopes, and optional `pingone_identity_provider_attribute` mappings for verified claims such as `kyc_strength` and `country`.
- Standalone runnable examples under `examples/complete`, `examples/pingone-sso-only`, and `examples/pingone-oidc-idp-only`.
- GitHub Actions CI running `terraform fmt -check`, `terraform validate`, `tflint`, and OpenTofu validation.
