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

  # User data script (systemd will start app automatically)
  user_data = <<-EOF
              #!/bin/bash
              # Application will start automatically via systemd
              EOF

  tags = {
    Name = "${var.vpc_name}-webapp-instance"
  }

  depends_on = [
    aws_security_group.application,
    aws_subnet.public
  ]
}