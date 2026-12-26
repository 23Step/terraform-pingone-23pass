terraform {
  required_version = ">= 1.6.0"

  required_providers {
    pingone = {
      source  = "pingidentity/pingone"
      version = ">= 1.0.0, < 2.0.0"
    }
  }
}

provider "pingone" {
  client_id      = var.pingone_worker_client_id
  client_secret  = var.pingone_worker_client_secret
  environment_id = var.pingone_worker_environment_id
  region_code    = var.pingone_region_code
}

variable "pingone_worker_environment_id" {
  type        = string
  description = "PingOne Administrator Environment ID hosting the Terraform Worker application."
}

variable "pingone_worker_client_id" {
  type        = string
  description = "PingOne Terraform Worker application client_id."
}

variable "pingone_worker_client_secret" {
  type        = string
  sensitive   = true
  description = "PingOne Terraform Worker application client_secret."
}

variable "pingone_region_code" {
  type        = string
  default     = "AU"
  description = "PingOne region code."
}

variable "environment_id" {
  type        = string
  description = "Target PingOne Environment ID (UUID)."
}

variable "pass23_org_slug" {
  type        = string
  description = "23Pass organisation slug."
}

variable "protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" or \"saml\"."
}

variable "saml_idp_signing_key_id" {
  type        = string
  default     = null
  description = "PingOne signing key ID (required only when protocol = \"saml\")."
}

module "pingone_sso" {
  source = "../../modules/pingone-sso"

  environment_id          = var.environment_id
  pingone_region_code     = var.pingone_region_code
  org_slug                = var.pass23_org_slug
  protocol                = var.protocol
  saml_idp_signing_key_id = var.saml_idp_signing_key_id
  create_rbac_groups      = true
}

output "application_id" {
  description = "Created PingOne application UUID."
  value       = module.pingone_sso.application_id
}

output "oidc_client_id" {
  description = "PingOne OIDC client ID (null when protocol = \"saml\")."
  value       = module.pingone_sso.oidc_client_id
}

output "rbac_group_ids" {
  description = "Created 23Pass, 23Verify, and 23Vault RBAC group IDs."
  value       = module.pingone_sso.rbac_group_ids
}

output "pass23_sso_endpoints" {
  description = "Configured 23Pass SSO, PingOne issuer, and SCIM 2.0 endpoints."
  value       = module.pingone_sso.pass23_sso_endpoints
}
