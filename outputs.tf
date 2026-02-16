output "region" {
  description = "AWS region where resources are created"
  value       = var.region
}

output "s3_bucket_name" {
  value = aws_s3_bucket.this.bucket
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.this.domain_name
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.this.id
}
output "iam_user_name" {
  value = aws_iam_user.s3_user.name
}

output "iam_access_key_id" {
  value = aws_iam_access_key.s3_user_key.id
}

output "iam_secret_access_key" {
  value     = aws_iam_access_key.s3_user_key.secret
  sensitive = true
}
