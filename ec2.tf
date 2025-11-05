# # Data source to get the latest custom AMI
# data "aws_ami" "custom_ami" {
#   most_recent = true
#   owners      = var.environment == "demo" && var.dev_account_id != "" ? [var.dev_account_id] : ["self"]

#   filter {
#     name   = "name"
#     values = ["csye6225_*"]
#   }

#   filter {
#     name   = "state"
#     values = ["available"]
#   }
# }

# locals {
#   # Use provided AMI ID if not empty, otherwise use latest from data source
#   selected_ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.custom_ami.id
#   ami_source      = var.ami_id != "" ? "user-specified" : "auto-latest"
# }

# # EC2 Instance
# resource "aws_instance" "webapp" {
#   ami           = local.selected_ami_id
#   instance_type = var.instance_type
#   key_name      = var.key_name


#   # Launch in first public subnet
#   subnet_id = aws_subnet.public[0].id

#   # Attach application security group
#   vpc_security_group_ids = [aws_security_group.application.id]

#   iam_instance_profile = aws_iam_instance_profile.ec2_profile.name


#   # Root volume configuration
#   root_block_device {
#     volume_size           = 25
#     volume_type           = "gp2"
#     delete_on_termination = true
#   }

#   # Disable accidental termination protection
#   disable_api_termination = false


#   # User data - pass DB and S3 config + start CloudWatch
#   user_data = <<-EOF
#   #!/bin/bash
#   set -e

#   exec > >(tee /var/log/user-data.log)
#   exec 2>&1

#   echo "User Data Started: $(date)"

#   # Update environment file
#   echo " Configuring application environment..."
#   rm -f /opt/csye6225/.env
#   cat > /opt/csye6225/.env << 'ENVEOF'
#   NODE_ENV=production
#   PORT=8080
#   DB_DIALECT=mysql
#   DB_HOST=${aws_db_instance.main.address}
#   DB_PORT=${aws_db_instance.main.port}
#   DB_NAME=${aws_db_instance.main.db_name}
#   DB_USER=${aws_db_instance.main.username}
#   DB_PASSWORD=${random_password.db_password.result}
#   DB_CONNECTION_POOL_MAX=5
#   DB_CONNECTION_POOL_MIN=0
#   DB_ACQUIRE_TIMEOUT=30000
#   DB_IDLE_TIMEOUT=10000
#   HEALTH_CHECK_TABLE_NAME=health_checks
#   BCRYPT_COST=10
#   CACHE_CONTROL_HEADER=no-cache, no-store, must-revalidate
#   PRAGMA_HEADER=no-cache
#   CONTENT_TYPE_OPTIONS_HEADER=nosniff
#   ALLOW_HEADER=GET
#   LOG_LEVEL=info
#   AWS_REGION=${var.aws_region}
#   S3_BUCKET_NAME=${aws_s3_bucket.images.id}
#   ENVEOF

#   chown csye6225:csye6225 /opt/csye6225/.env
#   chmod 600 /opt/csye6225/.env
#   echo " Environment configured"

#   # Ensure log directories exist
#   echo " Setting up log directories..."
#   mkdir -p /var/log/webapp
#   chown csye6225:csye6225 /var/log/webapp
#   chmod 755 /var/log/webapp

#   mkdir -p /var/log/csye6225
#   chown csye6225:csye6225 /var/log/csye6225
#   chmod 755 /var/log/csye6225
#   echo " Log directories configured"

#   # Start CloudWatch Agent
#   echo " Starting CloudWatch Agent..."
#   sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
#       -a fetch-config \
#       -m ec2 \
#       -c file:/opt/aws/amazon-cloudwatch-agent/etc/cloudwatch-config.json \
#       -s

#   sleep 5

#   # Verify CloudWatch Agent
#   if sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
#       -a query -m ec2 -c default | grep -q "running"; then
#       echo " CloudWatch Agent is running"
#   else
#       echo " WARNING: CloudWatch Agent status unclear"
#   fi

#   # Start application service
#   echo " Starting application service..."
#   systemctl daemon-reload
#   systemctl enable csye6225.service
#   systemctl restart csye6225.service

#   sleep 5

#   # Check service status
#   if systemctl is-active --quiet csye6225.service; then
#       echo " Application service is running"
#   else
#       echo " Application service failed to start"
#   fi

#   systemctl status csye6225.service --no-pager || true

#   echo "User Data Completed: $(date)"
#   EOF


#   # # User data - pass DB and S3 config
#   # user_data = <<-EOF
#   # #!/bin/bash

#   # exec > >(tee /var/log/user-data.log)
#   # exec 2>&1

#   # echo "User Data Started: $(date)"

#   # rm -f /opt/csye6225/.env
#   # cat > /opt/csye6225/.env << 'ENVEOF'
#   # NODE_ENV=production
#   # PORT=8080
#   # DB_DIALECT=mysql
#   # DB_HOST=${aws_db_instance.main.address}
#   # DB_PORT=${aws_db_instance.main.port}
#   # DB_NAME=${aws_db_instance.main.db_name}
#   # DB_USER=${aws_db_instance.main.username}
#   # DB_PASSWORD=${var.db_password}
#   # DB_CONNECTION_POOL_MAX=5
#   # DB_CONNECTION_POOL_MIN=0
#   # DB_ACQUIRE_TIMEOUT=30000
#   # DB_IDLE_TIMEOUT=10000
#   # HEALTH_CHECK_TABLE_NAME=health_checks
#   # BCRYPT_COST=10
#   # CACHE_CONTROL_HEADER=no-cache, no-store, must-revalidate
#   # PRAGMA_HEADER=no-cache
#   # CONTENT_TYPE_OPTIONS_HEADER=nosniff
#   # ALLOW_HEADER=GET
#   # AWS_REGION=${var.aws_region}
#   # S3_BUCKET_NAME=${aws_s3_bucket.images.id}
#   # ENVEOF

#   # chown csye6225:csye6225 /opt/csye6225/.env
#   # chmod 600 /opt/csye6225/.env

#   # echo "Environment configured"
#   # cat /opt/csye6225/.env

#   # systemctl daemon-reload
#   # systemctl restart csye6225.service

#   # sleep 3
#   # systemctl status csye6225.service --no-pager || true

#   # echo "User Data Completed: $(date)"
#   # EOF

#   tags = {
#     Name = "${var.vpc_name}-webapp-instance"
#   }

#   depends_on = [
#     aws_security_group.application,
#     aws_subnet.public,
#     aws_db_instance.main,
#     aws_s3_bucket.images
#   ]
# }