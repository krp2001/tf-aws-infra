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


  environment {
    variables = {
      REGION              = var.aws_region
      SENDGRID_SECRET_ARN = aws_secretsmanager_secret.sendgrid_api_key.arn
      DYNAMODB_TABLE      = aws_dynamodb_table.email_tracking.name
      DOMAIN_NAME         = var.domain_name
    }
  }

  tags = merge(local.common_tags, { Name = "email_sender_lambda" })

  depends_on = [
    aws_iam_role_policy.lambda_policy
  ]
}




# Allow SNS to Invoke Lambda
resource "aws_lambda_permission" "allow_sns_invoke" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.email_sender.arn
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.user_signups.arn
}

# Subscribe Lambda to SNS Topic
resource "aws_sns_topic_subscription" "email_subscription" {
  topic_arn = aws_sns_topic.user_signups.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.email_sender.arn
}


# Data Source for Account ID
data "aws_caller_identity" "current" {}



