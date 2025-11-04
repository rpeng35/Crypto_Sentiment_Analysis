# S3 bucket outputs
output "data_bucket_name" {
  description = "Name of the S3 bucket for raw data storage"
  value       = aws_s3_bucket.data_bucket.bucket
}

output "data_bucket_arn" {
  description = "ARN of the S3 bucket for raw data storage"
  value       = aws_s3_bucket.data_bucket.arn
}

output "processed_data_bucket_name" {
  description = "Name of the S3 bucket for processed data storage"
  value       = aws_s3_bucket.processed_data_bucket.bucket
}

output "processed_data_bucket_arn" {
  description = "ARN of the S3 bucket for processed data storage"
  value       = aws_s3_bucket.processed_data_bucket.arn
}

# Lambda function outputs
output "data_extractor_lambda_arn" {
  description = "ARN of the data extractor Lambda function"
  value       = aws_lambda_function.data_extractor.arn
}

output "data_processor_lambda_arn" {
  description = "ARN of the data processor Lambda function"
  value       = aws_lambda_function.data_processor.arn
}

# EventBridge outputs
output "data_extraction_schedule_arn" {
  description = "ARN of the EventBridge rule for data extraction"
  value       = aws_cloudwatch_event_rule.data_extraction_schedule.arn
}

# Architecture summary
output "architecture_summary" {
  description = "Summary of the deployed data pipeline architecture"
  value = {
    data_flow = "Reddit/Coinbase APIs → Lambda Extractor → S3 Raw Data → Lambda Processor → S3 Processed Data"
    schedule = var.data_extraction_schedule
    raw_data_bucket = aws_s3_bucket.data_bucket.bucket
    processed_data_bucket = aws_s3_bucket.processed_data_bucket.bucket
  }
}