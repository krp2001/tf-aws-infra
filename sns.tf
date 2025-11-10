resource "aws_sns_topic" "user_signups" {
  name = "user-signups-${var.environment}"

  tags = merge(local.common_tags, {
    Name = "user-signups-${var.environment}"
  })
}

output "sns_topic_arn" {
  value = aws_sns_topic.user_signups.arn
}
