
resource "aws_s3_bucket" "storage" {
  bucket = var.bucket_name
  tags   = var.tags
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.storage.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "expiration" {
  depends_on = [aws_s3_bucket_versioning.versioning]
  bucket     = aws_s3_bucket.storage.id

  rule {
    id     = "archive-old-versions"
    status = "Enabled"

    # Move old versions to Glacier after 1 days
    noncurrent_version_transition {
      noncurrent_days = 1
      storage_class   = "GLACIER_IR"
    }
    // delete old verions after 30 days
    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    expiration {
      expired_object_delete_marker = true
    }
  }
}

resource "aws_s3_bucket_cors_configuration" "storage" {
  bucket = aws_s3_bucket.storage.id
  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "HEAD", "PUT", "POST", "DELETE"]
    allowed_origins = ["http://localhost:8081",
      "https://localhost:8081",
    "https://systragroup.github.io"]
    expose_headers = ["x-amz-server-side-encryption",
      "x-amz-meta-user_email",
      "x-amz-meta-checksum",
      "Access-Control-Allow-Origin",
      "x-amz-request-id",
      "x-amz-id-2",
    "ETag"]
    max_age_seconds = 3000
  }
}
