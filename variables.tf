variable "region" {
  description = "AWS region where resources will be created"
  type        = string
}

variable "bucket_name" {
  description = "Unique name for the S3 bucket"
  type        = string
}

variable "enable_versioning" {
  description = "Enable S3 versioning (disabled by default)"
  type        = bool
  default     = false
}
