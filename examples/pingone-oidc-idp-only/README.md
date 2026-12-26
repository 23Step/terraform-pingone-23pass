# PingOne External OIDC IdP Only Example

Minimal example configuring **23Pass** (`https://auth.23pass.com`) as an External OpenID Connect Identity Provider in PingOne (`modules/pingone-oidc-idp`).

## Usage

```bash
terraform init
terraform plan \
  -var="pingone_worker_environment_id=<ADMIN_ENV_UUID>" \
  -var="pingone_worker_client_id=<WORKER_CLIENT_ID>" \
  -var="pingone_worker_client_secret=<WORKER_CLIENT_SECRET>" \
  -var="environment_id=<TARGET_ENV_UUID>" \
  -var="pass23_oidc_client_id=<23PASS_CLIENT_ID>" \
  -var="pass23_oidc_client_secret=<23PASS_CLIENT_SECRET>"
```
