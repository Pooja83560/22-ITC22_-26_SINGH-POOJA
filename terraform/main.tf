# VULNERABLE VERSION - Main Terraform Configuration
# This version contains intentional security vulnerabilities for demonstration
# These will be fixed using AI-driven remediation in the assignment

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
}

# VULNERABLE: Security Group with overly permissive rules
resource "aws_security_group" "web_sg" {
  name        = "web-app-sg-${var.environment}"
  description = "Security group for web application"

  # VULNERABILITY 1: SSH (port 22) open to 0.0.0.0/0
  ingress {
    description = "SSH access - PUBLICLY EXPOSED"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # SECURITY ISSUE: Open to all IPs
  }

  # HTTP traffic
  ingress {
    description = "HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # VULNERABILITY 2: Application port exposed without restrictions
  ingress {
    description = "Application port"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # SECURITY ISSUE: No IP restrictions
  }

  # VULNERABILITY 3: Management port exposed
  ingress {
    description = "RDP port - VULNERABILITY"
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # SECURITY ISSUE: Publicly accessible
  }

  # HTTPS traffic
  ingress {
    description = "HTTPS traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Egress - Unrestricted
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "web-app-sg"
    Environment = var.environment
  }
}

# Get latest Ubuntu AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# VULNERABLE: EC2 Instance without proper encryption and monitoring
resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = var.key_pair_name

  # VULNERABILITY 4: EBS volumes not encrypted
  root_block_device {
    volume_type           = "gp2"
    volume_size           = 20
    encrypted             = false  # SECURITY ISSUE: Unencrypted disk volumes
    delete_on_termination = true

    tags = {
      Name = "web-app-root-volume"
    }
  }

  user_data = base64encode(file("${path.module}/user_data.sh"))

  tags = {
    Name        = "web-app-instance-${var.environment}"
    Environment = var.environment
    Type        = "web-server"
  }

  monitoring = false  # SECURITY ISSUE: Detailed monitoring disabled

  depends_on = [aws_security_group.web_sg]
}

# VULNERABLE: S3 bucket without encryption
resource "aws_s3_bucket" "app_data" {
  bucket = "devops-app-data-${var.environment}-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "app-data-bucket"
    Environment = var.environment
  }
}

# VULNERABILITY 5: Public access not blocked
resource "aws_s3_bucket_public_access_block" "app_data" {
  bucket = aws_s3_bucket.app_data.id

  block_public_acls       = false  # SECURITY ISSUE
  block_public_policy     = false  # SECURITY ISSUE
  ignore_public_acls      = false  # SECURITY ISSUE
  restrict_public_buckets = false  # SECURITY ISSUE
}

# VULNERABILITY 6: IAM Role - OVERLY PERMISSIVE with Admin policy
resource "aws_iam_role" "ec2_role" {
  name = "web-app-ec2-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "web-app-ec2-role"
    Environment = var.environment
  }
}

# VULNERABILITY 7: Admin policy attached to EC2 role
resource "aws_iam_role_policy_attachment" "ec2_admin" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"  # SECURITY ISSUE: Overly permissive
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "web-app-instance-profile-${var.environment}"
  role = aws_iam_role.ec2_role.name
}

data "aws_caller_identity" "current" {}

# VULNERABILITY 8: CloudWatch log group - NO ENCRYPTION
resource "aws_cloudwatch_log_group" "app_logs" {
  name              = "/aws/ec2/web-app-${var.environment}"
  retention_in_days = 3  # SECURITY ISSUE: Very short retention

  # No KMS key specified - logs not encrypted

  tags = {
    Name        = "web-app-logs"
    Environment = var.environment
  }
}

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# CloudWatch Log Group for application logs
resource "aws_cloudwatch_log_group" "web_app_logs" {
  name              = "/aws/ec2/web-app-${var.environment}"
  retention_in_days = var.log_retention_days

  tags = {
    Environment = var.environment
  }
}

# Security Group for the ORIGINAL vulnerable configuration (for comparison/testing)
resource "aws_security_group" "web_sg_vulnerable" {
  name        = "web-app-sg-vulnerable-${var.environment}"
  description = "VULNERABLE configuration - DO NOT USE IN PRODUCTION"

  ingress {
    description = "SSH access - INTENTIONAL VULNERABILITY - Open to world"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # ❌ VULNERABLE
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # ❌ VULNERABLE
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "web-app-sg-vulnerable"
    Environment = "vulnerable-for-testing"
    Warning     = "DO NOT USE IN PRODUCTION"
  }
}

# Placeholder EC2 instance using vulnerable security group (for pipeline testing)
resource "aws_instance" "web_vulnerable" {
  count                  = var.create_vulnerable_instance ? 1 : 0
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web_sg_vulnerable.id]

  root_block_device {
    volume_type           = "gp2"
    volume_size           = 20
    delete_on_termination = true
    encrypted             = false  # ❌ VULNERABLE - Not encrypted
  }

  tags = {
    Name        = "web-app-vulnerable"
    Environment = "vulnerable-for-testing"
    Warning     = "DO NOT USE IN PRODUCTION"
  }

  depends_on = [aws_security_group.web_sg_vulnerable]
}