import os
import json
import jwt  # pip install pyjwt

JWT_SECRET = os.getenv("JWT_SECRET", "changeme")

def lambda_handler(event, context):
    """
    JWT Authorizer para API Gateway
    """
    token = event.get("authorizationToken", "")
    method_arn = event.get("methodArn", "")
    
    try:
        # Remove o "Bearer " do token
        token_value = token.split(" ")[1] if " " in token else token
        # Valida o JWT
        jwt.decode(token_value, JWT_SECRET, algorithms=["HS256"])
        # Se válido, permite
        effect = "Allow"
        principal_id = "user"
    except Exception:
        # Se inválido, nega
        effect = "Deny"
        principal_id = "unknown"

    policy = {
        "principalId": principal_id,
        "policyDocument": {
            "Version": "2012-10-17",
            "Statement": [
                {
                    "Action": "execute-api:Invoke",
                    "Effect": effect,
                    "Resource": [method_arn]
                }
            ]
        }
    }

    return policy
