# Data source to get existing hosted zone
data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}

# Create A record pointing to EC2 instance
resource "aws_route53_record" "webapp" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.environment == "demo" ? "demo.${var.domain_name}" : "dev.${var.domain_name}"
  type    = "A"
  ttl     = 60
  records = [aws_instance.webapp.public_ip]

  depends_on = [aws_instance.webapp]
}