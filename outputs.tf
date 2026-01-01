output "user_pool_id" {
  description = "ID of the Cognito User Pool."
  value       = aws_cognito_user_pool.wordpress.id
}

output "user_pool_arn" {
  description = "ARN of the Cognito User Pool."
  value       = aws_cognito_user_pool.wordpress.arn
}

output "user_pool_client_id" {
  description = "App client ID used by WordPress."
  value       = aws_cognito_user_pool_client.wordpress.id
}

output "cognito_domain_url" {
  description = "Hosted UI domain for login redirects."
  value       = "https://${aws_cognito_user_pool_domain.wordpress.domain}.auth.${var.aws_region}.amazoncognito.com"
}
