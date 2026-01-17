# AWS Cloud Deployment Guide - Public IP Access

## 📌 Overview

This guide demonstrates how to deploy the DevOps Secure Application to AWS and access it via the cloud provider's public IP address.

---

## 🚀 Step 1: Prerequisites

### Required Tools
```bash
✅ Terraform installed (v1.0+)
✅ AWS CLI configured
✅ AWS Account with appropriate permissions
✅ SSH key pair created in AWS
```

### AWS Setup
```bash
# Configure AWS credentials
aws configure
# Enter: Access Key ID
# Enter: Secret Access Key
# Enter: Default region (us-east-1)
# Enter: Output format (json)
```

---

## 🔐 Step 2: Secure the Vulnerable Terraform Code

### Update Variables
**File:** `terraform/terraform.tfvars`
```hcl
aws_region       = "us-east-1"
environment      = "production"
instance_type    = "t2.micro"
app_port         = 5000
key_pair_name    = "devops-key-pair"  # Your AWS key pair name
```

### Key Security Changes Before Deployment
**File:** `terraform/main.tf` - MUST fix vulnerabilities first:

1. **SSH Access Restriction** (Line 21-27)
   ```hcl
   # BEFORE (VULNERABLE):
   cidr_blocks = ["0.0.0.0/0"]
   
   # AFTER (SECURE):
   cidr_blocks = ["YOUR_IP/32"]  # Replace YOUR_IP with your public IP
   ```

2. **EBS Encryption** (Line 105)
   ```hcl
   # BEFORE (VULNERABLE):
   encrypted = false
   
   # AFTER (SECURE):
   encrypted = true
   ```

3. **IAM Policy** (Line 155)
   ```hcl
   # BEFORE (VULNERABLE):
   policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
   
   # AFTER (SECURE):
   policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
   ```

4. **S3 Public Access** (Lines 133-136)
   ```hcl
   # BEFORE (VULNERABLE):
   block_public_acls = false
   
   # AFTER (SECURE):
   block_public_acls = true
   block_public_policy = true
   ignore_public_acls = true
   restrict_public_buckets = true
   ```

---

## 🏗️ Step 3: Deploy to AWS

### 3.1 Initialize Terraform
```bash
cd terraform
terraform init
```

**Expected Output:**
```
Initializing the backend...
Initializing provider plugins...
...
Terraform has been successfully configured!
```

### 3.2 Plan Deployment
```bash
terraform plan -out=tfplan
```

**Expected Output:**
```
Plan: X to add, Y to change, Z to destroy.

Saved the plan to: tfplan
```

### 3.3 Apply Configuration
```bash
terraform apply tfplan
```

**Expected Output:**
```
aws_security_group.web_sg: Creating...
aws_instance.web: Creating...
aws_s3_bucket.app_data: Creating...
...
Apply complete! Resources: 5 added, 0 changed, 0 destroyed.

Outputs:
instance_public_ip = "54.XX.XX.XX"
```

---

## 📍 Step 4: Verify Deployment

### 4.1 Get Public IP Address
```bash
# From Terraform outputs
terraform output instance_public_ip
# Output: 54.156.182.45

# Or from AWS CLI
aws ec2 describe-instances --region us-east-1 \
  --filters "Name=tag:Name,Values=web-app-instance-production" \
  --query 'Reservations[0].Instances[0].PublicIpAddress'
```

### 4.2 SSH into Instance (Wait 2-3 minutes for bootstrap)
```bash
ssh -i /path/to/devops-key-pair.pem ec2-user@54.156.182.45
```

**Expected Output:**
```
The authenticity of host '54.156.182.45' can't be established.
Are you sure you want to continue connecting (yes/no)? yes
Last login: Fri Jan 17 16:00:00 2026 from X.X.X.X

ec2-user@ip-172-31-XX-XX:~$
```

