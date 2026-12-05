variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "ssh_allowed_cidr" {
  description = "Approved management CIDR for SSH access"
  type        = string
  default     = "127.0.0.1/32"
}

variable "peer_ssh_allowed_cidr" {
  description = "QA VPC CIDR allowed to access Dev SSH"
  type        = string
  default     = "10.20.0.0/16"
}
