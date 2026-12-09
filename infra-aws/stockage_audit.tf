# Stockage et audit : bucket S3 chiffre/prive, CloudTrail et groupes de logs CloudWatch 

resource "random_id" "audit_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "audit_logs" {
  bucket        = "minisoc-pme-audit-${random_id.audit_suffix.hex}"
  force_destroy = true

  tags = {
    Name    = "minisoc-pme-audit-bucket"
    Project = "mini-soc-cloud-ia"
  }
}

resource "aws_s3_bucket_public_access_block" "audit_logs_block" {
  bucket = aws_s3_bucket.audit_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket_policy" "audit_logs_policy" {
  bucket = aws_s3_bucket.audit_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AWSCloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.audit_logs.arn
      },
      {
        Sid       = "AWSCloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.audit_logs.arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

resource "aws_cloudtrail" "minisoc_trail" {
  name                          = "minisoc-pme-trail"
  s3_bucket_name                = aws_s3_bucket.audit_logs.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true

  depends_on = [aws_s3_bucket_policy.audit_logs_policy]

  tags = {
    Name    = "minisoc-pme-cloudtrail"
    Project = "mini-soc-cloud-ia"
  }
}