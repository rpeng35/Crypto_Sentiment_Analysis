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

variable "emr_instance_type" {
  description = "EMR instance type for the cluster"
  type        = string
  default     = "m5.xlarge"
}

variable "emr_instance_count" {
  description = "Number of EMR instances"
  type        = number
  default     = 3
}