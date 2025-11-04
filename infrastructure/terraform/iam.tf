# IAM role for data extractor Lambda function
resource "aws_iam_role" "data_extractor_lambda_role" {
  name = "${local.name_prefix}-data-extractor-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

# IAM policy for data extractor Lambda - S3 write access
resource "aws_iam_policy" "data_extractor_s3_policy" {
  name        = "${local.name_prefix}-data-extractor-s3-policy"
  description = "Policy for data extractor Lambda to write to S3"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = "${aws_s3_bucket.data_bucket.arn}/raw-data/*"
      }
    ]
  })
}


# Attach basic execution role to data extractor Lambda
resource "aws_iam_role_policy_attachment" "data_extractor_basic_execution" {
  role       = aws_iam_role.data_extractor_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Attach S3 policy to data extractor Lambda
resource "aws_iam_role_policy_attachment" "data_extractor_s3_attachment" {
  role       = aws_iam_role.data_extractor_lambda_role.name
  policy_arn = aws_iam_policy.data_extractor_s3_policy.arn
}