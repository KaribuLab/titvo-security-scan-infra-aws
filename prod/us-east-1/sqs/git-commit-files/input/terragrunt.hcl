terraform {
  source = "git::https://github.com/KaribuLab/terraform-aws-sqs.git?ref=v0.2.0"
}

locals {
  common          = read_terragrunt_config(find_in_parent_folders("common.hcl"))
  environment     = read_terragrunt_config(find_in_parent_folders("environment.hcl"))
  customer_prefix = local.common.locals.project_prefix
  queue_name      = "${local.customer_prefix}-git-commit-files-input-${local.environment.locals.name}"
  common_tags = merge(local.common.locals.tags, {
    Name = local.queue_name
  })
}

# El modulo terraform-aws-sqs v0.2.0 no expone visibility_timeout_seconds (queda en 30 s).
# La lambda git-commit-files consume esta cola con timeout de 300 s y AWS rechaza crear el
# event source mapping si el visibility timeout de la cola es menor. AWS recomienda 6x el timeout
# de la funcion. El override evita subir el modulo a v0.4.x, que renombra la DLQ (event_dlq[0]).
generate "visibility_override" {
  path      = "main_override.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
resource "aws_sqs_queue" "event" {
  visibility_timeout_seconds = 1800
}
EOF
}

include {
  path = find_in_parent_folders(get_env("TG_ROOT_FILE", "root.hcl"))
}

inputs = {
  name                  = local.queue_name
  max_delivery_attempts = 3
  common_tags           = local.common_tags
}
