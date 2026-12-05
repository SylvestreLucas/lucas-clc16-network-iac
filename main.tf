############################################
## VPC
############################################

resource "aws_vpc" "clc_vpc" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.vpc_name}-${var.env}"
  }
}

## Checkov CKV2_AWS_11: toda VPC deve ter Flow Logs habilitado ##
resource "aws_flow_log" "vpc_flow_log" {
  log_destination      = "arn:aws:s3:::${var.logs_bucket_name}"
  log_destination_type = "s3"
  traffic_type         = "ALL"
  vpc_id               = aws_vpc.clc_vpc.id

  tags = {
    Name = "${var.vpc_name}-flow-log"
  }
}

## Checkov CKV2_AWS_12: o SG default nao pode liberar trafego ##
## Sem blocos ingress/egress, o Terraform remove todas as regras dele.
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.clc_vpc.id

  tags = {
    Name = "${var.vpc_name}-default-sg"
  }
}

############################################
## Zona us-east-1a
############################################

resource "aws_subnet" "public_subnet_1a" {
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = "172.16.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "${var.pub_subnet_1a_name}-${var.env}"
  }
}

resource "aws_subnet" "private_subnet_1a" {
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = "172.16.10.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "${var.priv_subnet_1a_name}-${var.env}"
  }
}

## Internet Gateway: porta de saida/entrada da VPC para a internet ##
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.clc_vpc.id

  tags = {
    Name = "${var.vpc_name}-igw"
  }
}

## Route table publica: 0.0.0.0/0 -> Internet Gateway ##
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.clc_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "${var.vpc_name}-public-rt"
  }
}

resource "aws_route_table_association" "rt_pub_association_subnet_1a" {
  subnet_id      = aws_subnet.public_subnet_1a.id
  route_table_id = aws_route_table.public_rt.id
}

## Elastic IP para o NAT Gateway 1a ##
resource "aws_eip" "eip_nat_gw_1a" {
  domain = "vpc"

  tags = {
    Name = "${var.vpc_name}-eip-nat-1a"
  }
}

## NAT Gateway 1a: fica na subnet PUBLICA e da saida para as privadas ##
resource "aws_nat_gateway" "nat_gw_1a" {
  allocation_id = aws_eip.eip_nat_gw_1a.id
  subnet_id     = aws_subnet.public_subnet_1a.id

  tags = {
    Name = "${var.vpc_name}-nat-gw-1a"
  }

  depends_on = [aws_internet_gateway.igw]
}

## Route table privada 1a: 0.0.0.0/0 -> NAT Gateway 1a ##
resource "aws_route_table" "private_rt_1a" {
  vpc_id = aws_vpc.clc_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw_1a.id
  }

  tags = {
    Name = "${var.vpc_name}-private-rt-1a"
  }
}

resource "aws_route_table_association" "rt_priv_association_subnet_1a" {
  subnet_id      = aws_subnet.private_subnet_1a.id
  route_table_id = aws_route_table.private_rt_1a.id
}

############################################
## Zona us-east-1c (alta disponibilidade)
############################################

resource "aws_subnet" "public_subnet_1c" {
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = "172.16.2.0/24"
  availability_zone = "us-east-1c"

  tags = {
    Name = "${var.pub_subnet_1c_name}-${var.env}"
  }
}

resource "aws_subnet" "private_subnet_1c" {
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = "172.16.20.0/24"
  availability_zone = "us-east-1c"

  tags = {
    Name = "${var.priv_subnet_1c_name}-${var.env}"
  }
}

## A route table publica e compartilhada entre as zonas ##
resource "aws_route_table_association" "rt_pub_association_subnet_1c" {
  subnet_id      = aws_subnet.public_subnet_1c.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_eip" "eip_nat_gw_1c" {
  domain = "vpc"

  tags = {
    Name = "${var.vpc_name}-eip-nat-1c"
  }
}

## Um NAT por zona: se a 1a cair, a 1c continua saindo para a internet ##
resource "aws_nat_gateway" "nat_gw_1c" {
  allocation_id = aws_eip.eip_nat_gw_1c.id
  subnet_id     = aws_subnet.public_subnet_1c.id

  tags = {
    Name = "${var.vpc_name}-nat-gw-1c"
  }

  depends_on = [aws_internet_gateway.igw]
}

resource "aws_route_table" "private_rt_1c" {
  vpc_id = aws_vpc.clc_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw_1c.id
  }

  tags = {
    Name = "${var.vpc_name}-private-rt-1c"
  }
}

resource "aws_route_table_association" "rt_priv_association_subnet_1c" {
  subnet_id      = aws_subnet.private_subnet_1c.id
  route_table_id = aws_route_table.private_rt_1c.id
}
