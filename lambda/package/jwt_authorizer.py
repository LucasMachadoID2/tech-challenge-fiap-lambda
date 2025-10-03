import json
import boto3

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('tech-challenge-users')

def lambda_handler(event, context):
    cpf = event['headers'].get('cpf')
    
    if not cpf:
        return generate_policy('user', 'Deny', event['methodArn'])
    
    # Buscar o CPF na tabela
    response = table.query(
        IndexName='CpfIndex',
        KeyConditionExpression='cpf = :cpf_val',
        ExpressionAttributeValues={':cpf_val': cpf}
    )
    
    if response['Count'] > 0:
        return generate_policy('user', 'Allow', event['methodArn'])
    else:
        return generate_policy('user', 'Deny', event['methodArn'])

def generate_policy(principal_id, effect, resource):
    return {
        'principalId': principal_id,
        'policyDocument': {
            'Version': '2012-10-17',
            'Statement': [
                {
                    'Action': 'execute-api:Invoke',
                    'Effect': effect,
                    'Resource': resource
                }
            ]
        }
    }
