import os
import json
import jwt  

JWT_SECRET = os.getenv("JWT_SECRET", "changeme")

def lambda_handler(event, context):
    body = json.loads(event.get("body") or "{}")
    cpf = body.get("cpf")
    if not cpf:
        return {
            "statusCode": 400,
            "body": json.dumps({"error": "CPF obrigatório"}),
            "headers": {"Content-Type": "application/json"},

        }

    token = jwt.encode({"cpf": cpf}, JWT_SECRET, algorithm="HS256")
    return {
        "statusCode": 200,
        "body": json.dumps({"token": token})
        "headers": {"Content-Type": "application/json"},
    }
