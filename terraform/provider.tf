terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "DevOps-Security-Project"
      CreatedBy   = "Terraform"
      CreatedAt   = timestamp()
      Environment = var.environment
    }
  }
}