# Auto-rotating random password
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"

  #   # Force new password on every apply
  #   keepers = {
  #     trigger = timestamp()
  #   }
}

# Secrets Manager secret
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "webapp/db_password"
  description             = "Database password for RDS instance"
  kms_key_id              = aws_kms_key.kms_secrets.arn
  recovery_window_in_days = 0

  #   lifecycle {
  #     prevent_destroy = true
  #   }
}

# Store rotated value in the secret
resource "aws_secretsmanager_secret_version" "db_password_value" {
  secret_id = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    host     = aws_db_instance.main.address
    port     = aws_db_instance.main.port
    username = aws_db_instance.main.username
    password = random_password.db_password.result
    dbname   = aws_db_instance.main.db_name
  })


}