variable "aws_region" {
  type        = string
  description = "AWS region where Cognito will be created."
  default     = "us-east-1"
}

variable "user_pool_name" {
  type        = string
  description = "Friendly name for the Cognito User Pool."
}

variable "cognito_domain_prefix" {
  type        = string
  description = "Unique domain prefix for the Cognito hosted UI (must be globally unique)."
}

variable "callback_urls" {
  type        = list(string)
  description = "List of OAuth2 callback URLs (e.g. your WordPress login redirect)."

  validation {
    condition     = length(var.callback_urls) > 0
    error_message = "Provide at least one callback URL for the Cognito client."
  }
}

variable "logout_urls" {
  type        = list(string)
  description = "List of logout redirect URLs for the hosted UI."

  validation {
    condition     = length(var.logout_urls) > 0
    error_message = "Provide at least one logout URL for the Cognito client."
  }
}

variable "allowed_oauth_flows" {
  type        = list(string)
  description = "OAuth flows enabled for the Cognito app client."
  default     = ["code"]
}

variable "allowed_oauth_scopes" {
  type        = list(string)
  description = "OAuth scopes requested by the Cognito app client."
  default     = [
    "openid",
    "email",
    "profile"
  ]
}

variable "explicit_auth_flows" {
  type        = list(string)
  description = "Authentication flows allowed for the app client."
  default = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_USER_SRP_AUTH"
  ]
}

variable "generate_client_secret" {
  type        = bool
  description = "Whether the Cognito app client should have a client secret (needed for server-side WordPress integrations)."
  default     = true
}

variable "refresh_token_validity_days" {
  type        = number
  description = "Refresh token validity in days."
  default     = 30
}

variable "access_token_validity_hours" {
  type        = number
  description = "Access token validity in hours."
  default     = 1
}

variable "id_token_validity_hours" {
  type        = number
  description = "ID token validity in hours."
  default     = 1
}

variable "mfa_configuration" {
  type        = string
  description = "Cognito MFA configuration (OFF, ON, or OPTIONAL)."
  default     = "OFF"

  validation {
    condition     = contains(["OFF", "ON", "OPTIONAL"], var.mfa_configuration)
    error_message = "mfa_configuration must be one of OFF, ON, OPTIONAL."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to created resources."
  default     = {}
}

variable "enable_google_identity_provider" {
  type        = bool
  description = "Set to true to add Google as a federated identity provider for the hosted UI."
  default     = false
}

variable "google_client_id" {
  type        = string
  description = "OAuth 2.0 client ID from the Google Cloud Console. Required when Google IdP is enabled."
  default     = null
}

variable "google_client_secret" {
  type        = string
  description = "OAuth 2.0 client secret from the Google Cloud Console. Required when Google IdP is enabled."
  default     = null
  sensitive   = true
}

variable "google_authorize_scopes" {
  type        = list(string)
  description = "Scopes requested from Google during the OAuth 2.0 handshake."
  default     = [
    "openid",
    "email",
    "profile"
  ]
}
