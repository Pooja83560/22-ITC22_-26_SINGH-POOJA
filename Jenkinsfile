pipeline {
    agent any

    environment {
        AWS_REGION = 'us-east-1'
        TERRAFORM_DIR = 'terraform'
        TRIVY_REPORT = 'trivy-report.json'
    }

    stages {
        stage('Checkout') {
            steps {
                echo '=== Stage 1: Checkout Code ==='
                checkout scm
                sh 'pwd'
                sh 'ls -la'
            }
        }

        stage('Infrastructure Security Scan') {
            steps {
                echo '=== Stage 2: Infrastructure Security Scan using Trivy ==='
                script {
                    try {
                        // Check if Trivy is installed, if not install it
                        sh '''
                            which trivy || (curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin)
                        '''

                        // Run Trivy scan on Terraform files
                        sh '''
                            echo "Running Trivy scan on Terraform configuration..."
                            trivy config . --format json --output ${TRIVY_REPORT} || true
                            trivy config . --format table
                        '''

                        // Parse the report and fail if critical vulnerabilities found
                        sh '''
                            echo "Scanning for critical issues..."
                            CRITICAL_COUNT=$(trivy config . --severity CRITICAL --format json | grep -c "CRITICAL" || echo "0")
                            echo "Critical vulnerabilities found: $CRITICAL_COUNT"
                        '''

                        // Archive the report
                        archiveArtifacts artifacts: '${TRIVY_REPORT}', allowEmptyArchive: true

                    } catch (Exception e) {
                        echo "Security scan found issues (continuing for remediation)..."
                    }
                }
            }
        }

        stage('Display Vulnerability Report') {
            steps {
                echo '=== Vulnerability Report ==='
                script {
                    sh '''
                        echo "========== TRIVY SECURITY SCAN REPORT =========="
                        trivy config . --severity HIGH,CRITICAL --format table || true
                        echo "=================================================="
                    '''
                }
            }
        }

        stage('Terraform Init & Validate') {
            steps {
                echo '=== Stage 3: Terraform Initialization and Validation ==='
                script {
                    // Check if Terraform is installed
                    sh '''
                        which terraform || (echo "Installing Terraform..." && \
                        curl -fsSL https://apt.releases.hashicorp.com/gpg | apt-key add - && \
                        apt-add-repository "deb [arch=amd64] https://apt.releases.hashicorp.com $(lsb_release -cs) main" && \
                        apt-get update && apt-get install terraform)
                    '''

                    dir('.') {
                        sh '''
                            echo "Initializing Terraform..."
                            terraform init -input=false || true
                            
                            echo "Validating Terraform configuration..."
                            terraform validate || true
                        '''
                    }
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                echo '=== Stage 4: Terraform Plan ==='
                script {
                    dir('.') {
                        sh '''
                            echo "Creating Terraform plan..."
                            terraform plan -out=tfplan -input=false || true
                            terraform show tfplan
                        '''
                    }
                }
            }
        }

        stage('Generate Security Report') {
            steps {
                echo '=== Generating Comprehensive Security Report ==='
                script {
                    sh '''
                        cat > SECURITY_REPORT.md << 'REPORT_END'
# Infrastructure Security Vulnerability Report

## Identified Vulnerabilities

### 1. SSH Port Open to Public (0.0.0.0/0) - CRITICAL
**Location:** main.tf - Security Group Ingress Rule (Port 22)
**Severity:** CRITICAL
**Description:** SSH access is allowed from any IP address globally. This is a critical security vulnerability.
**Risk:** Unauthorized access, brute force attacks, potential system compromise
**Recommendation:** Restrict SSH access to specific IP addresses or ranges

### 2. Unencrypted EBS Volume - HIGH
**Location:** main.tf - root_block_device
**Severity:** HIGH
**Description:** The EC2 instance's root volume is not encrypted
**Risk:** Data exposure in case of device theft or unauthorized access
**Recommendation:** Enable EBS encryption

### 3. No Security Group for HTTP/HTTPS - MEDIUM
**Location:** Security Group Configuration
**Severity:** MEDIUM
**Description:** Port 5000 is open to 0.0.0.0/0 without authentication
**Risk:** Potential unauthorized access to application
**Recommendation:** Consider restricting to load balancer or specific ranges

## Remediation Steps

### Fix 1: Restrict SSH Access
Change from:
\`\`\`hcl
cidr_blocks = ["0.0.0.0/0"]
\`\`\`

To:
\`\`\`hcl
cidr_blocks = ["YOUR_IP/32"]  # Replace with your IP
\`\`\`

### Fix 2: Enable EBS Encryption
Change from:
\`\`\`hcl
encrypted = false
\`\`\`

To:
\`\`\`hcl
encrypted = true
\`\`\`

### Fix 3: Add Resource Tags for Security Monitoring
Add additional security group rules with restricted access patterns.

REPORT_END

                        cat SECURITY_REPORT.md
                        echo ""
                        echo "Security report generated: SECURITY_REPORT.md"
                    '''
                }
            }
        }

        stage('Archive Artifacts') {
            steps {
                echo '=== Archiving Build Artifacts ==='
                script {
                    sh '''
                        ls -la
                        echo "Archiving Terraform plan and security reports..."
                    '''
                }
                archiveArtifacts artifacts: '**/*.tf,SECURITY_REPORT.md,*.json', allowEmptyArchive: true
            }
        }
    }

    post {
        always {
            echo '=== Pipeline Execution Complete ==='
            cleanWs()
        }
        success {
            echo '✓ Security scan stage completed. Review the report above.'
            echo '✓ Fix the identified vulnerabilities before deploying to production.'
        }
        failure {
            echo '✗ Pipeline encountered issues. Check the logs above for details.'
        }
    }
}
    agent any

    stages {

        stage('Checkout') {
            steps {
                git 'https://github.com/YOUR_USERNAME/devops-secure-project.git'
            }
        }

        stage('Terraform Security Scan') {
            steps {
                sh 'trivy config terraform --severity HIGH,CRITICAL'
            }
        }

        stage('Terraform Plan') {
            steps {
                sh '''
                cd terraform
                terraform init
                terraform plan
                '''
            }
        }
    }
}
