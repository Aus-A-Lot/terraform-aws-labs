terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Reuse the VPC module you already built, from the folder next door
module "vpc" {
  source     = "../aws-vpc-module/modules/vpc"
  name       = "k3s"
  cidr_block = "10.30.0.0/16"

  admin_cidrs = {
    "Austins home PC" = var.my_ip
  }
}

# Let your IP reach the website on port 80
resource "aws_security_group" "web" {
  name        = "k3s-web-sg"
  description = "Web access to the k3s demo"
  vpc_id      = module.vpc.vpc_id
  tags        = { Name = "k3s-web-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = var.my_ip
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  description       = "HTTP from Austins home PC"
}

resource "aws_vpc_security_group_egress_rule" "web_out" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Allow all outbound"
}

# Role so you can get a shell from the AWS console (Session Manager). No SSH keys needed.
resource "aws_iam_role" "k3s" {
  name_prefix = "k3s-demo-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.k3s.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "k3s" {
  name_prefix = "k3s-demo-"
  role        = aws_iam_role.k3s.name
}

# Latest Ubuntu 24.04 from Canonical
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_instance" "k3s" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = module.vpc.public_subnet_ids[0]
  associate_public_ip_address = true
  vpc_security_group_ids      = [module.vpc.admin_sg_id, aws_security_group.web.id]
  iam_instance_profile        = aws_iam_instance_profile.k3s.name

  user_data                   = file("${path.module}/install-k3s.sh")
  user_data_replace_on_change = true

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  # Require IMDSv2, a common security baseline check
  metadata_options {
    http_tokens = "required"
  }

  tags = { Name = "k3s-demo" }
}
