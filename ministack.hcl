# Root alternativo para cargar la infra en MiniStack (emulador AWS local).
# Uso: TG_ROOT_FILE=ministack.hcl terragrunt run --all apply
locals {
  common   = read_terragrunt_config(find_in_parent_folders("common.hcl"))
  region   = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  endpoint = get_env("AWS_ENDPOINT_URL", "http://localhost:4566")

  provider_override = read_terragrunt_config(
    find_in_parent_folders("provider_override.hcl", "${get_terragrunt_dir()}/__skip.hcl"),
    { locals = { manage_required_providers = true } }
  )
  manage_required_providers = local.provider_override.locals.manage_required_providers
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region                      = "${local.region.locals.name}"
  access_key                  = "test"
  secret_key                  = "test"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    apigateway       = "${local.endpoint}"
    cloudwatchlogs   = "${local.endpoint}"
    dynamodb         = "${local.endpoint}"
    ec2              = "${local.endpoint}"
    ecs              = "${local.endpoint}"
    eventbridge      = "${local.endpoint}"
    iam              = "${local.endpoint}"
    s3               = "${local.endpoint}"
    secretsmanager   = "${local.endpoint}"
    servicediscovery = "${local.endpoint}"
    sqs              = "${local.endpoint}"
    ssm              = "${local.endpoint}"
    sts              = "${local.endpoint}"
  }
}
EOF
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
  terraform {
    backend "s3" {}
  }
EOF
}

generate "provider_version" {
  path      = "provider_version.tf"
  if_exists = "overwrite_terragrunt"
  disable   = !local.manage_required_providers
  contents  = <<EOF
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "${local.common.locals.provider_version}"
    }
  }
}
EOF
}

# El state vive dentro de MiniStack: si el emulador se reinicia, state e infra se pierden juntos.
remote_state {
  backend = "s3"
  config = {
    bucket                             = "${local.common.locals.bucket_name}"
    key                                = "${path_relative_to_include()}/terraform.tfstate"
    region                             = local.region.locals.name
    access_key                         = "test"
    secret_key                         = "test"
    endpoints                          = { s3 = local.endpoint }
    use_path_style                     = true
    use_lockfile                       = true
    skip_region_validation             = true
    skip_credentials_validation        = true
    skip_metadata_api_check            = true
    skip_requesting_account_id         = true
    skip_s3_checksum                   = true
    skip_bucket_versioning             = true
    skip_bucket_ssencryption           = true
    skip_bucket_root_access            = true
    skip_bucket_enforced_tls           = true
    skip_bucket_public_access_blocking = true
  }
}

inputs = merge(local.common.locals, local.region.locals)
