import json
import os
import boto3

USER_POOL_ID = os.getenv('USER_POOL_ID')
cognito = boto3.client('cognito-idp')

def handler(event, context):
    print("Event:", json.dumps(event))
    
    trigger_source = event['triggerSource']
    
    if trigger_source == "DefineAuthChallenge_Authentication":
        return define_auth_challenge(event)
    elif trigger_source == "CreateAuthChallenge_Authentication":
        return create_auth_challenge(event)
    elif trigger_source == "VerifyAuthChallengeResponse_Authentication":
        return verify_auth_challenge(event)
    
    return event

def define_auth_challenge(event):
    event['response']['challengeName'] = 'CUSTOM_CHALLENGE'
    event['response']['issueTokens'] = False
    event['response']['failAuthentication'] = False
    
    return event

def create_auth_challenge(event):
    event['response']['publicChallengeParameters'] = {
        'message': 'Por favor, informe seu CPF'
    }
    event['response']['privateChallengeParameters'] = {
        'cpf': event['request']['userAttributes']['phone_number']
    }
    event['response']['challengeMetadata'] = 'CPF_VALIDATION'
    
    return event

def verify_auth_challenge(event):

    expected_cpf = event['request']['privateChallengeParameters']['cpf']
    user_provided_cpf = event['request']['challengeAnswer']
    
    if user_provided_cpf == expected_cpf:
        event['response']['answerCorrect'] = True
    else:
        event['response']['answerCorrect'] = False
    
    return event