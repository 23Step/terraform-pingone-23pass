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
  description = "PingOne region code (\"AU\", \"AP\", \"CA\", \"EU\", \"NA\", or \"SG\") used to construct the PingOne OIDC Issuer URL."

  validation {
    condition     = contains(["AP", "AU", "CA", "EU", "NA", "SG"], var.pingone_region_code)
    error_message = "pingone_region_code must be one of \"AP\", \"AU\", \"CA\", \"EU\", \"NA\", or \"SG\"."
  }
}

variable "org_slug" {
  type        = string
  nullable    = false
  description = "Your 23Pass organisation slug (found in 23Pass Dashboard -> Enterprise SSO)."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,62}[a-z0-9]$", var.org_slug))
    error_message = "org_slug must be lowercase alphanumeric with hyphens (2 to 64 characters)."
  }
}

variable "display_name" {
  type        = string
  default     = null
  description = "Display name of the PingOne application. Defaults to \"23Pass (<org_slug>)\"."
}

variable "description" {
  type        = string
  default     = "23Pass, 23Verify, and 23Vault Enterprise Dashboard SSO."
  description = "Description of the PingOne SSO application."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Enable the PingOne SSO application."
}

variable "hidden_from_app_portal" {
  type        = bool
  default     = false
  description = "Hide the 23Pass application tile from the PingOne Application Portal."
}

variable "protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" (WEB_APP + PKCE S256_REQUIRED) or \"saml\" (signed SAML 2.0 assertions and responses)."

  validation {
    condition     = contains(["oidc", "saml"], var.protocol)
    error_message = "protocol must be either \"oidc\" or \"saml\"."
  }
}

variable "pass23_app_origin" {
  type        = string
  default     = "https://app.23pass.com.au"
  description = "Canonical origin URL of the 23Pass Dashboard (no trailing slash)."

  validation {
    condition     = can(regex("^https://[^/]+$", var.pass23_app_origin))
    error_message = "pass23_app_origin must be an HTTPS origin without a trailing slash (for example, https://app.23pass.com.au)."
  }
}

variable "grant_openid_scopes" {
  type        = bool
  default     = true
  description = "Grant OpenID Connect scopes (openid, email, profile) to the PingOne OIDC application via pingone_application_resource_grant."
}

variable "oidc_grant_scope_names" {
  type        = set(string)
  default     = ["openid", "email", "profile"]
  description = "OpenID Connect scope names granted to the PingOne OIDC application when grant_openid_scopes = true."

  validation {
    condition     = contains(var.oidc_grant_scope_names, "openid")
    error_message = "oidc_grant_scope_names must include \"openid\"."
  }
}

variable "oidc_groups_claim_name" {
  type        = string
  default     = "groups"
  description = "OIDC ID Token and UserInfo claim name emitted for PingOne group memberships."
}

variable "saml_groups_attribute_name" {
  type        = string
  default     = "groups"
  description = "SAML assertion attribute name emitted for PingOne group memberships."
}

variable "saml_assertion_duration" {
  type        = number
  default     = 3600
  description = "SAML assertion validity lifetime in seconds (used when protocol = \"saml\")."

  validation {
    condition     = var.saml_assertion_duration >= 60 && var.saml_assertion_duration <= 86400
    error_message = "saml_assertion_duration must be between 60 and 86400 seconds."
  }
}

variable "saml_idp_signing_key_id" {
  type        = string
  default     = null
  description = "PingOne signing certificate key ID used to sign SAML assertions and responses (required when protocol = \"saml\")."
}

variable "saml_signing_algorithm" {
  type        = string
  default     = "SHA256withRSA"
  description = "SAML signing algorithm for idp_signing_key (for example, \"SHA256withRSA\", \"SHA384withRSA\", \"SHA512withRSA\", or \"SHA256withECDSA\")."

  validation {
    condition = contains([
      "SHA256withRSA",
      "SHA384withRSA",
      "SHA512withRSA",
      "SHA256withECDSA",
      "SHA384withECDSA",
      "SHA512withECDSA",
    ], var.saml_signing_algorithm)
    error_message = "saml_signing_algorithm must be a supported PingOne RSA or ECDSA SHA-2 signing algorithm."
  }
}

variable "create_rbac_groups" {
  type        = bool
  default     = true
  description = "Create all 15 canonical 23Pass, 23Verify, and 23Vault RBAC groups in the target PingOne environment."
}

variable "rbac_group_population_id" {
  type        = string
  default     = null
  description = "Optional PingOne Population ID to scope the 15 created RBAC groups."
}
