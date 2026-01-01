terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  callback_urls = var.callback_urls
  logout_urls   = var.logout_urls
}

resource "aws_cognito_user_pool" "wordpress" {
  name                     = var.user_pool_name
  auto_verified_attributes = ["email"]
  username_attributes      = ["email"]

  password_policy {
    minimum_length                   = 12
    require_lowercase                = true
    require_numbers                  = true
    require_symbols                  = true
    require_uppercase                = true
    temporary_password_validity_days = 7
  }

  verification_message_template {
    default_email_option = "CONFIRM_WITH_LINK"
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  admin_create_user_config {
    allow_admin_create_user_only = false
  }

  mfa_configuration = var.mfa_configuration

  software_token_mfa_configuration {
    enabled = var.mfa_configuration == "ON"
  }

  email_configuration {
    email_sending_account = "COGNITO_DEFAULT"
  }

  tags = var.tags
}

resource "aws_cognito_user_pool_domain" "wordpress" {
  domain       = var.cognito_domain_prefix
  user_pool_id = aws_cognito_user_pool.wordpress.id
}

resource "aws_cognito_identity_provider" "google" {
  count         = var.enable_google_identity_provider ? 1 : 0
  user_pool_id  = aws_cognito_user_pool.wordpress.id
  provider_name = "Google"
  provider_type = "Google"

  provider_details = {
    client_id        = var.google_client_id
    client_secret    = var.google_client_secret
    authorize_scopes = join(" ", var.google_authorize_scopes)
  }

  attribute_mapping = {
  email              = "email"
  username           = "sub"

  preferred_username = "email"

  name               = "name"
  given_name         = "given_name"
  family_name        = "family_name"
}
}

resource "aws_cognito_user_pool_client" "wordpress" {
  name                                 = "${var.user_pool_name}-client"
  user_pool_id                         = aws_cognito_user_pool.wordpress.id
  callback_urls                        = local.callback_urls
  logout_urls                          = local.logout_urls
  supported_identity_providers         = concat(["COGNITO"], var.enable_google_identity_provider ? ["Google"] : [])
  allowed_oauth_flows                  = var.allowed_oauth_flows
  allowed_oauth_scopes                 = var.allowed_oauth_scopes
  allowed_oauth_flows_user_pool_client = true
  explicit_auth_flows                  = var.explicit_auth_flows
  generate_secret                      = var.generate_client_secret
  refresh_token_validity               = var.refresh_token_validity_days
  prevent_user_existence_errors        = "ENABLED"

  token_validity_units {
    refresh_token = "days"
    access_token  = "hours"
    id_token      = "hours"
  }

  access_token_validity = var.access_token_validity_hours
  id_token_validity     = var.id_token_validity_hours
}
