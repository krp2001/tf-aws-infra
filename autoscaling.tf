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
  selected_ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.custom_ami.id
  ami_source      = var.ami_id != "" ? "user-specified" : "auto-latest"
}

# Auto Scaling Group
resource "aws_autoscaling_group" "webapp_asg" {
  name                      = "${var.vpc_name}-asg"
  desired_capacity          = var.asg_desired_capacity
  max_size                  = var.asg_max_size
  min_size                  = var.asg_min_size
  default_cooldown          = var.asg_default_cooldown
  health_check_type         = "ELB"
  health_check_grace_period = var.asg_health_grace_period

  vpc_zone_identifier = aws_subnet.public[*].id

  target_group_arns = [aws_lb_target_group.webapp_tg.arn]

  launch_template {
    id      = aws_launch_template.webapp.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 100
      instance_warmup        = 60
    }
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
  scaling_adjustment     = var.asg_scale_up_adjustment
  adjustment_type        = "ChangeInCapacity"
  cooldown               = var.asg_policy_cooldown
  autoscaling_group_name = aws_autoscaling_group.webapp_asg.name
}

# Scale Down Policy
resource "aws_autoscaling_policy" "scale_down" {
  name                   = "scale_down_policy"
  scaling_adjustment     = var.asg_scale_down_adjustment
  adjustment_type        = "ChangeInCapacity"
  cooldown               = var.asg_policy_cooldown
  autoscaling_group_name = aws_autoscaling_group.webapp_asg.name
}

# CloudWatch Alarm - Scale Up (CPU > 5%)
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.vpc_name}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.scale_up_eval_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = var.scale_up_period
  statistic           = var.scale_up_statistic
  threshold           = var.scale_up_threshold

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
  alarm_name          = "${var.vpc_name}-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.scale_down_eval_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = var.scale_down_period
  statistic           = var.scale_down_statistic
  threshold           = var.scale_down_threshold

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }

  alarm_description = "Scale down when CPU below 3%"
  alarm_actions     = [aws_autoscaling_policy.scale_down.arn]

  tags = merge(local.common_tags, {
    Name = "cpu-low-alarm"
  })
}