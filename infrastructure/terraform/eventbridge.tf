# EventBridge rule to trigger data extraction every 5 minutes
resource "aws_cloudwatch_event_rule" "data_extraction_schedule" {
  name                = "${local.name_prefix}-data-extraction-schedule"
  description         = "Trigger data extraction Lambda every 5 minutes"
  schedule_expression = var.data_extraction_schedule
  tags                = local.common_tags
}

# EventBridge target to invoke the data extractor Lambda
resource "aws_cloudwatch_event_target" "data_extractor_target" {
  rule      = aws_cloudwatch_event_rule.data_extraction_schedule.name
  target_id = "DataExtractorLambdaTarget"
  arn       = aws_lambda_function.data_extractor.arn
}