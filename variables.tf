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


variable "domain_name" {
  description = "Domain name for Route53 (e.g., dev.kathapatel.me or demo.kathapatel.me)"
  type        = string
  default     = ""
}


# Auto Scaling Group Variables
variable "asg_min_size" {
  description = "Minimum number of EC2 instances"
  type        = number
  default     = 3
}

variable "asg_max_size" {
  description = "Maximum number of EC2 instances"
  type        = number
  default     = 5
}

variable "asg_desired_capacity" {
  description = "Desired (initial) number of instances"
  type        = number
  default     = 3
}

variable "asg_default_cooldown" {
  description = "Time (in seconds) to wait after scaling before another event"
  type        = number
  default     = 60
}

variable "asg_health_grace_period" {
  description = "Grace period for health checks after launch"
  type        = number
  default     = 300
}

variable "asg_scale_up_adjustment" {
  description = "Number of instances to add when scaling up"
  type        = number
  default     = 1
}

variable "asg_scale_down_adjustment" {
  description = "Number of instances to remove when scaling down"
  type        = number
  default     = -1
}

variable "asg_policy_cooldown" {
  description = "Cooldown period (seconds) for scaling policies"
  type        = number
  default     = 60
}

# CloudWatch Scale-Up Alarm Variables
variable "scale_up_threshold" {
  description = "CPU % threshold for scaling up"
  type        = number
  default     = 9
}

variable "scale_up_period" {
  description = "CloudWatch period (seconds) for scale-up evaluation"
  type        = number
  default     = 120
}

variable "scale_up_eval_periods" {
  description = "Number of consecutive periods required to trigger scale-up"
  type        = number
  default     = 2
}

variable "scale_up_statistic" {
  description = "Statistic used for scale-up alarm (Average or Maximum)"
  type        = string
  default     = "Average"
}

# CloudWatch Scale-Down Alarm Variables
variable "scale_down_threshold" {
  description = "CPU % threshold for scaling down"
  type        = number
  default     = 4
}

variable "scale_down_period" {
  description = "CloudWatch period (seconds) for scale-down evaluation"
  type        = number
  default     = 120
}

variable "scale_down_eval_periods" {
  description = "Number of consecutive periods required to trigger scale-down"
  type        = number
  default     = 2
}

variable "scale_down_statistic" {
  description = "Statistic used for scale-down alarm"
  type        = string
  default     = "Average"
}

variable "sendgrid_api_key" {
  description = "SendGrid API key for email service"
  type        = string
  sensitive   = true
  default     = ""
}

variable "certificate_arn" {
  description = "ACM Certificate ARN for HTTPS listener"
  type        = string
  default     = ""
}