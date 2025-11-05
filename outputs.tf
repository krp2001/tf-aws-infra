output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "public_subnet_cidrs" {
  description = "CIDR blocks of public subnets"
  value       = aws_subnet.public[*].cidr_block
}

output "private_subnet_cidrs" {
  description = "CIDR blocks of private subnets"
  value       = aws_subnet.private[*].cidr_block
}

output "availability_zones" {
  description = "Availability zones used"
  value       = distinct(aws_subnet.public[*].availability_zone)
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private.id
}

output "igw_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "deployment_id" {
  description = "Unique deployment identifier"
  value       = local.deployment_id
}

output "subnet_count" {
  description = "Number of subnets created"
  value       = var.subnet_count
}

# output "instance_id" {
#   description = "ID of the EC2 instance"
#   value       = aws_instance.webapp.id
# }

# output "instance_public_ip" {
#   description = "Public IP of the EC2 instance"
#   value       = aws_instance.webapp.public_ip
# }

# output "instance_public_dns" {
#   description = "Public DNS of the EC2 instance"
#   value       = aws_instance.webapp.public_dns
# }

output "application_security_group_id" {
  description = "ID of the application security group"
  value       = aws_security_group.application.id
}

# AMI outputs
output "ami_id" {
  description = "AMI ID used for the instance (legacy output, use ami_id_used instead)"
  value       = data.aws_ami.custom_ami.id
}

output "ami_id_used" {
  description = "AMI ID actually used for the EC2 instance deployment"
  value       = local.selected_ami_id
}

output "ami_source" {
  description = "Source of the AMI (user-specified or auto-latest)"
  value       = var.ami_id != "" ? "User Specified: ${var.ami_id}" : "Auto-Selected Latest: ${data.aws_ami.custom_ami.id}"
}

output "latest_available_ami" {
  description = "Latest available AMI details"
  value = {
    id            = data.aws_ami.custom_ami.id
    name          = data.aws_ami.custom_ami.name
    creation_date = data.aws_ami.custom_ami.creation_date
  }
}

# S3 outputs
output "s3_bucket_name" {
  description = "S3 bucket name for image uploads"
  value       = aws_s3_bucket.images.id
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.images.arn
}

# IAM outputs
output "iam_instance_profile_name" {
  description = "IAM instance profile name"
  value       = aws_iam_instance_profile.ec2_profile.name
}

output "iam_role_name" {
  description = "IAM role name"
  value       = aws_iam_role.ec2_s3_role.name
}

# RDS outputs
output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}

output "rds_hostname" {
  description = "RDS instance hostname"
  value       = aws_db_instance.main.address
  sensitive   = true
}

output "alb_dns_name" {
  description = "DNS name of the load balancer"
  value       = aws_lb.webapp_alb.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the load balancer"
  value       = aws_lb.webapp_alb.zone_id
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = aws_autoscaling_group.webapp_asg.name
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.webapp_tg.arn
}
