# PingOne Dashboard SSO Only Example

Provisions only **Enterprise Dashboard SSO** (`modules/pingone-sso`) in either OIDC or SAML 2.0 mode plus all **9 standard RBAC PingOne groups**.

## Usage

```bash
terraform init
terraform plan \
  -var="pingone_worker_environment_id=<ADMIN_ENV_UUID>" \
  -var="pingone_worker_client_id=<WORKER_CLIENT_ID>" \
  -var="pingone_worker_client_secret=<WORKER_CLIENT_SECRET>" \
  -var="environment_id=<TARGET_ENV_UUID>" \
  -var="pass23_org_slug=acme-au" \
  -var="protocol=oidc"
```
