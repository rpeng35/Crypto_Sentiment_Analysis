# S3 bucket for storing raw data from APIs
resource "aws_s3_bucket" "data_bucket" {
  bucket = "${local.name_prefix}-data-bucket"
  tags   = local.common_tags
}

# S3 bucket versioning
resource "aws_s3_bucket_versioning" "data_bucket_versioning" {
  bucket = aws_s3_bucket.data_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 bucket server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "data_bucket_encryption" {
  bucket = aws_s3_bucket.data_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 bucket public access block
resource "aws_s3_bucket_public_access_block" "data_bucket_pab" {
  bucket = aws_s3_bucket.data_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 bucket for processed data
resource "aws_s3_bucket" "processed_data_bucket" {
  bucket = "${local.name_prefix}-processed-data-bucket"
  tags   = local.common_tags
}


# S3 bucket server-side encryption for processed data
resource "aws_s3_bucket_server_side_encryption_configuration" "processed_data_bucket_encryption" {
  bucket = aws_s3_bucket.processed_data_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 bucket public access block for processed data
resource "aws_s3_bucket_public_access_block" "processed_data_bucket_pab" {
  bucket = aws_s3_bucket.processed_data_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}