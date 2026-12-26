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

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id."
}

variable "pass23_oidc_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."
}

module "pingone_oidc_idp" {
  source = "../../modules/pingone-oidc-idp"

  environment_id       = var.environment_id
  pingone_region_code  = var.pingone_region_code
  pass23_client_id     = var.pass23_oidc_client_id
  pass23_client_secret = var.pass23_oidc_client_secret

  # Uncomment once custom attributes exist in your PingOne user schema:
  # attribute_mappings = {
  #   kyc_strength = {
  #     name   = "pass23KycStrength"
  #     value  = "$${providerAttributes.kyc_strength}"
  #     update = "ALWAYS"
  #   }
  #   country = {
  #     name   = "pass23Country"
  #     value  = "$${providerAttributes.country}"
  #     update = "ALWAYS"
  #   }
  # }
}

output "pass23_setup_summary" {
  description = "Register expected_pingone_callback_uri in your 23Pass Dashboard OIDC client."
  value       = module.pingone_oidc_idp.pass23_setup_summary
}
