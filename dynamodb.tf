# resource "aws_dynamodb_table" "email_tracking" {
#   name         = "email-tracking-${var.environment}"
#   billing_mode = "PAY_PER_REQUEST"
#   hash_key     = "message_id"

#   attribute {
#     name = "message_id"
#     type = "S"
#   }

#   ttl {
#     attribute_name = "expiry_time"
#     enabled        = true
#   }

#   tags = merge(local.common_tags, {
#     Name = "email-tracking-table"
#   })
# }

resource "aws_dynamodb_table" "email_tracking" {
  name         = "email_tracking_${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  ttl {
    attribute_name = "expiry_time"   # Lambda will write this
    enabled        = true
  }

  tags = merge(local.common_tags, {
    Name = "email-tracking-table-${var.environment}"
  })
}
