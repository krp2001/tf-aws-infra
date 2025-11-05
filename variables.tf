variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "vpc_name" {
  description = "Name prefix for VPC and related resources"
  type        = string
  default     = "csye6225-vpc"
}

variable "subnet_count" {
  description = "Number of public and private subnets to create (each in different AZ)"
  type        = number
  default     = 3
  validation {
    condition     = var.subnet_count > 0 && var.subnet_count <= 10
    error_message = "Subnet count must be between 1 and 10"
  }
}

variable "dev_account_id" {
  description = "DEV AWS account ID (required when environment=demo)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "environment" {
  description = "Environment name for resource tagging"
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Owner tag for resources"
  type        = string
  default     = "csye6225-student"
}

variable "aws_profile" {
  description = "AWS CLI profile to use"
  type        = string
  default     = "default"
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "key_name" {
  type    = string
  default = null
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}


variable "ami_id" {
  description = "Specific AMI ID to use for EC2 instance. If not provided, will use the latest available AMI"
  type        = string
}

variable "ami_filter_name" {
  description = "Filter pattern for AMI name when searching for latest AMI"
  type        = string
  default     = "csye6225_*"
}

# Generate a random password for RDS
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

variable "domain_name" {
  description = "Domain name for Route53 (e.g., dev.kathapatel.me or demo.kathapatel.me)"
  type        = string
  default     = ""
}