# EventBridge rule to trigger data extraction every 5 minutes
resource "aws_cloudwatch_event_rule" "data_extraction_schedule" {
  name                = "${local.name_prefix}-data-extraction-schedule"
  description         = "Trigger data extraction Lambda every 5 minutes"
  schedule_expression = var.data_extraction_schedule
  tags                = local.common_tags
  state               = "DISABLED"
}