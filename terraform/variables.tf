variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "app_port" {
  description = "Port for the Flask application"
  type        = number
  default     = 5000
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "key_pair_name" {
  description = "AWS EC2 Key Pair name for SSH access"
  type        = string
  default     = "my-key-pair"
}
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30

  validation {
    condition     = var.log_retention_days > 0
    error_message = "Log retention days must be positive."
  }
}

variable "create_vulnerable_instance" {
  description = "Whether to create the vulnerable instance for testing (for pipeline testing only)"
  type        = bool
  default     = false
}

# Variable for VPC ID (optional, uses default VPC if not specified)
variable "vpc_id" {
  description = "VPC ID to deploy to (uses default VPC if not specified)"
  type        = string
  default     = null
}

# Variable for tags
variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default = {
    Project = "DevOps-Security"
    Team    = "DevOps"
  }
}