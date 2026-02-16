# -----------------------------
# S3 Bucket
# -----------------------------
resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = true

  tags = {
    Name        = var.bucket_name
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

# -----------------------------
# Disable Versioning by default
# -----------------------------
resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

# --------------------------------------------------
# Block Public Access = OFF
# --------------------------------------------------
resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# --------------------------------------------------
# Bucket Policy (Allow CloudFront Access)
# --------------------------------------------------
resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontRead"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.this.arn}/*"
      }
    ]
  })
}

# -----------------------------
# CloudFront Origin Access Control
# (Recommended modern approach)
# -----------------------------
resource "aws_cloudfront_origin_access_control" "this" {
  name                              = "s3-oac-${var.bucket_name}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# -----------------------------
# CloudFront Distribution
# -----------------------------
resource "aws_cloudfront_distribution" "this" {
  enabled             = true
  comment             = "Web Hosting"
  default_root_object = "index.html"

  origin {
    domain_name              = aws_s3_bucket.this.bucket_regional_domain_name
    origin_id                = "s3-${aws_s3_bucket.this.id}"
    origin_access_control_id = aws_cloudfront_origin_access_control.this.id
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "s3-${aws_s3_bucket.this.id}"

    viewer_protocol_policy = "redirect-to-https"

    compress = true

    # Recommended cache settings for S3 content
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  price_class = "PriceClass_All" # Pay-as-you-go (no restriction)

  tags = {
    Name        = "s3-cloudfront-distribution"
    ManagedBy  = "Terraform"
    Environment = "dev"
  }
}
resource "aws_iam_user" "s3_user" {
  name = "${var.bucket_name}-user"

  tags = {
    Name        = "${var.bucket_name}-user"
    Purpose     = "S3 Full Access"
    ManagedBy   = "Terraform"
  }
}
resource "aws_iam_user_policy_attachment" "s3_full_access" {
  user       = aws_iam_user.s3_user.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}
resource "aws_iam_access_key" "s3_user_key" {
  user = aws_iam_user.s3_user.name
}

