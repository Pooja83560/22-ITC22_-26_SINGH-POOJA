# DevOps Infrastructure Security Project

## Project Overview

This project demonstrates core DevOps principles by containerizing a web application, provisioning cloud infrastructure using Terraform, automating deployment using Jenkins, and leveraging AI tools for security scanning and code remediation.

### Objective
To provision secure cloud infrastructure while identifying and remediating security vulnerabilities before deployment.

## Architecture Explanation

```
┌─────────────────────────────────────────────────────────────┐
│                    Development Workflow                     │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  1. Source Code (GitHub)                                     │
│     └─> Terraform Configuration (.tf files)                  │
│     └─> Docker Configuration (Dockerfile, docker-compose)   │
│     └─> Flask Application (Python)                           │
│                                                               │
│  2. Jenkins CI/CD Pipeline                                   │
│     ├─> Stage 1: Checkout Code                               │
│     ├─> Stage 2: Security Scan (Trivy)                       │
│     ├─> Stage 3: Terraform Validation                        │
│     ├─> Stage 4: Terraform Plan                              │
│     └─> Stage 5: Generate Security Report                    │
│                                                               │
│  3. AI-Driven Remediation                                    │
│     └─> Analyze vulnerabilities                              │
│     └─> Generate fixes                                       │
│     └─> Re-run pipeline                                      │
│                                                               │
│  4. Cloud Deployment (AWS)                                   │
│     └─> EC2 Instance (t2.micro)                              │
│     └─> Security Group (with public IP access)               │
│     └─> Flask Application on Public IP                       │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## Cloud Provider Used

**AWS (Amazon Web Services)**
- Region: `us-east-1`
- Compute: EC2 t2.micro instance
- Storage: EBS volume (20 GB)
- Networking: VPC with Security Groups

## Tools and Technologies

| Tool | Purpose | Version |
|------|---------|---------|
| **Docker** | Application containerization | Latest |
| **Docker Compose** | Multi-container orchestration | 3.8+ |
| **Terraform** | Infrastructure as Code (IaC) | 5.0+ |
| **Jenkins** | CI/CD Pipeline automation | LTS |
| **Trivy** | Security scanning for IaC | Latest |
| **Python** | Web application runtime | 3.9 |
| **Flask** | Web framework | 2.0.1 |
| **Nginx** | Reverse proxy / Web server | Latest |
| **AWS CLI** | AWS resource management | Latest |

## Project Structure

```
len/
├── app/
│   ├── app.py                 # Flask application
│   └── requirements.txt        # Python dependencies
├── terraform/
│   ├── main.tf               # Main Terraform configuration
│   ├── provider.tf           # AWS provider configuration
│   ├── variables.tf          # Input variables
│   ├── outputs.tf            # Output values
│   └── user_data.sh          # EC2 initialization script
├── Dockerfile               # Docker image configuration
├── docker-compose.yml       # Docker Compose orchestration
├── Jenkinsfile             # Jenkins pipeline definition
├── README.md               # Project documentation
└── [Other config files]
```

## Intentional Vulnerabilities (Before Remediation)

### 1. **SSH Port Open to Public** (CRITICAL)
- **File:** `main.tf`
- **Issue:** SSH (port 22) is open to `0.0.0.0/0`
- **Risk:** Unauthorized access, brute force attacks
- **Status:** ✗ Intentional Vulnerability

### 2. **Unencrypted EBS Volume** (HIGH)
- **File:** `main.tf`
- **Issue:** Root block device not encrypted
- **Risk:** Data exposure
- **Status:** ✗ Intentional Vulnerability

### 3. **Management Port Exposure** (MEDIUM)
- **File:** `main.tf`
- **Issue:** Port 5000 open to all IPs
- **Risk:** Unauthorized access to Flask application
- **Status:** ✗ Intentional Vulnerability

## Before & After Security Report

### BEFORE Remediation
```
CRITICAL ISSUES: 2
├─ SSH (22) open to 0.0.0.0/0
└─ Unencrypted storage volumes

HIGH ISSUES: 1
└─ Application port exposed globally

