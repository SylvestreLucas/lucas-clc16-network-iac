variable "env" {
  description = "Ambiente (dev, hml, prd)"
  type        = string
  default     = "prd"
}

variable "vpc_name" {
  description = "Nome base da VPC"
  type        = string
  default     = "lucas-ms-vpc"
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
  default     = "172.16.0.0/16"
}

variable "pub_subnet_1a_name" {
  type    = string
  default = "lucas-public-subnet-1a"
}

variable "pub_subnet_1c_name" {
  type    = string
  default = "lucas-public-subnet-1c"
}

variable "priv_subnet_1a_name" {
  type    = string
  default = "lucas-private-subnet-1a"
}

variable "priv_subnet_1c_name" {
  type    = string
  default = "lucas-private-subnet-1c"
}

variable "logs_bucket_name" {
  description = "Bucket S3 que recebe os VPC Flow Logs (o mesmo do state)"
  type        = string
  default     = "terraform-state-lucas-clc16-637423570572-us-east-1"
}
