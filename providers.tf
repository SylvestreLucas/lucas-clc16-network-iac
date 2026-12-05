terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.72.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Environment = var.env
      Project     = "lucas-clc16-network-iac"
      Turma       = "clc16"
      Owner       = "lucas-marigliani"
      ManagedBy   = "terraform"
    }
  }
}
