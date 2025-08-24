import json
import os
from jose import jwt, JWTError
import requests
import re

USER_POOL_ID = os.getenv('USER_POOL_ID')
USER_POOL_REGION = os.getenv('AWS_REGION', 'sa-east-1')
USER_POOL_CLIENT_ID = os.getenv('USER_POOL_CLIENT_ID')

JWKS_URL = f'https://cognito-idp.{USER_POOL_REGION}.amazonaws.com/{USER_POOL_ID}/.well-known/jwks.json'

def get_jwks():
    response = requests.get(JWKS_URL)
    response.raise_for_status()
    return response.json()

def validate_cpf_format(cpf):
    if not re.match(r'^\d{11}$', cpf):
        raise Exception('CPF deve conter exatamente 11 dígitos numéricos')
    return cpf

def get_user_data(token):
    try:
        jwks = get_jwks()
        headers = jwt.get_unverified_headers(token)
        kid = headers['kid']
        
        key = next(k for k in jwks['keys'] if k['kid'] == kid)
        
        payload = jwt.decode(
            token,
            key,
            algorithms=['RS256'],
            audience=USER_POOL_CLIENT_ID,
            issuer=f'https://cognito-idp.{USER_POOL_REGION}.amazonaws.com/{USER_POOL_ID}'
        )
        
        return payload
        
    except JWTError as e:
        raise Exception(f'Token inválido: {str(e)}')
    except Exception as e:
        raise Exception(f'Erro na validação do token: {str(e)}')

def handler(event, context):
    try:
        auth_header = event.get('authorizationToken', '')
        if not auth_header.startswith('Bearer '):
            return deny_policy(event['methodArn'])
        
        token = auth_header.split(' ')[1]
        user_data = get_user_data(token)
        
        cpf = user_data.get('phone_number', '')
        
        try:
            validated_cpf = validate_cpf_format(cpf)
        except Exception as e:
            print(f'CPF inválido no token: {cpf} - {str(e)}')
            return deny_policy(event['methodArn'])
        return {
            'principalId': user_data['sub'],
            'policyDocument': {
                'Version': '2012-10-17',
                'Statement': [
                    {
                        'Action': 'execute-api:Invoke',
                        'Effect': 'Allow',
                        'Resource': event['methodArn']
                    }
                ]
            },
            'context': {
                'user_id': user_data['sub'],
                'cpf': validated_cpf
            }
        }
        
    except Exception as e:
        print(f'Erro na autorização: {str(e)}')
        return deny_policy(event['methodArn'])

def deny_policy(method_arn):
    return {
        'principalId': 'unknown',
        'policyDocument': {
            'Version': '2012-10-17',
            'Statement': [
                {
                    'Action': 'execute-api:Invoke',
                    'Effect': 'Deny',
                    'Resource': method_arn
                }
            ]
        }
    }