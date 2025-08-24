resource "aws_cognito_user_pool" "main" {
  name = "fiap-tech-challenge-pool"
  
  username_attributes = ["phone_number"]
  auto_verified_attributes = ["phone_number"]

  schema {
    name                = "cpf"
    attribute_data_type = "String"
    required            = true
    mutable             = false
    
    string_attribute_constraints {
      min_length = 11
      max_length = 11
    }
  }

  admin_create_user_config {
    allow_admin_create_user_only = false
  }
}

resource "aws_cognito_user_pool_client" "client" {
  name = "fiap-tech-challenge-client"
  user_pool_id = aws_cognito_user_pool.main.id
  
  explicit_auth_flows = [
    "CUSTOM_AUTH_FLOW_ONLY", 
    "ADMIN_NO_SRP_AUTH"
  ]
  
  generate_secret = false
  
  prevent_user_existence_errors = "ENABLED"
}


resource "aws_cognito_user_pool_lambda_config" "main" {
  user_pool_id = aws_cognito_user_pool.main.id
  
  custom_message         = aws_lambda_function.custom_challenge.arn
  define_auth_challenge  = aws_lambda_function.custom_challenge.arn
  create_auth_challenge  = aws_lambda_function.custom_challenge.arn
  verify_auth_challenge_response = aws_lambda_function.custom_challenge.arn
}