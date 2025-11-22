resource "aws_s3_bucket" "data_bucket" {
  bucket = "${local.name_prefix}-data-bucket"
  tags   = local.common_tags
}

resource "aws_s3_bucket_versioning" "data_bucket_versioning" {
  bucket = aws_s3_bucket.data_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data_bucket_encryption" {
  bucket = aws_s3_bucket.data_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "data_bucket_lifecycle" {
  bucket = aws_s3_bucket.data_bucket.id

  rule {
    id     = "expire_objects"
    status = "Enabled"
    filter {
      prefix = "raw/"
    }
    expiration {
      days = 7
    }
  }
}

resource "aws_s3_bucket_public_access_block" "data_bucket_pab" {
  bucket = aws_s3_bucket.data_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket Notification for SQS Queue
resource "aws_s3_bucket_notification" "data_bucket_notification" {
  bucket = aws_s3_bucket.data_bucket.id

  queue {
    queue_arn = aws_sqs_queue.s3_notifications_queue.arn
    events    = ["s3:ObjectCreated:*"]
    filter_prefix = "raw/reddit/"
  }

  depends_on = [aws_sqs_queue_policy.s3_notifications_queue_policy]
}

# Null resource to bundle Python dependencies for Spark jobs
resource "null_resource" "spark_dependencies_bundle" {
  # Trigger rebuilds when requirements.txt changes
  triggers = {
    requirements_hash = filemd5("${path.module}/spark_jobs/requirements.txt")
  }

  provisioner "local-exec" {
    command = <<-EOT
      #!/bin/bash
      set -e
      
      # Create bundle directory in a consistent location
      BUNDLE_DIR="${path.module}/spark_jobs/_spark_dependencies"
      ZIP_FILE="${path.module}/spark_jobs/spark_dependencies.zip"
      
      echo "Creating bundle directory: $BUNDLE_DIR"
      rm -rf "$BUNDLE_DIR" "$ZIP_FILE" 2>/dev/null || true
      mkdir -p "$BUNDLE_DIR"
      
      
      if [ -s "${path.module}/spark_jobs/requirements.txt" ]; then
        echo "Installing Python dependencies..."
        
        pip3 install -r ${path.module}/spark_jobs/requirements.txt --target "$BUNDLE_DIR" --no-deps --quiet
        
        echo "Dependencies installed successfully"
      else
        echo "requirements.txt is empty or doesn't exist, creating empty marker file"
        echo "# No dependencies required" > "$BUNDLE_DIR/no_dependencies.txt"
      fi
      cd "$BUNDLE_DIR"
      zip -r "../spark_dependencies.zip" .
      
      echo "Dependencies bundle created successfully at: $ZIP_FILE"
    EOT
  }
}

# Upload the bundled dependencies to S3
resource "aws_s3_object" "spark_dependencies_zip" {
  bucket = aws_s3_bucket.data_bucket.bucket
  key    = "spark_jobs/dependencies/spark_dependencies.zip"
  source = "${path.module}/spark_jobs/spark_dependencies.zip"
  
  tags = local.common_tags
  
  # Ensure the bundle is created first
  depends_on = [null_resource.spark_dependencies_bundle]
}

# Upload requirements.txt for reference
resource "aws_s3_object" "spark_requirements" {
  bucket = aws_s3_bucket.data_bucket.bucket
  key    = "spark_jobs/requirements.txt"
  source = "${path.module}/spark_jobs/requirements.txt"
  
  tags = local.common_tags
}

# S3 Bucket for EMR Serverless Logs
resource "aws_s3_bucket" "emr_logs_bucket" {
  bucket = "${local.name_prefix}-emr-logs-bucket"
  tags   = local.common_tags
}

resource "aws_s3_bucket_versioning" "emr_logs_bucket_versioning" {
  bucket = aws_s3_bucket.emr_logs_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "emr_logs_bucket_encryption" {
  bucket = aws_s3_bucket.emr_logs_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "emr_logs_bucket_pab" {
  bucket = aws_s3_bucket.emr_logs_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "emr_logs_lifecycle" {
  bucket = aws_s3_bucket.emr_logs_bucket.id

  rule {
    id     = "expire_objects"
    status = "Enabled"

    expiration {
      days = 7
    }
  }
}