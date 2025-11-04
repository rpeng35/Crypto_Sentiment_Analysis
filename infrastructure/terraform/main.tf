terraform {
  backend "s3" {
    bucket = "sparkling-water-tf-state-use1"
    key    = "sparkling-water/infrastructure/terraform.tfstate"
    region = "us-east-1"
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }
  required_version = ">= 1.2"
}

provider "aws" {
  region = var.aws_region
}

# Local values for resource naming
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# Get subnets for the infrastructure
module "subnets" {
  source = "./modules/subnets"
}

