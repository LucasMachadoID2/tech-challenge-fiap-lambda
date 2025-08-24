resource "aws_lambda_function" "authorizer" {
  function_name = "cognito-authorizer"
  role          = aws_iam_role.lambda_role.arn  # ← ROLE SÓ LEITURA
  filename      = "../function.zip"
  handler       = "handlers/authorizer.handler"
  runtime       = "python3.12"
  timeout       = 5

  environment {
    variables = {
      USER_POOL_ID        = aws_cognito_user_pool.main.id
      USER_POOL_CLIENT_ID = aws_cognito_user_pool_client.client.id
      AWS_REGION          = "sa-east-1"
    }
  }
}

resource "aws_lambda_function" "custom_challenge" {
  function_name = "cognito-custom-challenge"
  role          = aws_iam_role.lambda_custom_challenge_role.arn  # ← ROLE ADMIN
  filename      = "../custom-challenge.zip"
  handler       = "handlers/custom_challenge.handler" 
  runtime       = "python3.12"
  timeout       = 5

  environment {
    variables = {
      USER_POOL_ID        = aws_cognito_user_pool.main.id
      USER_POOL_CLIENT_ID = aws_cognito_user_pool_client.client.id
      AWS_REGION          = "sa-east-1"
    }
  }
}