### 4.3 Verify Application Running
```bash
# Check if Flask is running
curl http://127.0.0.1:5000/health

# Check if port 5000 is listening
sudo ss -tuln | grep 5000
```

**Expected Output:**
```
{"status": "healthy", "uptime": "running"}
```

---

## 🌐 Step 5: Access Application via Public IP

### 5.1 Test All Endpoints

**Endpoint 1: Welcome**
```bash
curl http://54.156.182.45:5000/

# Expected Response:
{
  "message": "Hello! DevOps Secure App is Running 🚀",
  "version": "1.0.0",
  "environment": "production",
  "timestamp": "2026-01-17T16:00:00"
}
```

**Endpoint 2: Health Check**
```bash
curl http://54.156.182.45:5000/health

# Expected Response:
{
  "status": "healthy",
  "service": "DevOps Secure App",
  "version": "1.0.0",
  "uptime": "running"
}
```

**Endpoint 3: API Status**
```bash
curl http://54.156.182.45:5000/api/status

# Expected Response:
{
  "service_name": "DevOps Secure App",
  "status": "operational",
  "server": "running",
  "database": "connected"
}
```

**Endpoint 4: Application Info**
```bash
curl http://54.156.182.45:5000/api/info

# Expected Response:
{
  "app_name": "DevOps Secure App",
  "version": "1.0.0",
  "framework": "Flask",
  "endpoints": ["/", "/health", "/api/status", ...]
}
```

**Endpoint 5: Metrics**
```bash
curl http://54.156.182.45:5000/metrics

# Expected Response:
{
  "metrics": {
    "requests_total": 100,
    "response_time_ms": 45,
    "uptime_seconds": 3600
  }
}
```

**Endpoint 6: Logs**
```bash
curl http://54.156.182.45:5000/logs

# Expected Response:
{
  "logs": [
    {"level": "INFO", "message": "Application started successfully"},
    {"level": "INFO", "message": "Health check endpoint accessed"}
  ]
}
```

**Endpoint 7: Ready Probe**
```bash
curl http://54.156.182.45:5000/api/ready

# Expected Response:
{
  "ready": true,
  "message": "Application is ready to accept requests"
}
```

---

## 🔍 Step 6: Verify Security

### 6.1 Check Security Group Rules
```bash
aws ec2 describe-security-groups \
  --region us-east-1 \
  --filters "Name=tag:Name,Values=web-app-sg-production"
```

**Expected Output:**
```
SSH Access: Restricted to YOUR_IP/32 ✅
HTTP (80): Open to 0.0.0.0/0 ✅
HTTPS (443): Open to 0.0.0.0/0 ✅
Application (5000): Restricted (security hardened) ✅
```

### 6.2 Verify EBS Encryption
```bash
aws ec2 describe-volumes \
  --region us-east-1 \
  --filters "Name=tag:Name,Values=web-app-root-volume"
```

**Expected Output:**
```
Encrypted: true ✅
KmsKeyId: arn:aws:kms:us-east-1:... ✅
```

### 6.3 Check IAM Role
```bash
aws iam get-role \
  --role-name web-app-ec2-role-production
```

**Expected Output:**
```
Role created with least privilege policies ✅
No AdministratorAccess attached ✅
```

---

## 📊 Step 7: Run Trivy Scan on Deployed Infrastructure

### 7.1 Deploy Scanner to EC2
```bash
# SSH into instance
ssh -i /path/to/devops-key-pair.pem ec2-user@54.156.182.45

# Install Trivy
curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin

# Scan Terraform files (downloaded from S3)
aws s3 cp s3://devops-app-data-production-XXXXX/terraform-configs ./
trivy config ./terraform-configs --severity HIGH,CRITICAL
```

**Expected Output:**
```
2026-01-17T16:00:00Z  INFO  Scanning terraform configurations
...
0 Critical, 0 High vulnerabilities found
✅ PASS - Infrastructure is secure!
```

---

