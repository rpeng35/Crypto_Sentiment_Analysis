# Global variables for the data pipeline infrastructure
variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "sparkling-water"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "data_extraction_schedule" {
  description = "CloudWatch Events schedule expression for data extraction"
  type        = string
  default     = "rate(5 minutes)"
}
variable "ingestor_package_name" {
    description = "Name of the package to be used in Lambda functions"
    type        = string
    default = "ingestor_lambda.zip"
}