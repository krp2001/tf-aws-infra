resource "random_uuid" "s3_bucket" {}

# S3 Bucket for image uploads
resource "aws_s3_bucket" "images" {
  bucket        = random_uuid.s3_bucket.result
  force_destroy = true

  tags = merge(local.common_tags, {
    Name = "csye6225-images-bucket"
  })
}

# Enable default encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "images" {
  bucket = aws_s3_bucket.images.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block all public access
resource "aws_s3_bucket_public_access_block" "images" {
  bucket = aws_s3_bucket.images.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lifecycle policy - STANDARD to STANDARD_IA after 30 days
resource "aws_s3_bucket_lifecycle_configuration" "images" {
  bucket = aws_s3_bucket.images.id

  rule {
    id     = "transition-to-ia"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
  }
}