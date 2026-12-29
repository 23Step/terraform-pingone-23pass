# ---------------------------------------------------------------------------
# Feature Toggles
# ---------------------------------------------------------------------------

variable "enable_pingone_sso" {
  type        = bool
  default     = true
  description = "Provision a PingOne OIDC or SAML 2.0 application and optional 15 RBAC groups for 23Pass, 23Verify, and 23Vault Dashboard SSO."
}

variable "enable_pingone_oidc_idp" {
  type        = bool
  default     = false
  description = "Provision 23Pass as an external OpenID Connect Identity Provider in PingOne."
}

# ---------------------------------------------------------------------------
# Shared PingOne Environment Inputs
# ---------------------------------------------------------------------------

variable "environment_id" {
  type        = string
  nullable    = false
  description = "Target PingOne Environment ID (UUID)."
}

variable "pingone_region_code" {
  type        = string
  default     = "AU"
  description = "PingOne region code (\"AU\", \"AP\", \"CA\", \"EU\", \"NA\", or \"SG\") used to compute issuer and callback URLs."
}

# ---------------------------------------------------------------------------
# PingOne Dashboard SSO Inputs (used when enable_pingone_sso = true)
# ---------------------------------------------------------------------------

variable "sso_org_slug" {
  type        = string
  default     = null
  description = "23Pass organisation slug (required when enable_pingone_sso = true)."
}

variable "sso_display_name" {
  type        = string
  default     = null
  description = "Optional display name for the PingOne application. Defaults to \"23Pass (<sso_org_slug>)\"."
}

variable "sso_description" {
  type        = string
  default     = "23Pass, 23Verify, and 23Vault Enterprise Dashboard SSO."
  description = "Description for the PingOne SSO application."
}

variable "sso_enabled" {
  type        = bool
  default     = true
  description = "Enable the PingOne SSO application."
}

variable "sso_hidden_from_app_portal" {
  type        = bool
  default     = false
  description = "Hide the 23Pass application from the PingOne Application Portal."
}

variable "sso_protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" (recommended) or \"saml\"."
}

variable "sso_pass23_app_origin" {
  type        = string
  default     = "https://app.23pass.com.au"
  description = "Canonical origin URL of the 23Pass Dashboard."
}

variable "sso_grant_openid_scopes" {
  type        = bool
  default     = true
  description = "Grant OpenID Connect scopes (openid, email, profile) to the PingOne OIDC application via pingone_application_resource_grant."
}

variable "sso_oidc_grant_scope_names" {
  type        = set(string)
  default     = ["openid", "email", "profile"]
  description = "OpenID Connect scope names granted to the PingOne OIDC application when sso_grant_openid_scopes = true."
}

variable "sso_oidc_groups_claim_name" {
  type        = string
  default     = "groups"
  description = "OIDC claim name for PingOne group membership mapping."
}

variable "sso_saml_groups_attribute_name" {
  type        = string
  default     = "groups"
  description = "SAML assertion attribute name for PingOne group membership mapping."
}

variable "sso_saml_assertion_duration" {
  type        = number
  default     = 3600
  description = "SAML assertion validity duration in seconds (used when sso_protocol = \"saml\")."
}

variable "sso_saml_idp_signing_key_id" {
  type        = string
  default     = null
  description = "PingOne signing key ID used to sign SAML assertions and responses (required when sso_protocol = \"saml\")."
}

variable "sso_saml_signing_algorithm" {
  type        = string
  default     = "SHA256withRSA"
  description = "SAML signing algorithm (for example, \"SHA256withRSA\")."
}

variable "sso_create_rbac_groups" {
  type        = bool
  default     = true
  description = "Create all 15 canonical 23Pass, 23Verify, and 23Vault RBAC groups in the PingOne environment."
}

variable "sso_rbac_group_population_id" {
  type        = string
  default     = null
  description = "Optional PingOne Population ID to scope the created RBAC groups."
}

# ---------------------------------------------------------------------------
# PingOne External OIDC IdP Inputs (used when enable_pingone_oidc_idp = true)
# ---------------------------------------------------------------------------

variable "idp_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Name of the 23Pass External OIDC Identity Provider in PingOne."
}

variable "idp_description" {
  type        = string
  default     = "23Pass verified Australian 3FA OpenID Connect Identity Provider."
  description = "Description of the 23Pass External OIDC Identity Provider."
}

variable "idp_enabled" {
  type        = bool
  default     = true
  description = "Enable the 23Pass External OIDC Identity Provider in PingOne."
}

variable "idp_registration_population_id" {
  type        = string
  default     = null
  description = "Optional PingOne Population ID for JIT-registered users arriving from 23Pass."
}

variable "idp_pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Canonical origin URL of the 23Pass OIDC Provider."
}

variable "idp_pass23_client_id" {
  type        = string
  default     = null
  description = "23Pass OIDC Provider client_id (required when enable_pingone_oidc_idp = true)."
}

variable "idp_pass23_client_secret" {
  type        = string
  default     = null
  sensitive   = true
  description = "23Pass OIDC Provider client_secret (required when enable_pingone_oidc_idp = true)."
}

variable "idp_oidc_scopes" {
  type        = set(string)
  default     = ["openid", "profile", "pass23:assurance"]
  description = "OIDC scopes requested by PingOne from 23Pass."
}

variable "idp_token_endpoint_auth_method" {
  type        = string
  default     = "CLIENT_SECRET_BASIC"
  description = "Token endpoint authentication method for the 23Pass OIDC Identity Provider."
}

variable "idp_pkce_method" {
  type        = string
  default     = "S256"
  description = "PKCE method for the 23Pass OIDC Identity Provider (\"S256\" or \"NONE\")."
}

variable "idp_external_account_linking_attribute" {
  type        = string
  default     = null
  description = "Optional PingOne external IdP account linking attribute (for example, \"providerAttributes.sub\")."
}

variable "idp_attribute_mappings" {
  type = map(object({
    name   = string
    value  = string
    update = optional(string, "ALWAYS")
  }))
  default     = {}
  description = "Optional PingOne directory attribute mappings populated from 23Pass OIDC claims via pingone_identity_provider_attribute."
}
