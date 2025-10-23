# Data source to get the latest custom AMI
data "aws_ami" "custom_ami" {
  most_recent = true
  owners      = var.environment == "demo" && var.dev_account_id != "" ? [var.dev_account_id] : ["self"]

  filter {
    name   = "name"
    values = ["csye6225_*"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

locals {
  # Use provided AMI ID if not empty, otherwise use latest from data source
  selected_ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.custom_ami.id
  ami_source      = var.ami_id != "" ? "user-specified" : "auto-latest"
}

# EC2 Instance
resource "aws_instance" "webapp" {
  ami           = data.aws_ami.custom_ami.id
  instance_type = var.instance_type
  key_name      = var.key_name

  # Launch in first public subnet
  subnet_id = aws_subnet.public[0].id

  # Attach application security group
  vpc_security_group_ids = [aws_security_group.application.id]

  # Root volume configuration
  root_block_device {
    volume_size           = 25
    volume_type           = "gp2"
    delete_on_termination = true
  }

  # Disable accidental termination protection
  disable_api_termination = false

  # User data - pass DB and S3 config
  user_data = <<-EOF
    #!/bin/bash
    rm -f /opt/csye6225/.env
    echo "DB_DIALECT=mysql" >> /opt/csye6225/.env
    echo "DB_HOST=${aws_db_instance.main.address}" >> /opt/csye6225/.env
    echo "DB_PORT=${aws_db_instance.main.port}" >> /opt/csye6225/.env
    echo "DB_NAME=${aws_db_instance.main.db_name}" >> /opt/csye6225/.env
    echo "DB_USER=${aws_db_instance.main.username}" >> /opt/csye6225/.env
    echo "DB_PASSWORD=${var.db_password}" >> /opt/csye6225/.env
    echo "AWS_REGION=${var.aws_region}" >> /opt/csye6225/.env
    echo "S3_BUCKET_NAME=${aws_s3_bucket.images.id}" >> /opt/csye6225/.env
    chown csye6225:csye6225 /opt/csye6225/.env
    chmod 600 /opt/csye6225/.env
    systemctl daemon-reload
    systemctl restart csye6225.service
  EOF

  tags = {
    Name = "${var.vpc_name}-webapp-instance"
  }

  depends_on = [
    aws_security_group.application,
    aws_subnet.public,
    aws_db_instance.main,
    aws_s3_bucket.images
  ]
}