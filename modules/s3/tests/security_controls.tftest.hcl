mock_provider "aws" {}

variables {
  environment = "prod"
  account_id  = "123456789012"
  kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/11111111-2222-3333-4444-555555555555"
}

run "cis_s3_security_baseline" {
  command = plan

  assert {
    condition     = aws_s3_bucket.audit.bucket == "prod-audit-logs-123456789012"
    error_message = "Audit bucket name must encode environment and account ID"
  }

  assert {
    condition     = aws_s3_bucket.audit.force_destroy == false
    error_message = "Audit bucket must forbid force_destroy to prevent evidence deletion"
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.audit.block_public_acls == true && aws_s3_bucket_public_access_block.audit.block_public_policy == true && aws_s3_bucket_public_access_block.audit.ignore_public_acls == true && aws_s3_bucket_public_access_block.audit.restrict_public_buckets == true
    error_message = "All four S3 Public Access Block controls must be enabled"
  }

  assert {
    condition     = aws_s3_bucket_versioning.audit.versioning_configuration[0].status == "Enabled"
    error_message = "S3 versioning must be Enabled"
  }

  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.audit.rule).apply_server_side_encryption_by_default[0].sse_algorithm == "aws:kms"
    error_message = "S3 encryption must enforce aws:kms"
  }

  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.audit.rule).bucket_key_enabled == true
    error_message = "S3 Bucket Key must be enabled to reduce KMS API cost"
  }
}
