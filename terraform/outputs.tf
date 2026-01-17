# Outputs for the Terraform configuration

# VULNERABLE Instance Outputs (for comparison and testing)
output "web_instance_id" {
  description = "ID of the EC2 instance (VULNERABLE VERSION)"
  value       = aws_instance.web.id
}

output "web_instance_public_ip" {
  description = "Public IP address of the web server (VULNERABLE VERSION)"
  value       = aws_instance.web.public_ip
}

output "web_instance_public_dns" {
  description = "Public DNS name of the web server (VULNERABLE VERSION)"
  value       = aws_instance.web.public_dns
}

output "web_app_url" {
  description = "URL to access the Flask application (VULNERABLE)"
  value       = "http://${aws_instance.web.public_ip}:${var.app_port}"
}

output "web_app_health_check_url" {
  description = "Health check endpoint URL (VULNERABLE)"
  value       = "http://${aws_instance.web.public_ip}:${var.app_port}/health"
}

output "ssh_command" {
  description = "Command to SSH into the instance"
  value       = "ssh -i your_key_pair.pem ec2-user@${aws_instance.web.public_ip}"
}

# Security Group Information
output "security_group_id" {
  description = "ID of the security group (VULNERABLE VERSION)"
  value       = aws_security_group.web_sg.id
}

output "security_group_name" {
  description = "Name of the security group"
  value       = aws_security_group.web_sg.name
}

# S3 Bucket Information
output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.app_data.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.app_data.arn
}

# Application URLs (All endpoints)
output "application_endpoints" {
  description = "Available application endpoints"
  value = {
    root    = "http://${aws_instance.web.public_ip}:${var.app_port}/"
    health  = "http://${aws_instance.web.public_ip}:${var.app_port}/health"
    status  = "http://${aws_instance.web.public_ip}:${var.app_port}/api/status"
    info    = "http://${aws_instance.web.public_ip}:${var.app_port}/api/info"
    metrics = "http://${aws_instance.web.public_ip}:${var.app_port}/metrics"
    logs    = "http://${aws_instance.web.public_ip}:${var.app_port}/logs"
    ready   = "http://${aws_instance.web.public_ip}:${var.app_port}/api/ready"
  }
}

# CloudWatch Logs
output "cloudwatch_log_group" {
  description = "Name of the CloudWatch log group"
  value       = aws_cloudwatch_log_group.app_logs.name
}

output "cloudwatch_log_group_arn" {
  description = "ARN of the CloudWatch log group"
  value       = aws_cloudwatch_log_group.app_logs.arn
}

# IAM Role Information
output "iam_role_arn" {
  description = "ARN of the EC2 IAM role"
  value       = aws_iam_role.ec2_role.arn
}

output "iam_instance_profile" {
  description = "Name of the IAM instance profile"
  value       = aws_iam_instance_profile.ec2_profile.name
}

# Environment Information
output "environment" {
  description = "Deployment environment"
  value       = var.environment
}

output "aws_region" {
  description = "AWS region for deployment"
  value       = var.aws_region
}

output "security_group_name_secured" {
  description = "Name of the secured security group"
  value       = aws_security_group.web_sg_secured.name
}

# Vulnerable Instance Outputs (for comparison and testing)
output "web_instance_id_vulnerable" {
  description = "ID of the vulnerable test EC2 instance (if created)"
  value       = try(aws_instance.web_vulnerable[0].id, "Not created")
}

output "web_instance_public_ip_vulnerable" {
  description = "Public IP address of the vulnerable test instance (if created)"
  value       = try(aws_instance.web_vulnerable[0].public_ip, "Not created")
}

# Security Group - Vulnerable (for comparison)
output "security_group_id_vulnerable" {
  description = "ID of the vulnerable security group (for testing)"
  value       = aws_security_group.web_sg_vulnerable.id
}

# CloudWatch Logs
output "cloudwatch_log_group_name" {
  description = "Name of the CloudWatch log group"
  value       = aws_cloudwatch_log_group.web_app_logs.name
}

# IAM Role
output "iam_role_name" {
  description = "Name of the IAM role for the EC2 instance"
  value       = aws_iam_role.web_app_role.name
}

output "iam_role_arn" {
  description = "ARN of the IAM role for the EC2 instance"
  value       = aws_iam_role.web_app_role.arn
}

# Summary outputs
output "deployment_summary" {
  description = "Summary of the deployment"
  value = {
    secured_instance_id   = aws_instance.web_secured.id
    secured_instance_ip   = aws_instance.web_secured.public_ip
    application_url       = "http://${aws_instance.web_secured.public_ip}:${var.app_port}"
    http_url              = "http://${aws_instance.web_secured.public_ip}"
    security_group_id     = aws_security_group.web_sg_secured.id
    region                = var.aws_region
    environment           = var.environment
  }
}

# Instructions for access
output "access_instructions" {
  description = "Instructions to access the deployed application"
  value = <<-EOT
    
    ╔════════════════════════════════════════════════════════════╗
    ║       Application Access Instructions                      ║
    ╠════════════════════════════════════════════════════════════╣
    ║                                                              ║
    ║  1. Application Home Page (Flask):                          ║
    ║     http://${aws_instance.web_secured.public_ip}:${var.app_port}
    ║                                                              ║
    ║  2. Application via Nginx (Proxy):                          ║
    ║     http://${aws_instance.web_secured.public_ip}
    ║                                                              ║
    ║  3. Health Check Endpoint:                                  ║
    ║     http://${aws_instance.web_secured.public_ip}:${var.app_port}/health
    ║                                                              ║
    ║  4. SSH Access (after adding security group rule):          ║
    ║     ssh -i your_key_pair.pem ubuntu@${aws_instance.web_secured.public_ip}
    ║                                                              ║
    ║  Instance Details:                                          ║
    ║    - Instance ID: ${aws_instance.web_secured.id}
    ║    - Private IP: ${aws_instance.web_secured.private_ip}
    ║    - Region: ${var.aws_region}
    ║    - Environment: ${var.environment}
    ║                                                              ║
    ╚════════════════════════════════════════════════════════════╝
  EOT
}
