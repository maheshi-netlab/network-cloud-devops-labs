variable "aws_region" {
  description = "AWS region for VPC peering"
  type        = string
  default     = "us-east-1"
}

variable "dev_state_path" {
  description = "Path to Dev Terraform state"
  type        = string
  default     = "../dev/terraform.tfstate"
}

variable "qa_state_path" {
  description = "Path to QA Terraform state"
  type        = string
  default     = "../qa/terraform.tfstate"
}
