terraform {
  source = "${get_parent_terragrunt_dir()}/module/subnet"
}

locals {
  common      = read_terragrunt_config(find_in_parent_folders("common.hcl"))
  environment = read_terragrunt_config(find_in_parent_folders("environment.hcl"))
  region      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  base_path   = "${local.common.locals.parameter_path}/${local.environment.locals.name}/infra"
  subnet_name = "Private Subnets Titvo Production"
  common_tags = merge(local.common.locals.tags, {
    Name = local.subnet_name
  })
}

dependency "parameter" {
  config_path = "${get_parent_terragrunt_dir()}/${local.environment.locals.dir}/us-east-1/ssm/paremeter/lookup"
  mock_outputs = {
    parameters = {
      "${local.base_path}/vpc/vpc_id" = "vpc-000000000000000"
      "${local.base_path}/vpc/installer/subnets/private" = jsonencode([
        {
          cidr_block        = "172.31.64.0/20"
          availability_zone = "${local.region.locals.name}a"
          nat_gateway_id    = "nat-00000000000000001"
        },
        {
          cidr_block        = "172.31.80.0/20"
          availability_zone = "${local.region.locals.name}b"
          nat_gateway_id    = "nat-00000000000000002"
        },
        {
          cidr_block        = "172.31.96.0/20"
          availability_zone = "${local.region.locals.name}c"
          nat_gateway_id    = "nat-00000000000000003"
        }
      ])
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate"]
}

include {
  path = find_in_parent_folders(get_env("TG_ROOT_FILE", "root.hcl"))
}

inputs = {
  vpc_id      = dependency.parameter.outputs.parameters["${local.base_path}/vpc/vpc_id"]
  description = local.subnet_name
  subnets     = jsondecode(dependency.parameter.outputs.parameters["${local.base_path}/vpc/installer/subnets/private"])
  tags        = local.common_tags
}
