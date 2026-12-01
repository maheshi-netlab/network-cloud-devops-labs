terraform {
  required_version = ">= 1.5.0"

  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

resource "random_string" "lab_id" {
  length  = 8
  special = false
  upper   = false
}

resource "random_string" "environment_id" {
  length  = 6
  special = false
  upper   = false

  keepers = {
    workspace = terraform.workspace
  }
}

output "workspace_name" {
  value = terraform.workspace
}

output "environment_id" {
  value = random_string.environment_id.result
}

output "lab_description" {
  value = "Advanced Terraform workspace and remote state lab"
}
