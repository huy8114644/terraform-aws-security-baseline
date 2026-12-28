mock_provider "aws" {}

variables {
  environment = "production"
}

run "guardduty_detector_and_datasources" {
  command = plan

  assert {
    condition     = aws_guardduty_detector.primary.enable == true
    error_message = "GuardDuty detector must be enabled"
  }

  assert {
    condition     = aws_guardduty_detector.primary.finding_publishing_frequency == "FIFTEEN_MINUTES"
    error_message = "GuardDuty finding publishing frequency must be FIFTEEN_MINUTES"
  }

  assert {
    condition     = aws_guardduty_detector.primary.datasources[0].s3_logs[0].enable == true
    error_message = "GuardDuty S3 protection data source must be enabled"
  }

  assert {
    condition     = aws_guardduty_detector.primary.datasources[0].kubernetes[0].audit_logs[0].enable == true
    error_message = "GuardDuty Kubernetes audit logs data source must be enabled"
  }

  assert {
    condition     = aws_guardduty_detector.primary.datasources[0].malware_protection[0].scan_ec2_instance_with_findings[0].ebs_volumes[0].enable == true
    error_message = "GuardDuty EBS malware protection data source must be enabled"
  }
}
