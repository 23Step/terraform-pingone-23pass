variable "environment_id" {
  type        = string
  nullable    = false
  description = "Target PingOne Environment ID (UUID)."

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.environment_id))
    error_message = "environment_id must be a valid PingOne Environment UUID."
  }
}

variable "pingone_region_code" {
  type        = string
  default     = "AU"
  description = "PingOne region code (\"AU\", \"AP\", \"CA\", \"EU\", \"NA\", or \"SG\") used to compute expected_pingone_callback_uri."

  validation {
    condition     = contains(["AP", "AU", "CA", "EU", "NA", "SG"], var.pingone_region_code)
    error_message = "pingone_region_code must be one of \"AP\", \"AU\", \"CA\", \"EU\", \"NA\", or \"SG\"."
  }
}

variable "name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name of the 23Pass External OIDC Identity Provider in PingOne."

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "name must not be empty."
  }
}

variable "description" {
  type        = string
  default     = "23Pass verified Australian 3FA OpenID Connect Identity Provider."
  description = "Description of the 23Pass External OIDC Identity Provider."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Enable the 23Pass External OIDC Identity Provider in PingOne."
}

variable "registration_population_id" {
  type        = string
  default     = null
  description = "Optional PingOne Population ID assigned to users JIT-provisioned via 23Pass."
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Canonical HTTPS origin URL of the 23Pass OIDC Provider (no trailing slash)."

  validation {
    condition     = can(regex("^https://[^/]+$", var.pass23_auth_origin))
    error_message = "pass23_auth_origin must be an HTTPS origin without a trailing slash (for example, https://auth.23pass.com)."
  }
}

variable "pass23_client_id" {
  type        = string
  nullable    = false
  description = "23Pass OIDC Provider client_id (created in 23Pass Dashboard -> OIDC 3FA Provider -> PingOne)."

  validation {
    condition     = length(trimspace(var.pass23_client_id)) > 0
    error_message = "pass23_client_id must not be empty."
  }
}

variable "pass23_client_secret" {
  type        = string
  nullable    = false
  sensitive   = true
  description = "23Pass OIDC Provider client_secret used by PingOne for token exchange."

  validation {
    condition     = length(trimspace(var.pass23_client_secret)) > 0
    error_message = "pass23_client_secret must not be empty."
  }
}

variable "oidc_scopes" {
  type        = set(string)
  default     = ["openid", "profile", "pass23:assurance"]
  description = "OIDC scopes requested by PingOne from 23Pass (must include \"openid\")."

  validation {
    condition     = contains(var.oidc_scopes, "openid")
    error_message = "oidc_scopes must include \"openid\"."
  }
}

variable "token_endpoint_auth_method" {
  type        = string
  default     = "CLIENT_SECRET_BASIC"
  description = "Token endpoint authentication method for the 23Pass OIDC Identity Provider (\"CLIENT_SECRET_BASIC\", \"CLIENT_SECRET_POST\", or \"NONE\")."

  validation {
    condition     = contains(["CLIENT_SECRET_BASIC", "CLIENT_SECRET_POST", "NONE"], var.token_endpoint_auth_method)
    error_message = "token_endpoint_auth_method must be \"CLIENT_SECRET_BASIC\", \"CLIENT_SECRET_POST\", or \"NONE\"."
  }
}

variable "pkce_method" {
  type        = string
  default     = "S256"
  description = "PKCE method for PingOne external OIDC authentication (\"S256\" or \"NONE\")."

  validation {
    condition     = contains(["S256", "NONE"], var.pkce_method)
    error_message = "pkce_method must be either \"S256\" or \"NONE\"."
  }
}

variable "external_idp_account_linking_attribute" {
  type        = string
  default     = null
  description = "Optional PingOne external IdP account linking attribute (for example, \"providerAttributes.sub\")."
}

variable "attribute_mappings" {
  type = map(object({
    name   = string
    value  = string
    update = optional(string, "ALWAYS")
  }))
  default     = {}
  description = "Optional PingOne directory attribute mappings created via pingone_identity_provider_attribute (for example, mapping $${providerAttributes.kyc_strength} and $${providerAttributes.country} to existing custom PingOne user schema attributes)."

  validation {
    condition     = alltrue([for _, m in var.attribute_mappings : contains(["EMPTY_ONLY", "ALWAYS"], m.update)])
    error_message = "Each attribute_mappings entry must set update to \"EMPTY_ONLY\" or \"ALWAYS\"."
  }
}
