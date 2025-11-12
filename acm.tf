# # ACM Certificate for dev environment
# data "aws_acm_certificate" "webapp" {
#   count       = var.environment == "" ? 1 : 0
#   domain      = var.domain_name
#   statuses    = ["ISSUED"]
#   most_recent = true
# }