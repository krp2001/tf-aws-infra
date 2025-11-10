resource "aws_kms_key" "kms_ec2" {
  description             = "KMS key for EC2 EBS"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  tags                    = merge(local.common_tags, { Name = "kms-ec2" })
}

resource "aws_kms_key" "kms_rds" {
  description             = "KMS key for RDS"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  tags                    = merge(local.common_tags, { Name = "kms-rds" })
}

resource "aws_kms_key" "kms_s3" {
  description             = "KMS key for S3"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  tags                    = merge(local.common_tags, { Name = "kms-s3" })
}

resource "aws_kms_key" "kms_secrets" {
  description             = "KMS key for Secrets Manager and Lambda"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  tags                    = merge(local.common_tags, { Name = "kms-secrets" })
}
