# Application Security Group
resource "aws_security_group" "application" {
  name        = "${var.vpc_name}-application-sg"
  description = "Security group for application EC2 instances"
  vpc_id      = aws_vpc.main.id

  # SSH from load balancer security group
  ingress {
    description      = "SSH from load balancer"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]

    # security_groups = [aws_security_group.load_balancer.id]
  }

  # Application port from load balancer security group
  ingress {
    description     = "Application port from load balancer"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.load_balancer.id]
  }

  # Allow all outbound traffic
  egress {
    description      = "Allow all outbound"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]

  }

  tags = merge(local.common_tags, {
    Name = "application-security-group"
  })
}

# Load Balancer Security Group
resource "aws_security_group" "load_balancer" {
  name        = "${var.vpc_name}-load-balancer-sg"
  description = "Security group for application load balancer"
  vpc_id      = aws_vpc.main.id

  # HTTP from anywhere
  ingress {
    description      = "HTTP from anywhere"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]

  }

  # HTTPS from anywhere
  ingress {
    description      = "HTTPS from anywhere"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]

  }

  # Egress - allow all outbound
  egress {
    description      = "Allow all outbound traffic"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]

  }

  tags = merge(local.common_tags, {
    Name = "${var.vpc_name}-load-balancer-sg"
  })
}

resource "aws_security_group" "lambda_sg" {
  name   = "lambda-sg-${var.environment}"
  vpc_id = aws_vpc.main.id

  egress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.database.id]
  }

  egress {
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]

  }

  tags = merge(local.common_tags, { Name = "lambda-sg" })
}


# # Allow Lambda → RDS
# resource "aws_security_group_rule" "lambda_to_rds" {
#   type                     = "ingress"
#   from_port                = 3306
#   to_port                  = 3306
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.database.id
#   source_security_group_id = aws_security_group.lambda_sg.id
# }