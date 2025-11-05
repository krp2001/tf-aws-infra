# Data source for AMI 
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

# Auto Scaling Group
resource "aws_autoscaling_group" "webapp_asg" {
  name                      = "csye6225_asg"
  desired_capacity          = 3
  max_size                  = 5
  min_size                  = 3
  default_cooldown          = 60
  health_check_type         = "ELB"
  health_check_grace_period = 300

  vpc_zone_identifier = aws_subnet.public[*].id

  target_group_arns = [aws_lb_target_group.webapp_tg.arn]

  launch_template {
    id      = aws_launch_template.webapp.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.vpc_name}-webapp-asg-instance"
    propagate_at_launch = true
  }

  tag {
    key                 = "Environment"
    value               = var.environment
    propagate_at_launch = true
  }

  tag {
    key                 = "ManagedBy"
    value               = "Terraform"
    propagate_at_launch = true
  }

  tag {
    key                 = "Owner"
    value               = var.owner
    propagate_at_launch = true
  }

  depends_on = [
    aws_lb.webapp_alb,
    aws_lb_target_group.webapp_tg
  ]
}

# Scale Up Policy
resource "aws_autoscaling_policy" "scale_up" {
  name                   = "scale_up_policy"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 60
  autoscaling_group_name = aws_autoscaling_group.webapp_asg.name
}

# Scale Down Policy
resource "aws_autoscaling_policy" "scale_down" {
  name                   = "scale_down_policy"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 60
  autoscaling_group_name = aws_autoscaling_group.webapp_asg.name
}

# CloudWatch Alarm - Scale Up (CPU > 5%)
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "cpu_utilization_high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 5

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }

  alarm_description = "Scale up when CPU exceeds 5%"
  alarm_actions     = [aws_autoscaling_policy.scale_up.arn]

  tags = merge(local.common_tags, {
    Name = "cpu-high-alarm"
  })
}

# CloudWatch Alarm - Scale Down (CPU < 3%)
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "cpu_utilization_low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 3

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }

  alarm_description = "Scale down when CPU below 3%"
  alarm_actions     = [aws_autoscaling_policy.scale_down.arn]

  tags = merge(local.common_tags, {
    Name = "cpu-low-alarm"
  })
}