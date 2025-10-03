# =====================================
# 0️⃣ Variáveis de ambiente (opcional)
# =====================================
variable "vpc_id" {
  default = "vpc-0df1ba17cbeb741fe"
}

variable "subnet_ids" {
  default = [
    "subnet-03c0376a01cb58763",
    "subnet-03b133a1757f740da",
    "subnet-0ba06df34149f3e3a"
  ]
}

variable "security_group_id" {
  default = "sg-0678c222ba0918d06"
}

variable "lb_url" {
  default = "http://a447ebbaecb0b4db6b50284bd8c15cad-53347830c464588e.elb.us-east-1.amazonaws.com:8080/"
}

variable "lambda_authorizer_name" {
  default = "jwt-authorizer-lambda"
}


# =====================================
# 0️⃣b Lambda Authorizer
# =====================================

resource "aws_lambda_function" "auth_lambda" {
  function_name          = "orders-auth-lambda"
  handler                = "auth_lambda.lambda_handler"
  runtime                = "python3.12"
  role                   = var.lambda_role_arn
  filename               = "lambda/lambda.zip"

  environment {
    variables = {
      DYNAMODB_CLIENTS_TABLE = var.dynamodb_clients_table  
      JWT_SECRET             = var.jwt_secret      
    }
  }
  
}

resource "aws_lambda_function" "jwt_authorizer" {
  function_name = "jwt-authorizer-lambda"
  runtime       = "python3.12"
  handler       = "jwt_authorizer.lambda_handler"
  filename      = "lambda/lambda.zip"   # ZIP contendo lambda_function.py
  role          = var.lambda_role_arn

  environment {
    variables = {
      JWT_SECRET = "changeme"
    }
  }
}

# =====================================
# 1️⃣ API Gateway HTTP API
# =====================================
resource "aws_apigatewayv2_api" "http_api" {
  name          = "api-gtw"
  protocol_type = "HTTP"
}

# =====================================
# 2️⃣ VPC Link
# =====================================
resource "aws_apigatewayv2_vpc_link" "vpc_link" {
  name               = "vpc_link_test_api"
  subnet_ids         = var.subnet_ids
  security_group_ids = [var.security_group_id]
}





# =====================================
# 4️⃣ Lambda Authorizer (ligado à Lambda criada acima)
# =====================================
resource "aws_apigatewayv2_authorizer" "jwt_authorizer" {
  api_id          = aws_apigatewayv2_api.http_api.id
  name            = "jwt-authorizer"
  authorizer_type = "REQUEST"  # espera authorizationToken
  authorizer_uri  = aws_lambda_function.jwt_authorizer.invoke_arn
  identity_sources = ["$request.header.Authorization"]
  authorizer_payload_format_version = "2.0"
  enable_simple_responses        = true
}

# =====================================
# 5️⃣ Routes com integração e authorizer
# =====================================
# Clients
resource "aws_apigatewayv2_integration" "clients_integration" {
  api_id             = aws_apigatewayv2_api.http_api.id
  integration_type   = "HTTP_PROXY"
  integration_uri    = "arn:aws:elasticloadbalancing:us-east-1:730335652151:listener/net/a447ebbaecb0b4db6b50284bd8c15cad/53347830c464588e/cca16cc3e9273533"
  integration_method = "ANY"
  connection_type    = "VPC_LINK"
  connection_id      = aws_apigatewayv2_vpc_link.vpc_link.id
}

# Orders
resource "aws_apigatewayv2_integration" "orders_integration" {
  api_id             = aws_apigatewayv2_api.http_api.id
  integration_type   = "HTTP_PROXY"
  integration_uri    = "arn:aws:elasticloadbalancing:us-east-1:730335652151:listener/net/a447ebbaecb0b4db6b50284bd8c15cad/53347830c464588e/cca16cc3e9273533"
  integration_method = "ANY"
  connection_type    = "VPC_LINK"
  connection_id      = aws_apigatewayv2_vpc_link.vpc_link.id
}