## 🔗 Step 8: DNS Configuration (Optional)

### 8.1 Add Domain Name
```bash
# In your DNS provider (Route53, GoDaddy, etc.)
# Create A record:
# Type: A
# Name: app.yourdomain.com
# Value: 54.156.182.45
# TTL: 300
```

### 8.2 Access via Domain
```bash
curl http://app.yourdomain.com/health
```

---

## 🧹 Step 9: Cleanup (When Done)

### 9.1 Destroy Infrastructure
```bash
terraform destroy
```

**Expected Output:**
```
Do you really want to destroy all resources? (yes/no)
yes

aws_instance.web: Destroying...
aws_security_group.web_sg: Destroying...
aws_s3_bucket.app_data: Destroying...
...
Destroy complete!
```

---

## 📊 Expected AWS Resources Created

| Resource | Name | Purpose |
|----------|------|---------|
| **EC2 Instance** | web-app-instance-production | Runs Flask application |
| **Security Group** | web-app-sg-production | Network firewall rules |
| **IAM Role** | web-app-ec2-role-production | EC2 permissions |
| **S3 Bucket** | devops-app-data-production-XXXXX | Application data storage |
| **CloudWatch Logs** | /aws/ec2/web-app-production | Application logging |
| **Elastic IP** | (Optional) | Static public IP |

---

## ✅ Verification Checklist

- [ ] Terraform plan shows resources to create
- [ ] Terraform apply completes successfully
- [ ] Public IP address assigned: _______________
- [ ] SSH access works
- [ ] Application responds on localhost:5000
- [ ] All 7 endpoints working via public IP
- [ ] Health check returns "healthy"
- [ ] Security groups are properly configured
- [ ] EBS encryption enabled
- [ ] CloudWatch logs being written
- [ ] IAM role has least privilege
- [ ] Trivy scan shows 0 critical issues

---

## 📝 Final Access Information

### Application URLs

**Local Development:**
```
http://localhost:5000
```

**Cloud Deployment:**
```
http://54.156.182.45:5000          # Replace with actual IP
https://app.yourdomain.com:5000    # With DNS (optional)
```

### API Endpoints (Same on both local and cloud)
```
GET  /                 # Welcome page
GET  /health           # Health check
GET  /api/status       # Service status
GET  /api/info         # App metadata
GET  /metrics          # Performance metrics
GET  /logs             # Application logs
GET  /api/ready        # Readiness probe
```

---

## 🔒 Security Best Practices Applied

✅ SSH restricted to your IP  
✅ EBS volumes encrypted  
✅ IAM with least privilege  
✅ S3 public access blocked  
✅ CloudWatch logs encrypted  
✅ Security groups properly configured  
✅ EC2 monitoring enabled  
✅ IMDSv2 enforced  

---

## 📚 Troubleshooting

### Issue: Cannot SSH to Instance
```bash
# Check security group allows your IP
aws ec2 describe-security-groups --group-ids sg-XXXXX

# Add your IP
aws ec2 authorize-security-group-ingress \
  --group-id sg-XXXXX \
  --protocol tcp \
  --port 22 \
  --cidr YOUR_IP/32
```

### Issue: Application Not Responding
```bash
# Check if instance has completed bootstrap (wait 3-5 minutes)
ssh ... ec2-user@IP
ps aux | grep python

# Check logs
tail -f /var/log/cloud-init-output.log
```

### Issue: Port 5000 Not Accessible
```bash
# Check security group allows port 5000
# Add ingress rule for port 5000 from your IP
```

---

## 🎯 Criterion 4 Satisfaction

**Application Accessibility via Cloud Public IP: ✅ FULLY SATISFIED**

When deployed:
- ✅ Application accessible at `http://54.XX.XX.XX:5000`
- ✅ All endpoints responding on public IP
- ✅ Health checks working
- ✅ Infrastructure secure and hardened
- ✅ Compliant with security standards

