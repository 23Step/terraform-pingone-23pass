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
  description = "PingOne region code (\"AU\", \"AP\", \"CA\", \"EU\", \"NA\", or \"SG\")."
}

variable "environment_id" {
  type        = string
  description = "Target PingOne Environment ID where 23Pass SSO and External OIDC IdP will be provisioned."
}

variable "pass23_org_slug" {
  type        = string
  description = "23Pass organisation slug."
}

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id (PingOne preset)."
}

variable "pass23_oidc_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."
}