# Products
resource "aws_apigatewayv2_integration" "products_integration" {
  api_id             = aws_apigatewayv2_api.http_api.id
  integration_type   = "HTTP_PROXY"
  integration_uri    = "arn:aws:elasticloadbalancing:us-east-1:730335652151:listener/net/a447ebbaecb0b4db6b50284bd8c15cad/53347830c464588e/cca16cc3e9273533"
  integration_method = "ANY"
  connection_type    = "VPC_LINK"
  connection_id      = aws_apigatewayv2_vpc_link.vpc_link.id
}

# =====================================
# 5️⃣ Routes com integração e authorizer
# =====================================

# Clients
# POST /v1/clients
resource "aws_apigatewayv2_route" "clients_post" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "POST /v1/clients"
  target        = "integrations/${aws_apigatewayv2_integration.clients_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# GET /v1/clients
resource "aws_apigatewayv2_route" "clients_get" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "GET /v1/clients"
  target        = "integrations/${aws_apigatewayv2_integration.clients_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# PUT /v1/clients/{id}
resource "aws_apigatewayv2_route" "clients_put" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "PUT /v1/clients/{id}"
  target        = "integrations/${aws_apigatewayv2_integration.clients_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# DELETE /v1/clients/{id}
resource "aws_apigatewayv2_route" "clients_delete" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "DELETE /v1/clients/{id}"
  target        = "integrations/${aws_apigatewayv2_integration.clients_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}



# POST /v1/orders
resource "aws_apigatewayv2_route" "orders_post" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "POST /v1/orders"
  target        = "integrations/${aws_apigatewayv2_integration.orders_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# GET /v1/orders
resource "aws_apigatewayv2_route" "orders_get" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "GET /v1/orders"
  target        = "integrations/${aws_apigatewayv2_integration.orders_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# PATCH /v1/orders/{orderId}
resource "aws_apigatewayv2_route" "orders_patch" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "PATCH /v1/orders/{orderId}"
  target        = "integrations/${aws_apigatewayv2_integration.orders_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}



# POST /v1/products
resource "aws_apigatewayv2_route" "products_post" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "POST /v1/products"
  target        = "integrations/${aws_apigatewayv2_integration.products_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# PUT /v1/products/{id}
resource "aws_apigatewayv2_route" "products_put" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "PUT /v1/products/{id}"
  target        = "integrations/${aws_apigatewayv2_integration.products_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# DELETE /v1/products/{id}
resource "aws_apigatewayv2_route" "products_delete" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "DELETE /v1/products/{id}"
  target        = "integrations/${aws_apigatewayv2_integration.products_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# GET /v1/products
resource "aws_apigatewayv2_route" "products_get_all" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "GET /v1/products"
  target        = "integrations/${aws_apigatewayv2_integration.products_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}

# GET /v1/products/category
resource "aws_apigatewayv2_route" "products_get_by_category" {
  api_id        = aws_apigatewayv2_api.http_api.id
  route_key     = "GET /v1/products/category"
  target        = "integrations/${aws_apigatewayv2_integration.products_integration.id}"
  authorizer_id = aws_apigatewayv2_authorizer.jwt_authorizer.id
}


# =====================================
# 6️⃣ Deployment Stage
# =====================================
resource "aws_apigatewayv2_stage" "default_stage" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true
}



resource "aws_apigatewayv2_integration" "auth_integration" {
  api_id             = aws_apigatewayv2_api.http_api.id
  integration_type   = "AWS_PROXY"
  integration_uri    = aws_lambda_function.auth_lambda.invoke_arn
  integration_method = "POST"
  payload_format_version = "2.0"
}


resource "aws_apigatewayv2_route" "auth_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "POST /v1/auth/login"
  target    = "integrations/${aws_apigatewayv2_integration.auth_integration.id}"
}

resource "aws_lambda_permission" "allow_apigw_auth" {
  statement_id  = "AllowExecutionFromAPIGatewayAuth"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.auth_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}


