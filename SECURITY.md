# Security Policy

## Reporting a Vulnerability

If you discover a security issue in `terraform-pingone-23pass`, please report it privately rather than opening a public GitHub issue:

- **Email**: security@23step.com
- **Security Advisory**: Use GitHub's private vulnerability reporting on `23Step/terraform-pingone-23pass`

Please include reproduction steps, affected module path/version, and potential impact. We aim to acknowledge reports within 2 business days.

## Security Design Principles

- **PKCE S256 & signed SAML 2.0 by default**: `modules/pingone-sso` enforces `pkce_enforcement = "S256_REQUIRED"` and `AUTHORIZATION_CODE` only for OIDC applications, and `assertion_signed_enabled = true`, `response_is_signed = true`, and `SHA256withRSA` for SAML 2.0 applications.
- **Minimal OIDC scope grants**: `modules/pingone-sso` grants only identity scopes (`openid`, `email`, `profile`) via `pingone_application_resource_grant` and maps `email` and `groups` without granting PingOne management API permissions.
- **Explicit PingOne OIDC IdP pinning**: `modules/pingone-oidc-idp` pins `issuer`, `discovery_endpoint`, `authorization_endpoint`, `token_endpoint`, `userinfo_endpoint`, `jwks_endpoint`, and `pkce_method = "S256"` against `https://auth.23pass.com`.
- **Sensitive secret handling**: Client secrets are marked `sensitive = true`; store Terraform state in an encrypted backend and never commit `.tfvars` files.
- **Australian data-residency first**: Defaults to PingOne Australia (`region_code = "AU"`, `auth.pingone.com.au`) while supporting `AP`, `CA`, `EU`, `NA`, and `SG` PingOne regions.

## Testing & CI Security

- **Fork-safe zero-secret CI (`.github/workflows/ci.yml`)**: Runs exclusively on `push` (`main` and `v*` tags) and `pull_request` (never `pull_request_target`) with `permissions: { contents: read }`, `persist-credentials: false`, and zero PingOne credentials. Executes `terraform fmt`, `terraform validate`, `tflint`, `terraform test`, and `tofu test` using inline `mock_provider "pingone"` UUID mocks.
- **Maintainer-only live sandbox E2E (`.github/workflows/e2e-live.yml`)**: Triggered strictly via `workflow_dispatch` (choice inputs only), gated by `github.repository_owner == '23Step' && github.ref == 'refs/heads/main'` and the protected `e2e-sandbox` GitHub Environment, with zero `${{ ... }}` interpolation inside `run:` blocks. Provisions ephemeral `e2e-<run_id>` PingOne SSO + External OIDC IdP resources, verifies zero drift, and always runs `terraform destroy` in an `if: always()` step.
- **Supply-chain hardening**: Every GitHub Action across `.github/workflows/` is pinned to an immutable full-length commit SHA rather than floating tags, with explicit `timeout-minutes` and `concurrency` controls.
