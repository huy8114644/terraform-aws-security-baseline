resource "aws_kms_key" "primary" {
  description             = "Customer Managed Key (CMK) with automatic rotation"
  deletion_window_in_days = 30
  enable_key_rotation     = true # CIS AWS Foundations Benchmark: 2.8

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableRootPermissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid       = "EnforceSecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "kms:*"
        Resource  = "*"
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })

  tags = {
    Environment = var.environment
    Compliance  = "CIS-AWS-Benchmark-KMS"
  }
}
