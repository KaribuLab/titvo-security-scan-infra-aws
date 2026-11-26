locals {
  # dir: carpeta del entorno en el repo. name: nombre logico usado en recursos y parametros.
  # TITVO_ENVIRONMENT permite reutilizar esta misma carpeta para un entorno local (MiniStack).
  dir  = basename(get_terragrunt_dir())
  name = get_env("TITVO_ENVIRONMENT", local.dir)
}
