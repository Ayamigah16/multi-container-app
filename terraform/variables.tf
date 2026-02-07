# =============================================================================
# Terraform Variables
# =============================================================================

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "multi-container-app"
}

variable "owner" {
  description = "Owner/Team responsible for resources"
  type        = string
  default     = "DevSecOps-Team"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "Name of the SSH key pair (must exist in AWS)"
  type        = string
}

variable "admin_ip_whitelist" {
  description = "List of IP addresses allowed for SSH access"
  type        = list(string)
  default     = ["0.0.0.0/0"]  # Change to your IP for security!
}

variable "app_ip_whitelist" {
  description = "List of IP addresses allowed for application access"
  type        = list(string)
  default     = ["0.0.0.0/0"]  # Change to your IP for security!
}
