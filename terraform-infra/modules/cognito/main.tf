## USER POOL: ONLY AN ADMINISTRATOR CREATES USERS

resource "aws_cognito_user_pool" "this" {
  name           = var.name
  user_pool_tier = "LITE"

  admin_create_user_config {
    allow_admin_create_user_only = true
  }
}

## WEB CLIENT: USERNAME AND PASSWORD LOGIN

resource "aws_cognito_user_pool_client" "web" {
  name                = "${var.name}-web"
  user_pool_id        = aws_cognito_user_pool.this.id
  explicit_auth_flows = ["ALLOW_USER_PASSWORD_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]
}
