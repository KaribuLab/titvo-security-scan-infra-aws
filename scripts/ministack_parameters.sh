#!/bin/bash
# Siembra en MiniStack los parametros de VPC que la infra espera encontrar en SSM.
# Ejecutar antes de: TG_ROOT_FILE=ministack.hcl terragrunt run --all apply
set -e
export AWS_ENDPOINT_URL="${AWS_ENDPOINT_URL:-http://localhost:4566}"
export AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-test}"
export AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-test}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-east-1}"
base_path="/tvo/security-scan/${TITVO_ENVIRONMENT:-local}/infra"

vpc_id=$(aws ec2 create-vpc --cidr-block 172.31.0.0/16 --query Vpc.VpcId --output text)
aws ssm put-parameter --name "$base_path/vpc/vpc_id" --type String --value "$vpc_id" --overwrite >/dev/null
# Sin subredes privadas: en local no hay NAT gateways ni VPC endpoints.
aws ssm put-parameter --name "$base_path/vpc/installer/subnets/private" --type String --value '[]' --overwrite >/dev/null
echo "VPC $vpc_id registrada en $base_path"
