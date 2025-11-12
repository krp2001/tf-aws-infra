resource "aws_dynamodb_table" "email_tracking" {
  name         = "email-tracking-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "message_id"

  attribute {
    name = "message_id"
    type = "S"
  }

  ttl {
    attribute_name = "expiry_time"
    enabled        = true
  }

  tags = merge(local.common_tags, {
    Name = "email-tracking-table"
  })
}