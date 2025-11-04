
# Data extractor Lambda function
resource "aws_lambda_function" "data_extractor" {
  filename         = data.archive_file.data_extractor_zip.output_path
  function_name    = "${local.name_prefix}-data-extractor"
  role            = aws_iam_role.data_extractor_lambda_role.arn
  handler         = "lambda_function.lambda_handler"
  runtime         = "python3.9"
  timeout         = 300
  source_code_hash = data.archive_file.data_extractor_zip.output_base64sha256

  environment {
    variables = {
      DATA_BUCKET_NAME = aws_s3_bucket.data_bucket.bucket
    }
  }

  tags = local.common_tags
}

# Data processor Lambda function
resource "aws_lambda_function" "data_processor" {
  filename         = data.archive_file.data_processor_zip.output_path
  function_name    = "${local.name_prefix}-data-processor"
  role            = aws_iam_role.data_processor_lambda_role.arn
  handler         = "lambda_function.lambda_handler"
  runtime         = "python3.9"
  timeout         = 300
  source_code_hash = data.archive_file.data_processor_zip.output_base64sha256

  environment {
    variables = {
      PROCESSED_BUCKET_NAME = aws_s3_bucket.processed_data_bucket.bucket
    }
  }

  tags = local.common_tags
}

# Permission for S3 to invoke the data processor Lambda
resource "aws_lambda_permission" "allow_s3_invoke_processor" {
  statement_id  = "AllowExecutionFromS3Bucket"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.data_processor.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.data_bucket.arn
}

# Permission for EventBridge to invoke the data extractor Lambda
resource "aws_lambda_permission" "allow_eventbridge_invoke_extractor" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.data_extractor.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.data_extraction_schedule.arn
}