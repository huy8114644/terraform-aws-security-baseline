variable "account_id" {
  type        = string
  description = "AWS Account ID"
  default     = "123456789012"
}

variable "environment" {
  type    = string
  default = "production"
}
