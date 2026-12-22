#!/bin/bash
set -e
cwd=$(cd .. && pwd)
source ./utils.sh
dotenv $cwd/.env
# Ambiente y region destino: TITVO_ENVIRONMENT (prod, staging) y AWS_REGION (prod: us-east-2, staging: us-east-1).
environment="${TITVO_ENVIRONMENT:-prod}"
region="${AWS_REGION:?AWS_REGION variable not set}"
if [ -z "$SECRET_KEY" ];
then
 echo "SECRET_KEY variable not set"
 exit 1
fi
if [ -z "$SECRET_NAME" ];
then
 echo "SECRET_NAME variable not set"
 exit 1
fi

if aws secretsmanager describe-secret --secret-id "$SECRET_NAME" --region "$region" >/dev/null 2>&1; then
 aws secretsmanager put-secret-value --secret-id "$SECRET_NAME" --secret-string "$SECRET_KEY" --region "$region" >/dev/null
else
 aws secretsmanager create-secret --name "$SECRET_NAME" --secret-string "$SECRET_KEY" --region "$region" >/dev/null
fi

SECRET_ARN=$(aws secretsmanager describe-secret --secret-id "$SECRET_NAME" --region "$region" | jq -r '.ARN')
echo "$SECRET_ARN"
aws ssm put-parameter --name "/tvo/security-scan/${environment}/infra/encryption-key-name" --type "String" --value "$SECRET_NAME" --region "$region" --overwrite
aws ssm put-parameter --name "/tvo/security-scan/${environment}/infra/secret-manager-arn" --type "String" --value "$SECRET_ARN" --region "$region" --overwrite
