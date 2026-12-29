# Terraform & OpenTofu Module: PingOne for 23Pass, 23Verify & 23Vault

[![CI](https://github.com/23Step/terraform-pingone-23pass/actions/workflows/ci.yml/badge.svg)](https://github.com/23Step/terraform-pingone-23pass/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Official **Terraform** and **OpenTofu** module for integrating **PingOne (Ping Identity)** with the **23Step** identity & trust suite — **23Pass**, **23Verify**, and **23Vault**.

> **Scope — Enterprise Dashboard SSO & External 3FA Identity Provider:** Provisions both PingOne **Enterprise Dashboard SSO** (`pingone-sso`, OIDC or SAML 2.0 + 15 RBAC groups) for signing your workforce into 23Pass / 23Verify / 23Vault, and **23Pass as an External OIDC Identity Provider** (`pingone-oidc-idp`) inside your PingOne environment (defaults to PingOne Australia `AU` / `auth.pingone.com.au`, with full support for `AP`, `CA`, `EU`, `NA`, and `SG`). For Route Guard / edge protection modules, see the [Companion 23Step Terraform Modules](#companion-23step-terraform-modules) table below.

## Submodules

| Module | Registry Source | What It Provisions |
| --- | --- | --- |
| **Root (all-in-one)** | `23Step/23pass/pingone` | Composes `pingone-sso` and `pingone-oidc-idp` behind `enable_pingone_sso` and `enable_pingone_oidc_idp` toggles |
| **PingOne Dashboard SSO** | `23Step/23pass/pingone//modules/pingone-sso` | PingOne OIDC `WEB_APP` (`PKCE S256_REQUIRED`, `openid`/`email`/`profile` resource grants, `email` & `groups` attribute mappings) **or** signed SAML 2.0 application (`SHA256withRSA`, `saml_subject`/`email`/`groups` mappings), plus optional creation of all **15 canonical RBAC PingOne groups** |
| **PingOne External OIDC IdP** | `23Step/23pass/pingone//modules/pingone-oidc-idp` | External `pingone_identity_provider` pointing to `https://auth.23pass.com` with PKCE `S256`, `CLIENT_SECRET_BASIC`, `openid profile pass23:assurance` scopes, and optional `pingone_identity_provider_attribute` mappings for `kyc_strength` and `country` |

## Quick Start

### 1. Enterprise Dashboard SSO (OIDC or SAML 2.0) + 15 RBAC Groups

```hcl
module "pingone_sso" {
  source  = "23Step/23pass/pingone//modules/pingone-sso"
  version = "~> 1.0"

  environment_id      = var.pingone_environment_id
  pingone_region_code = "AU"
  org_slug            = "acme-au"
  protocol            = "oidc" # or "saml" (requires saml_idp_signing_key_id)
  create_rbac_groups  = true
}
```

After applying in OIDC mode, copy `module.pingone_sso.pass23_sso_endpoints.pingone_oidc_issuer`, `module.pingone_sso.oidc_client_id`, and the PingOne application secret into **23Pass Dashboard -> Enterprise SSO -> Ping Identity**.

### 2. 23Pass as External OIDC 3FA Identity Provider in PingOne

```hcl
module "pingone_oidc_idp" {
  source  = "23Step/23pass/pingone//modules/pingone-oidc-idp"
  version = "~> 1.0"

  environment_id       = var.pingone_environment_id
  pingone_region_code  = "AU"
  pass23_client_id     = var.pass23_oidc_client_id
  pass23_client_secret = var.pass23_oidc_client_secret

  attribute_mappings = {
    kyc_strength = {
      name   = "pass23KycStrength"
      value  = "$${providerAttributes.kyc_strength}"
      update = "ALWAYS"
    }
    country = {
      name   = "pass23Country"
      value  = "$${providerAttributes.country}"
      update = "ALWAYS"
    }
  }
}
```

Register `module.pingone_oidc_idp.pass23_setup_summary.expected_pingone_callback_uri` (`https://auth.pingone.com.au/<environment_id>/rp/callback/openid_connect`) as an allowed Redirect URI on your **23Pass OIDC 3FA Provider** client.

## Published RBAC Groups (`modules/pingone-sso`)

| PingOne Group Name | Product Scope | Description |
| --- | --- | --- |
| `23pass-owners` | 23Pass + 23Verify + 23Vault | Full organisation owner access across linked workspaces |
| `23pass-admins` | 23Pass | Organisation administrator |
| `23pass-sso-admins` | 23Pass | Enterprise SSO & SCIM administration |
| `23pass-billing-admins` | 23Pass | Subscriptions, billing & add-on tier management |
| `23pass-members` | 23Pass | Standard workspace member |
| `23pass-verify-admins` | 23Verify | Helpdesk caller verification & identity checks admin |
| `23pass-verify-viewers` | 23Verify | Read-only 23Verify auditor |
| `23pass-vault-admins` | 23Vault | Zero-knowledge document vault admin |
| `23pass-vault-viewers` | 23Vault | Read-only 23Vault room access |

## Security Highlights

- **PKCE `S256_REQUIRED` & Signed SAML 2.0**: OIDC apps strictly require Authorization Code + PKCE `S256`, and SAML apps sign both responses and assertions with `SHA256withRSA` (aligned with Australian ISM / APRA CPS 234).
- **Minimal Identity Scope Grants**: Grants only `openid`, `email`, and `profile` via `pingone_application_resource_grant` — zero PingOne management API permissions.
- **Exact 23Pass Endpoints**: Automatically wires OIDC callback/initiate URLs, SAML SP Entity ID & ACS URL, and exposes the SCIM 2.0 base URL (`/api/scim/v2`).
- **Regional Sovereignty**: Defaults to PingOne Australia (`region_code = "AU"`, `auth.pingone.com.au`) while supporting all PingOne global regions.

## Requirements

| Name | Version |
| --- | --- |
| `terraform` / `tofu` | `>= 1.6.0` |
| `pingidentity/pingone` | `>= 1.0.0, < 2.0.0` |

## Examples

- [`examples/complete`](examples/complete) — Complete PingOne environment setup (Enterprise Dashboard SSO + 15 RBAC groups + External 23Pass OIDC IdP)
- [`examples/pingone-sso-only`](examples/pingone-sso-only) — Enterprise Dashboard SSO (OIDC or SAML 2.0) + 15 RBAC groups
- [`examples/pingone-oidc-idp-only`](examples/pingone-oidc-idp-only) — External 23Pass OIDC Identity Provider with optional claim mappings

## Testing & CI Security

- **Unit & contract tests (`tests/*.tftest.hcl`)**: Run `terraform test` or `tofu test` locally with zero credentials using inline `mock_provider "pingone"` blocks verifying OIDC `WEB_APP` + `AUTHORIZATION_CODE` + `S256_REQUIRED`, 15 RBAC PingOne groups, signed SAML 2.0 (`SHA256withRSA`), negative `expect_failures` when `protocol = "saml"` omits `saml_idp_signing_key_id`, and external OIDC IdP (`pkce_method = "S256"`, `pass23:assurance`, attribute mappings).
- **Fork isolation & live sandbox E2E**: `.github/workflows/ci.yml` is 100% zero-secret and fork-safe (`permissions: { contents: read }`, `persist-credentials: false`, SHA-pinned Actions, never `pull_request_target`). Maintainer-only live PingOne sandbox testing lives in `.github/workflows/e2e-live.yml` (`workflow_dispatch` only, `main`-only, protected `e2e-sandbox` Environment, ephemeral `e2e-<run_id>` resources, drift check, and guaranteed `if: always()` destroy).

## Companion 23Step Terraform Modules

| Repository | Registry Source | Site Guard (Route Guard) | 3FA Login & Enterprise SSO |
| --- | --- | --- | --- |
| [`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass) | `23Step/23pass/azuread` | — *(see `azurerm`)* | Entra ID EAM 3FA/4FA, secretless WIF/SAML SSO, 15 App Roles, My Apps tiles, Conditional Access |
| [`23Step/terraform-cloudflare-23pass`](https://github.com/23Step/terraform-cloudflare-23pass) | `23Step/23pass/cloudflare` | Customer-owned Edge Worker (`@23pass/node`) + custom domains / routes | Cloudflare Zero Trust Access OIDC IdP (`pkce_enabled = true`) + policies & apps |
| [`23Step/terraform-aws-23pass`](https://github.com/23Step/terraform-aws-23pass) | `23Step/23pass/aws` | ECS Fargate `23pass-authd` proxy sidecar + Secrets Manager | AWS Cognito User Pool OIDC IdP + app client |
| [`23Step/terraform-google-23pass`](https://github.com/23Step/terraform-google-23pass) | `23Step/23pass/google` | Sydney Cloud Run v2 `23pass-authd` sidecar/service + Secret Manager | GCP Identity Platform / Firebase Auth OIDC IdP |
| [`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass) | `23Step/23pass/azurerm` | Azure Container Apps `23pass-authd` sidecar + Key Vault | — *(see `azuread`)* |
| [`23Step/terraform-kubernetes-23pass`](https://github.com/23Step/terraform-kubernetes-23pass) | `23Step/23pass/kubernetes` | Hardened `23pass-authd` Deployment, Service, PDB, NetworkPolicy + NGINX/Traefik/Envoy-Istio wiring | — |
| [`23Step/terraform-okta-23pass`](https://github.com/23Step/terraform-okta-23pass) | `23Step/23pass/okta` | — | Okta OIDC/SAML Dashboard SSO, 15 RBAC groups, bookmark tiles + upstream OIDC 3FA IdP & discovery routing |
| [`23Step/terraform-auth0-23pass`](https://github.com/23Step/terraform-auth0-23pass) | `23Step/23pass/auth0` | — | Auth0 Enterprise OIDC connection + Node 22 Post-Login Action enforcing `kyc_strength`, country & FIDO2 hardware keys |
| [`23Step/terraform-keycloak-23pass`](https://github.com/23Step/terraform-keycloak-23pass) | `23Step/23pass/keycloak` | — | Keycloak (`keycloak/keycloak`) OIDC/SAML Dashboard SSO, 15 RBAC groups + upstream OIDC broker with claim mappers |
| [`23Step/terraform-pingone-23pass`](https://github.com/23Step/terraform-pingone-23pass) | `23Step/23pass/pingone` | — | PingOne OIDC/SAML Dashboard SSO, 15 RBAC groups + upstream external OIDC 3FA IdP |

## Security & License

- See [SECURITY.md](SECURITY.md) for responsible disclosure.
- Licensed under the [MIT License](LICENSE).