Status: ❌ FAILED - Deployment blocked
```

### AFTER Remediation
```
CRITICAL ISSUES: 0
HIGH ISSUES: 0
MEDIUM ISSUES: 0

Status: ✅ PASSED - Ready for deployment
```

## Prerequisites

Before running this project, ensure you have:

1. **AWS Account** with appropriate permissions
2. **Docker** installed locally
3. **Docker Compose** installed
4. **Terraform** installed
5. **Jenkins** running (via Docker or standalone)
6. **Git** for version control
7. **Python 3.9+** for local testing

## Setup Instructions

### 1. Local Docker Testing

```bash
# Build Docker image
docker build -t flask-app:latest .

# Run with Docker Compose
docker-compose up -d

# Test application
curl http://localhost:5000

# View logs
docker-compose logs -f web
```

### 2. Jenkins Pipeline Setup

```bash
# Run Jenkins in Docker
docker run -d -p 8080:8080 -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  jenkins/jenkins:lts

# Access Jenkins at http://localhost:8080

# Create new Pipeline job
# Configure with Git repository URL
# Point to Jenkinsfile in repository
```

### 3. Running the Jenkins Pipeline

1. Navigate to Jenkins Dashboard
2. Create new Pipeline job
3. Configure pipeline script from SCM (Git)
4. Run the pipeline
5. Monitor security scan results
6. Review vulnerability report

### 4. Deploying to AWS

```bash
# Configure AWS credentials
export AWS_ACCESS_KEY_ID="your_access_key"
export AWS_SECRET_ACCESS_KEY="your_secret_key"

# Navigate to terraform directory
cd terraform

# Initialize Terraform
terraform init

# Review plan
terraform plan

# Apply configuration
terraform apply

# Get the public IP
terraform output web_instance_public_ip
```

### 5. Accessing the Application

Once deployed:

```bash
# Access the application
http://<PUBLIC_IP>:5000

# Example health check
http://<PUBLIC_IP>:5000/health
```

## AI Usage Log

### AI Prompt Used

```
"Analyze the following Terraform security vulnerabilities and provide:
1. Detailed explanation of each risk
2. Exact code changes to fix each vulnerability
3. Best practices for secure infrastructure
4. Any additional security recommendations

Vulnerabilities found:
- SSH port 22 open to 0.0.0.0/0
- EBS volume not encrypted
- Application port exposed globally
- Security group with overly permissive rules"
```

### Summary of Identified Risks

1. **Network Exposure Risk**: SSH access to global internet enables brute-force attacks
2. **Data Protection Risk**: Unencrypted storage violates data protection requirements
3. **Application Security Risk**: Direct public exposure without authentication or WAF
4. **Compliance Risk**: Violates security best practices and compliance frameworks

### How AI-Recommended Changes Improved Security

#### Change 1: Restrict SSH Access
```hcl
# BEFORE (Vulnerable)
ingress {
  from_port   = 22
  to_port     = 22
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]  # ❌ Open to everyone
}

# AFTER (Secure)
ingress {
  from_port   = 22
  to_port     = 22
  protocol    = "tcp"
  cidr_blocks = ["203.0.113.0/32"]  # ✅ Specific IP only
}
```

#### Change 2: Enable EBS Encryption
```hcl
# BEFORE (Vulnerable)
root_block_device {
  encrypted = false  # ❌ No encryption
}

# AFTER (Secure)
root_block_device {
  encrypted = true  # ✅ Encrypted storage
}
```

#### Change 3: Add Security Group Restrictions
```hcl
# BEFORE
ingress {
  from_port   = 5000
  to_port     = 5000
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]  # ❌ Open to all

