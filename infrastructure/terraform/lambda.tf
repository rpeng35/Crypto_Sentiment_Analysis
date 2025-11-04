# Data source to create a ZIP file for the data extractor Lambda from local directory
data "archive_file" "data_extractor_zip" {
  type        = "zip"
  output_path = "/tmp/data_extractor.zip"
  source_dir  = "${path.root}/../../app/data-extractor"
}


# Data extractor Lambda function
resource "aws_lambda_function" "data_extractor" {
  filename         = data.archive_file.data_extractor_zip.output_path
  function_name    = "${local.name_prefix}-data-extractor"
  role             = aws_iam_role.data_extractor_lambda_role.arn
  handler          = "lambda_handler.handle"
  runtime          = "python3.13"
  timeout          = 300
  source_code_hash = data.archive_file.data_extractor_zip.output_base64sha256

  environment {
    variables = {
      DATA_BUCKET_NAME = aws_s3_bucket.data_bucket.bucket
    }
  }

  tags = local.common_tags
}

# Permission for EventBridge to invoke the data extractor Lambda
resource "aws_lambda_permission" "allow_eventbridge_invoke_extractor" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.data_extractor.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.data_extraction_schedule.arn
}