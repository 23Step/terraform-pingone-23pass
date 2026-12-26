variable "run_id" {
  type        = string
  description = "Unique CI run identifier used to namespace ephemeral PingOne sandbox resources."
}

variable "pingone_client_id" {
  type        = string
  description = "PingOne Worker application client ID for the sandbox environment."
}

variable "pingone_client_secret" {
  type        = string
  sensitive   = true
  description = "PingOne Worker application client secret for the sandbox environment."
}

variable "pingone_environment_id" {
  type        = string
  description = "Target PingOne sandbox Environment ID (UUID)."
}

variable "pingone_region_code" {
  type        = string
  default     = "AU"
  description = "PingOne region code (AU, AP, CA, EU, NA, or SG)."
}

variable "enable_pingone_sso" {
  type        = bool
  default     = true
  description = "Provision an ephemeral 23Pass PingOne OIDC SSO application."
}

variable "enable_pingone_oidc_idp" {
  type        = bool
  default     = true
  description = "Provision an ephemeral 23Pass External OIDC Identity Provider in PingOne."
}

variable "create_rbac_groups" {
  type        = bool
  default     = true
  description = "Provision the 9 standard RBAC groups inside the ephemeral sandbox environment."
}

variable "e2e_client_secret" {
  type        = string
  sensitive   = true
  description = "Ephemeral synthetic client secret generated per CI run for the sandbox OIDC IdP."
}
