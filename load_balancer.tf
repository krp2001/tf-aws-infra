# Application Load Balancer
resource "aws_lb" "webapp_alb" {
  name               = "webapp-alb-${var.environment}"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.load_balancer.id]
  subnets            = aws_subnet.public[*].id

  enable_deletion_protection = false

  tags = merge(local.common_tags, {
    Name = "webapp-alb"
  })
}

# Target Group
resource "aws_lb_target_group" "webapp_tg" {
  name     = "webapp-tg-${var.environment}"
  port     = var.app_port
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/healthz"
    protocol            = "HTTP"
    matcher             = "200"
  }

  deregistration_delay = 30

  tags = merge(local.common_tags, {
    Name = "webapp-target-group"
  })
}

# # Listener - HTTP
# resource "aws_lb_listener" "http" {
#   load_balancer_arn = aws_lb.webapp_alb.arn
#   port              = 80
#   protocol          = "HTTP"

#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.webapp_tg.arn
#   }

#   tags = merge(local.common_tags, {
#     Name = "http-listener"
#   })
# }

# HTTPS Listener
resource "aws_lb_listener" "https" {
  count             = var.certificate_arn != "" ? 1 : 0
  load_balancer_arn = aws_lb.webapp_alb.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.certificate_arn
  
  # For dev: use ACM certificate
  # For demo: use imported certificate (data source)
  # certificate_arn = var.environment == "dev" ? data.aws_acm_certificate.webapp[0].arn : data.aws_acm_certificate.imported[0].arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.webapp_tg.arn
  }

  tags = merge(local.common_tags, {
    Name = "https-listener"
  })
}