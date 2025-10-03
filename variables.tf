variable "jwt_secret" {
  default = "changeme"
}


variable "aws_region" {
  type        = string  
  default = "us-east-1"
}


variable "lambda_role_arn" {
  type        = string  
  default = "arn:aws:iam::730335652151:role/LabRole"
}


variable "dynamodb_clients_table" {
  type        = string  
  default = "tech-challenge-users"
}
