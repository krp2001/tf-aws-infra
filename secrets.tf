resource "random_password" "db_password" {
  length  = 20
  special = true
}

resource "aws_secretsmanager_secret" "db_password" {
  name       = "webapp/db_password"
  kms_key_id = aws_kms_key.kms_secrets.arn
  tags       = merge(local.common_tags, { Name = "webapp/db_password" })
}

resource "aws_secretsmanager_secret_version" "db_password_version" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({ password = random_password.db_password.result })
}
