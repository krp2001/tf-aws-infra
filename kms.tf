resource "aws_kms_key" "kms_ec2" {
  description             = "KMS key for EC2 EBS"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  tags                    = merge(local.common_tags, { Name = "kms-ec2" })
}

resource "aws_kms_alias" "kms_ec2_alias" {
  name          = "alias/csye6225-kms-ec2"
  target_key_id = aws_kms_key.kms_ec2.key_id
}

resource "aws_kms_key" "kms_rds" {
  description             = "KMS key for RDS"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  tags                    = merge(local.common_tags, { Name = "kms-rds" })
}
resource "aws_kms_alias" "kms_rds_alias" {
  name          = "alias/csye6225-kms-rds"
  target_key_id = aws_kms_key.kms_rds.key_id
}

resource "aws_kms_key" "kms_s3" {
  description             = "KMS key for S3"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  tags                    = merge(local.common_tags, { Name = "kms-s3" })
}

resource "aws_kms_alias" "kms_s3_alias" {
  name          = "alias/csye6225-kms-s3"
  target_key_id = aws_kms_key.kms_s3.key_id
}

resource "aws_kms_key" "kms_secrets" {
  description             = "KMS key for Secrets Manager and Lambda"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  tags                    = merge(local.common_tags, { Name = "kms-secrets" })
}

resource "aws_kms_alias" "kms_secrets_alias" {
  name          = "alias/csye6225-kms-secretsmanager"
  target_key_id = aws_kms_key.kms_secrets.key_id
}