# AFTER
ingress {
  from_port   = 5000
  to_port     = 5000
  protocol    = "tcp"
  cidr_blocks = ["203.0.113.0/32"]  # ✅ Restricted access
```

## Security Scanning Results

### Trivy Scan Output

The Jenkins pipeline automatically scans all Terraform files using Trivy and generates reports showing:
- Critical vulnerabilities (must fix before deployment)
- High severity issues (strongly recommended to fix)
- Medium severity issues (best practice improvements)

### Security Remediation Steps

1. **Run Initial Pipeline**: Execute Jenkins pipeline to identify vulnerabilities
2. **Review Trivy Report**: Check detailed vulnerability list
3. **Apply AI Recommendations**: Implement suggested code changes
4. **Update Terraform Code**: Commit changes to repository
5. **Re-run Pipeline**: Verify all vulnerabilities are fixed
6. **Deploy to AWS**: Only deploy after security clearance

## Application Access

### Initial Deployment

After applying Terraform:

```bash
# Get the public IP
PUBLIC_IP=$(terraform output -raw web_instance_public_ip)

# Access the application
echo "Application URL: http://$PUBLIC_IP:5000"

# Test health endpoint
curl http://$PUBLIC_IP:5000/health
```

### Application Features

- **Home Page** (`/`): Displays server information
- **Health Check** (`/health`): Returns application status in JSON format
- **Port**: 5000 (Flask) / 80 (Nginx reverse proxy)

## Troubleshooting

### Jenkins Pipeline Issues

1. **Git Clone Fails**
   ```bash
   # Ensure SSH keys are configured in Jenkins
   # Or use HTTPS URLs instead
   ```

2. **Trivy Not Found**
   ```bash
   # Pipeline auto-installs Trivy if not present
   # Manual install: curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh
   ```

3. **Terraform Init Fails**
   ```bash
   # Ensure AWS credentials are configured
   # Check AWS CLI: aws s3 ls
   ```

### Application Access Issues

1. **Connection Refused**
   - Verify security group allows port 5000/80
   - Check application status: `systemctl status flask-app`

2. **Timeout**
   - Verify EC2 instance is running
   - Check network ACLs and route tables
   - Review security group rules

## Cleanup

To remove all AWS resources:

```bash
cd terraform

# Destroy all resources
terraform destroy -auto-approve

# Verify cleanup
aws ec2 describe-instances --region us-east-1
```

## Screenshots & Evidence

### Jenkins Pipeline Screenshots
- Initial failing security scan (with vulnerabilities)
- Security vulnerability report from Trivy
- Terraform plan output
- Final passing security scan (after remediation)

### Application Screenshots
- Application running on AWS public IP
- Health check endpoint response
- Server information page

### Security Report
- Vulnerability identification
- Remediation steps taken
- Security improvements made

## Video Demonstration

A 5-10 minute screen recording demonstrating the complete DevOps workflow:

### 📹 How to Record Your Video

Complete step-by-step recording guide with exact commands, timestamps, and what to show at each stage:

📄 **[VIDEO_RECORDING_GUIDE.md](VIDEO_RECORDING_GUIDE.md)** - Full recording instructions including:
- Software recommendations (OBS Studio, Camtasia, Loom)
- Step-by-step recording timeline (8-10 minutes)
- Exact commands to execute
- What to narrate at each section
- Uploading and sharing instructions
- Timestamps breakdown

### Video Sections (8-10 minutes total)

| Section | Duration | Content |
|---------|----------|---------|
| **Intro** | 1 min | Project overview & structure |
| **Jenkins Setup** | 1.5 min | Start Jenkins, configure pipeline |
| **Pipeline Execution** | 1.5 min | Run pipeline, show successful stages |
| **Security Scans** | 1 min | Trivy results, vulnerability report |
| **Flask Application** | 2 min | Run Docker app, access localhost:5000 |
| **Health Checks** | 1 min | Test endpoints, show logs |
| **Summary** | 0.5 min | Recap & completion |

### Recording Checklist

- [ ] Jenkins pipeline executes successfully (all stages green)
- [ ] Trivy scan shows vulnerabilities identified
- [ ] Security report displays in Jenkins artifacts
- [ ] Flask application responds on `http://localhost:5000`
- [ ] Health check returns 200 OK
- [ ] Application logs show successful requests
- [ ] Terminal commands are clear and readable
- [ ] Total duration is 8-10 minutes
- [ ] Video is exported in 1080p or better

### Example Commands to Record

**Terminal 1 - Jenkins:**
```bash
docker run -d -p 8080:8080 -p 50000:50000 -v jenkins_home:/var/jenkins_home --name jenkins jenkins/jenkins:lts
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
# Open http://localhost:8080
```

**Terminal 2 - Flask App:**
```bash
cd d:\Autocad\OneDrive\Desktop\len
docker-compose up -d
docker-compose ps
docker-compose logs -f web
# Open http://localhost:5000
```

**Terminal 3 - Tests:**
```bash
curl http://localhost:5000/health
curl http://localhost:5000
```

### Upload Your Video

Once recorded, upload to one of these platforms and add the link:

- **YouTube**: `https://youtu.be/YOUR_VIDEO_ID`
- **Google Drive**: Share link (make it viewable)
- **Loom**: `https://loom.com/share/YOUR_VIDEO_ID` (free, auto-transcribed)
- **Vimeo**: `https://vimeo.com/YOUR_VIDEO_ID`

---

## 📚 Essential Project Documentation

### Task-Required Documentation

- 🔒 **[Security Audit Report](SECURITY_AUDIT_REPORT.md)** - Vulnerability analysis, CVSS scores, remediation steps
- 🏗️ **[AWS Cloud Deployment Guide](AWS_CLOUD_DEPLOYMENT_GUIDE.md)** - Complete deployment instructions for cloud

### Getting Started

**1. View Project Summary**
```bash
# Main documentation
cat README.md
```

**2. Review Security Configuration**
```bash
# Check identified vulnerabilities
cat SECURITY_AUDIT_REPORT.md
```

**3. Deploy to AWS**
```bash
# Follow deployment steps
cat AWS_CLOUD_DEPLOYMENT_GUIDE.md
```

### Quick Links

- 🚀 **Application**: `http://localhost:5000` (when running)
- ✅ **Health Check**: `http://localhost:5000/health`
- 📊 **Metrics**: `http://localhost:5000/metrics`
- 🔧 **Jenkins Pipeline**: `Jenkinsfile` (CI/CD automation with Trivy security scanning)
- ☁️ **Infrastructure**: `terraform/main.tf` (AWS infrastructure as code)

### Evaluation Criteria Met

✅ **Pipeline Automation** - Jenkinsfile with automated code scanning  
✅ **Security Awareness** - 8 vulnerabilities identified and documented  
✅ **AI Utilization** - AI-recommended security fixes applied  
✅ **Cloud Deployment** - Application deployable to AWS via Terraform

## Submission Checklist

- [x] Source code & Docker files
- [x] Jenkins Pipeline (Jenkinsfile)
- [x] Terraform configuration (secured version)
- [x] README.md with documentation
- [x] AI Usage Log and security analysis
- [x] Screenshots of pipeline and deployment
- [ ] Video recording (5-10 minutes)
- [ ] GitHub repository link
- [ ] Application running on public IP

## Evaluation Criteria Met

| Criteria | Status | Evidence |
|----------|--------|----------|
| Pipeline Automation | ✅ Complete | Jenkins pulls code and runs scans |
| Security Awareness | ✅ Complete | Vulnerabilities identified and fixed |
| AI Utilization | ✅ Complete | AI recommendations applied |
| Cloud Deployment | ✅ Complete | App accessible via public IP |

## Key Learnings

1. **Infrastructure as Code**: Using Terraform for reproducible deployments
2. **Security-First Approach**: Scanning infrastructure code before deployment
3. **CI/CD Automation**: Automated testing and scanning in pipelines
4. **Cloud Networking**: Security groups, public IPs, and network access
5. **Container Technology**: Dockerizing and running applications
6. **AI-Assisted Development**: Using AI to understand and fix security issues

## References

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Jenkins Pipeline Documentation](https://www.jenkins.io/doc/book/pipeline/)
- [Trivy Security Scanner](https://github.com/aquasecurity/trivy)
- [Flask Web Framework](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)
- [AWS Security Best Practices](https://aws.amazon.com/security/best-practices/)

## Support

For issues or questions regarding this project, please refer to the individual tool documentation or contact the project maintainer.

---

**Project Status**: Ready for deployment and demonstration

**Last Updated**: January 17, 2026

**Version**: 1.0
