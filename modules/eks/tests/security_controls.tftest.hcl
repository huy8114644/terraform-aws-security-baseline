mock_provider "aws" {}

variables {
  environment        = "prod"
  cluster_role_arn   = "arn:aws:iam::123456789012:role/eks-cluster-role"
  private_subnet_ids = ["subnet-0123456789abcdef0", "subnet-0fedcba9876543210"]
  kms_key_arn        = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
}

run "eks_cis_control_plane_hardening" {
  command = plan

  assert {
    condition     = aws_eks_cluster.main.vpc_config[0].endpoint_private_access == true
    error_message = "EKS control plane private endpoint access must be enabled"
  }

  assert {
    condition     = aws_eks_cluster.main.vpc_config[0].endpoint_public_access == false
    error_message = "EKS control plane public endpoint access must be disabled"
  }

  assert {
    condition     = contains(aws_eks_cluster.main.encryption_config[0].resources, "secrets")
    error_message = "EKS must enable KMS envelope encryption for Kubernetes secrets"
  }

  assert {
    condition     = aws_eks_cluster.main.encryption_config[0].provider[0].key_arn == var.kms_key_arn
    error_message = "EKS secrets encryption must use the configured KMS key ARN"
  }

  assert {
    condition     = length(aws_eks_cluster.main.enabled_cluster_log_types) == 5 && contains(aws_eks_cluster.main.enabled_cluster_log_types, "audit")
    error_message = "EKS must enable all five control plane log types including audit"
  }
}
