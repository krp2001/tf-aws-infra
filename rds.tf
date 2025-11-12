# Database Security Group
resource "aws_security_group" "database" {
  name        = "${var.vpc_name}-database-sg"
  description = "Security group for RDS database"
  vpc_id      = aws_vpc.main.id

  # MySQL/MariaDB port from application security group
  ingress {
    description     = "MySQL from application"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.application.id]
  }

  # Egress - allow all outbound
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "database-security-group"
  })
}

# RDS Subnet Group (using private subnets)
resource "aws_db_subnet_group" "main" {
  name       = "csye6225-db-subnet-group-${var.environment}"
  subnet_ids = aws_subnet.private[*].id

  tags = merge(local.common_tags, {
    Name = "csye6225-db-subnet-group"
  })
}

# Custom RDS Parameter Group
resource "aws_db_parameter_group" "main" {
  name   = "csye6225-parameter-group-${var.environment}"
  family = "mysql8.0"

  parameter {
    name  = "max_connections"
    value = "100"
  }

  tags = merge(local.common_tags, {
    Name = "csye6225-parameter-group"
  })
}

# RDS Instance
resource "aws_db_instance" "main" {
  identifier     = "csye6225"
  engine         = "mysql"
  engine_version = "8.0"

  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = "csye6225"
  username = "csye6225"
  password = random_password.db_password.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  parameter_group_name   = aws_db_parameter_group.main.name

  publicly_accessible = false
  skip_final_snapshot = true
  multi_az            = false

  tags = merge(local.common_tags, {
    Name = "csye6225-rds"
  })
}

# Add ingress rule to database security group
resource "aws_security_group_rule" "rds_from_lambda" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.database.id
  source_security_group_id = aws_security_group.lambda_sg.id
}