terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_availability_zones" "available" {
  state = "available"
}

module "vpc" {
  source = "../../modules/vpc"

  name                 = "network-dev"
  environment          = "dev"
  vpc_cidr             = "10.10.0.0/16"
  public_subnet_cidrs  = ["10.10.1.0/24", "10.10.2.0/24"]
  private_subnet_cidrs = ["10.10.11.0/24", "10.10.12.0/24"]
  availability_zones   = slice(data.aws_availability_zones.available.names, 0, 2)
  ssh_allowed_cidrs    = [var.ssh_allowed_cidr, var.peer_ssh_allowed_cidr]

  tags = {
    Project   = "Lab-11"
    ManagedBy = "Terraform"
  }
}
