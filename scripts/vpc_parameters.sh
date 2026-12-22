#!/bin/bash
set -e
cwd=$(cd .. && pwd)
source ./utils.sh
dotenv $cwd/.env
# Ambiente y region destino: TITVO_ENVIRONMENT (prod, staging) y AWS_REGION (prod: us-east-2, staging: us-east-1).
environment="${TITVO_ENVIRONMENT:-prod}"
region="${AWS_REGION:?AWS_REGION variable not set}"
if [ -z "$VPC_ID" ];
then
 echo "VPC_ID variable not set"
 exit 1
fi
if [ -z "$SUBNET_ID" ];
then
 echo "SUBNET_ID variable not set"
 exit 1
fi
aws ssm put-parameter --name "/tvo/security-scan/${environment}/infra/vpc-id" --type "String" --value "$VPC_ID" --region "$region" --overwrite
aws ssm put-parameter --name "/tvo/security-scan/${environment}/infra/vpc/vpc_id" --type "String" --value "$VPC_ID" --region "$region" --overwrite
aws ssm put-parameter --name "/tvo/security-scan/${environment}/infra/subnet1" --type "String" --value "$SUBNET_ID" --region "$region" --overwrite
# Subnets privadas que crea vpc/subnet/private: JSON [{cidr_block, availability_zone, nat_gateway_id}].
# En produccion lo publico el instalador; en un ambiente nuevo (staging) hay que entregarlo aqui.
if [ -n "$PRIVATE_SUBNETS_JSON" ];
then
 aws ssm put-parameter --name "/tvo/security-scan/${environment}/infra/vpc/installer/subnets/private" --type "String" --value "$PRIVATE_SUBNETS_JSON" --region "$region" --overwrite
fi
