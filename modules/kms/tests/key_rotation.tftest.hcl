mock_provider "aws" {}

variables {
  environment = "production"
  account_id  = "123456789012"
}

run "cis_kms_rotation_and_tls_policy" {
  command = plan

  assert {
    condition     = aws_kms_key.primary.enable_key_rotation == true
    error_message = "CIS 2.8 requires automatic annual KMS key rotation"
  }

  assert {
    condition     = aws_kms_key.primary.deletion_window_in_days == 30
    error_message = "KMS key deletion window must be 30 days"
  }

  assert {
    condition     = strcontains(aws_kms_key.primary.policy, "EnforceSecureTransport") && strcontains(aws_kms_key.primary.policy, "aws:SecureTransport")
    error_message = "KMS key policy must deny insecure transport"
  }
}
