# WordPress + Amazon Cognito via Terraform

This Terraform configuration builds the Cognito resources needed to offload WordPress authentication to Amazon Cognito using the hosted UI and OAuth 2.0 code flow.

## What gets created
- Cognito User Pool with email-based sign-up, strong password policy, MFA toggle, and email verification links
- Cognito Hosted UI domain and OAuth 2.0 app client tailored for WordPress logins
- Optional Google federated identity provider so users can authenticate with their Google Workspace or personal accounts
- Outputs that surface the pool ID, client ID, and hosted UI domain for use in WordPress plugins (e.g. *WP Cognito*, *miniOrange Cognito SSO*, *OpenID Connect Generic*)

## Prerequisites
1. Terraform >= 1.5
2. AWS credentials with permission to manage Cognito (`aws configure` or environment variables)
3. WordPress plugin that supports OpenID Connect / Cognito (code flow recommended)

## Usage
1. Copy the example variables file and adjust it to match your site URLs.
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # edit terraform.tfvars
   ```
2. Initialize and review the plan.
   ```bash
   terraform init
   terraform plan
   ```
3. Apply when ready.
   ```bash
   terraform apply
   ```
4. After a successful apply, note the outputs:
   - `user_pool_id`
   - `user_pool_client_id`
   - `cognito_domain_url`

## Enabling Google login
1. In the Google Cloud Console create an OAuth 2.0 client (Application type: *Web application*), add your Cognito domain login URL as an authorized redirect URI, and capture the client ID and client secret.
2. Set Terraform variables:
   - `enable_google_identity_provider = true`
   - `google_client_id` / `google_client_secret` (export as `TF_VAR_google_client_secret` if you prefer not to store it on disk).
   - Optional: adjust `google_authorize_scopes` if you need extra Google profile data.
3. Re-run `terraform apply`. The Cognito app client is automatically updated to list Google under `supported_identity_providers`.
4. Update your WordPress OIDC plugin to show the Google button (many plugins do this automatically when the IdP appears in the discovery document). If manual, add `Google` to the provider list and ensure the plugin requests the same scopes you configured.

## Wiring into WordPress
- Use the hosted UI login URL pattern: `https://<domain>.auth.<region>.amazoncognito.com/login?client_id=<client>&response_type=code&scope=openid+email+profile&redirect_uri=<callback>`
- Configure your WordPress plugin with:
  - Client ID: `user_pool_client_id`
  - Client secret: output from AWS console (if `generate_client_secret = true`)
  - Issuer / discovery: `https://<domain>.auth.<region>.amazoncognito.com`
  - Authorized redirect URI: one of the `callback_urls`
  - Sign-out URL: one of the `logout_urls`
- If your plugin needs user attributes beyond `email`, extend `allowed_oauth_scopes` and map them in the plugin settings.

## Customization tips
- Toggle MFA by setting `mfa_configuration` to `ON`, `OFF`, or `OPTIONAL`.
- Add custom tags through the `tags` variable to help with cost allocation.
- If you only need implicit sign-in, adjust `allowed_oauth_flows` to `implicit` and disable the client secret by setting `generate_client_secret = false`.

## Cleanup
Run `terraform destroy` to remove all Cognito resources created by this stack when they are no longer required.
