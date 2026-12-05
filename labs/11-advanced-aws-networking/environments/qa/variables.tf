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
