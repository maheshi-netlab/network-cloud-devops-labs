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

data "terraform_remote_state" "dev" {
  backend = "local"
  config = {
    path = var.dev_state_path
  }
}

data "terraform_remote_state" "qa" {
  backend = "local"
  config = {
    path = var.qa_state_path
  }
}

resource "aws_vpc_peering_connection" "dev_to_qa" {
  vpc_id      = data.terraform_remote_state.dev.outputs.vpc_id
  peer_vpc_id = data.terraform_remote_state.qa.outputs.vpc_id
  auto_accept = true

  tags = {
    Name      = "dev-to-qa-peering"
    Project   = "Lab-11"
    ManagedBy = "Terraform"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_route" "dev_public_to_qa" {
  route_table_id            = data.terraform_remote_state.dev.outputs.public_route_table_id
  destination_cidr_block    = data.terraform_remote_state.qa.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.dev_to_qa.id
}

resource "aws_route" "dev_private_to_qa" {
  route_table_id            = data.terraform_remote_state.dev.outputs.private_route_table_id
  destination_cidr_block    = data.terraform_remote_state.qa.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.dev_to_qa.id
}

resource "aws_route" "qa_public_to_dev" {
  route_table_id            = data.terraform_remote_state.qa.outputs.public_route_table_id
  destination_cidr_block    = data.terraform_remote_state.dev.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.dev_to_qa.id
}

resource "aws_route" "qa_private_to_dev" {
  route_table_id            = data.terraform_remote_state.qa.outputs.private_route_table_id
  destination_cidr_block    = data.terraform_remote_state.dev.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.dev_to_qa.id
}
