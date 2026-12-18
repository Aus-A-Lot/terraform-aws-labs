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

# Same module, called twice with different settings
module "dev_vpc" {
  source     = "./modules/vpc"
  name       = "dev"
  cidr_block = "10.10.0.0/16"

  # Who's allowed in: a label, then the IP. Set my_ip in terraform.tfvars.
  admin_cidrs = {
    "Austins home PC" = var.my_ip
  }
}

module "prod_vpc" {
  source     = "./modules/vpc"
  name       = "prod"
  cidr_block = "10.20.0.0/16"
}
