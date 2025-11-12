# Launch Template for Auto Scaling Group
resource "aws_launch_template" "webapp" {
  name          = "csye6225_asg"
  image_id      = local.selected_ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.application.id]
    delete_on_termination       = true
  }

  # Root volume configuration
  block_device_mappings {
    device_name = "/dev/sda1"
    ebs {
      volume_size           = 25
      volume_type           = "gp2"
      delete_on_termination = true
    }
  }

  user_data = base64encode(templatefile("${path.module}/user_data.tftpl", {
    db_host       = aws_db_instance.main.address
    db_port       = aws_db_instance.main.port
    db_name       = aws_db_instance.main.db_name
    db_user       = aws_db_instance.main.username
    s3_bucket     = aws_s3_bucket.images.id
    aws_region    = var.aws_region
    environment   = var.environment
    sns_topic_arn = aws_sns_topic.user_signups.arn
  }))

  monitoring {
    enabled = true
  }

  tag_specifications {
    resource_type = "instance"
    tags = merge(local.common_tags, {
      Name = "${var.vpc_name}-webapp-asg-instance"
    })
  }

  depends_on = [
    aws_security_group.application,
    aws_db_instance.main,
    aws_s3_bucket.images
  ]
}
