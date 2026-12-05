## State remoto no S3 ##
# O backend nao aceita variaveis, por isso o nome do bucket vai fixo aqui.
terraform {
  backend "s3" {
    bucket       = "terraform-state-lucas-clc16-637423570572-us-east-1"
    key          = "terraform/state"
    region       = "us-east-1"
    # use_lockfile = true  # requer Terraform >= 1.10
    encrypt      = true
  }
}
