# Lambda Function Deployment (Updated)
resource "aws_lambda_function" "email_sender" {
  function_name = "email_sender-${var.environment}"
  handler       = "email_sender.handler"
  runtime       = "nodejs18.x"
  role          = aws_iam_role.lambda_exec_role.arn
  timeout       = 60
  memory_size   = 256

  # Use placeholder zip just for first Terraform apply
  filename         = "${path.module}/lambda/placeholder.zip"
  source_code_hash = filebase64sha256("${path.module}/lambda/placeholder.zip")

  vpc_config {
    subnet_ids         = aws_subnet.private[*].id
    security_group_ids = [aws_security_group.lambda_sg.id]
  }

  environment {
    variables = {
      REGION             = var.aws_region
      SENDGRID_SECRET_ID = "sendgrid/api_key"
      DB_SECRET_ARN      = aws_secretsmanager_secret.db_password.arn
      DB_HOST            = aws_db_instance.main.address  # ⬅️ Add this
      DOMAIN_NAME        = var.domain_name
    }
  }

  tags = merge(local.common_tags, { Name = "email_sender_lambda" })

  depends_on = [
    aws_iam_role_policy_attachment.lambda_vpc_execution
  ]
}


# SNS Topic for Email Notifications
resource "aws_sns_topic" "email_topic" {
  name = "email_notifications-${var.environment}"

  tags = merge(local.common_tags, {
    Name = "email_notifications_topic"
  })
}


# Allow SNS to Invoke Lambda
resource "aws_lambda_permission" "allow_sns_invoke" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.email_sender.arn
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.email_topic.arn
}

# Subscribe Lambda to SNS Topic
resource "aws_sns_topic_subscription" "email_subscription" {
  topic_arn = aws_sns_topic.email_topic.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.email_sender.arn
}


# Data Source for Account ID
data "aws_caller_identity" "current" {}



