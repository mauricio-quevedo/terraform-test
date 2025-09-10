variable "aws_access_key" {
  description = "Your AWS access key"
  type        = string
  sensitive   = true
}

variable "aws_secret_key" {
  description = "Your AWS secret key"
  type        = string
  sensitive   = true
}

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
}
