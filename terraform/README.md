# Terraform Infrastructure

This directory contains Terraform configurations to provision AWS infrastructure for the multi-container application.

## 📁 Files

- `main.tf` - Main Terraform configuration
- `variables.tf` - Input variable definitions
- `backend.tf` - State backend configuration (optional)
- `user-data.sh` - EC2 initialization script
- `terraform.tfvars.example` - Example variable values

## 🚀 Quick Start

### 1. Prerequisites

```bash
# Install Terraform (if not already installed)
# macOS
brew install terraform

# Linux
wget https://releases.hashicorp.com/terraform/1.7.0/terraform_1.7.0_linux_amd64.zip
unzip terraform_1.7.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# Verify installation
terraform version
```

### 2. Configure AWS Credentials

```bash
# Option 1: AWS CLI
aws configure

# Option 2: Environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="eu-west-1"
```

### 3. Create SSH Key Pair

```bash
# Create key pair in AWS Console or via CLI
aws ec2 create-key-pair \
  --key-name multi-container-app-key \
  --query 'KeyMaterial' \
  --output text > multi-container-app-key.pem

chmod 400 multi-container-app-key.pem
```

### 4. Configure Variables

```bash
# Copy example file
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
nano terraform.tfvars
```

**Required changes in `terraform.tfvars`:**

```hcl
# Change these values!
key_pair_name = "multi-container-app-key"  # Your key pair name

admin_ip_whitelist = [
  "YOUR_PUBLIC_IP/32"  # Get from: curl ifconfig.me
]

app_ip_whitelist = [
  "YOUR_PUBLIC_IP/32"
]

owner = "YourName"
```

### 5. Initialize Terraform

```bash
terraform init
```

### 6. Plan Deployment

```bash
# Review what will be created
terraform plan
```

**Expected resources:**
- 1 EC2 instance (t3.micro)
- 1 Security group
- 1 IAM role
- 1 IAM instance profile

### 7. Deploy Infrastructure

```bash
# Apply changes
terraform apply

# Type 'yes' when prompted
```

### 8. Get Connection Details

```bash
# View all outputs
terraform output

# Specific outputs
terraform output instance_public_ip
terraform output ssh_command
terraform output application_url
```

## 📋 Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `aws_region` | AWS region | eu-west-1 | No |
| `environment` | Environment name | dev | No |
| `project_name` | Project identifier | multi-container-app | No |
| `owner` | Resource owner | DevSecOps-Team | No |
| `instance_type` | EC2 instance type | t3.micro | No |
| `key_pair_name` | SSH key pair name | - | **Yes** |
| `admin_ip_whitelist` | SSH access IPs | ["0.0.0.0/0"] | No |
| `app_ip_whitelist` | App access IPs | ["0.0.0.0/0"] | No |

⚠️ **Security Note**: Always restrict IP access! Replace `0.0.0.0/0` with your specific IP.

## 📤 Outputs

| Output | Description | Example |
|--------|-------------|---------|
| `instance_id` | EC2 instance ID | i-0123456789abcdef0 |
| `instance_public_ip` | Public IP address | 54.123.45.67 |
| `instance_public_dns` | Public DNS name | ec2-54-123-45-67.eu-west-1... |
| `ssh_command` | Ready-to-use SSH command | ssh -i key.pem ec2-user@... |
| `application_url` | Application access URL | http://54.123.45.67:5000 |

## 🔧 Usage Examples

### Deploy with custom instance type

```bash
terraform apply -var="instance_type=t3.small"
```

### Deploy to different region

```bash
terraform apply -var="aws_region=us-east-1"
```

### View state

```bash
# List all resources
terraform state list

# Show specific resource
terraform state show aws_instance.app_server
```

### Update infrastructure

```bash
# Modify terraform.tfvars or .tf files
nano variables.tf

# Plan changes
terraform plan

# Apply changes
terraform apply
```

### Destroy infrastructure

```bash
# Destroy all resources
terraform destroy

# Type 'yes' to confirm
```

## 🔒 Security Features

### Implemented Security Controls

- ✅ **IMDSv2 Required**: Metadata service v2 enforced
- ✅ **Encrypted Storage**: EBS volumes encrypted
- ✅ **IAM Roles**: No hardcoded AWS credentials
- ✅ **Security Groups**: Restricted SSH and app access
- ✅ **SSM Access**: Systems Manager for secure access
- ✅ **Tagging**: Comprehensive resource tagging

### Security Group Rules

```hcl
# SSH - Restricted to admin IPs
Port 22:  admin_ip_whitelist only

# Application - Restricted to app IPs
Port 5000: app_ip_whitelist only

# Outbound - Allow all (for package downloads)
All traffic: 0.0.0.0/0
```

## 🔄 State Management

### Local State (Default)

State is stored in `terraform.tfstate` locally.

⚠️ **Warning**: Local state is not suitable for teams or production!

### Remote State (Recommended)

Uncomment and configure in `backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"
    key            = "multi-container-app/terraform.tfstate"
    region         = "eu-west-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
```

**Setup S3 backend:**

```bash
# Create S3 bucket
aws s3 mb s3://your-terraform-state-bucket --region eu-west-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket your-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region eu-west-1

# Re-initialize Terraform
terraform init -reconfigure
```

## 🧹 Cleanup

### Complete Cleanup

```bash
# Destroy all Terraform resources
terraform destroy -auto-approve

# Remove local state
rm -rf .terraform terraform.tfstate*

# Remove downloaded providers
rm -rf .terraform.lock.hcl
```

### Keep State, Destroy Resources

```bash
# Only destroy resources
terraform destroy
```

## 🐛 Troubleshooting

### Issue: Key pair not found

```
Error: InvalidKeyPair.NotFound
```

**Solution:**
```bash
# List existing key pairs
aws ec2 describe-key-pairs

# Create missing key pair
aws ec2 create-key-pair --key-name your-key-name
```

### Issue: Insufficient permissions

```
Error: UnauthorizedOperation
```

**Solution:**
- Verify AWS credentials: `aws sts get-caller-identity`
- Ensure IAM user has required permissions:
  - ec2:*
  - iam:CreateRole, iam:AttachRolePolicy
  - iam:CreateInstanceProfile

### Issue: Resource already exists

```
Error: resource already exists
```

**Solution:**
```bash
# Import existing resource
terraform import aws_instance.app_server i-1234567890abcdef0

# Or destroy and recreate
terraform destroy
terraform apply
```

### Issue: State locked

```
Error: state locked
```

**Solution:**
```bash
# Force unlock (use carefully!)
terraform force-unlock LOCK_ID
```

## 📊 Cost Estimation

### AWS Free Tier (12 months)

- ✅ **EC2 t3.micro**: 750 hours/month free
- ✅ **EBS**: 30 GB free
- ✅ **Data Transfer**: 100 GB/month free

### Beyond Free Tier (est.)

- **EC2 t3.micro**: ~$0.0104/hour (~$7.5/month)
- **EBS gp3**: ~$0.08/GB-month (~$0.80/month for 10GB)
- **Data Transfer**: $0.09/GB after 100GB

💡 **Tip**: Always destroy resources when not in use to avoid charges!

```bash
terraform destroy  # Run when done testing
```

## 🔗 Next Steps

After infrastructure is provisioned:

1. **SSH to instance**:
   ```bash
   # Use output from terraform
   terraform output ssh_command
   ```

2. **Clone application**:
   ```bash
   git clone https://github.com/yourusername/multi-container-app.git
   cd multi-container-app
   ```

3. **Deploy application**:
   ```bash
   cp .env.example .env
   nano .env  # Update passwords
   ./deploy.sh
   ```

4. **Access application**:
   ```bash
   # Get URL from Terraform output
   terraform output application_url
   ```

## 📚 Resources

- [Terraform AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)
- [AWS Free Tier Details](https://aws.amazon.com/free/)

## 💡 Tips

- Use `terraform fmt` to format code
- Use `terraform validate` to validate syntax
- Always run `terraform plan` before `apply`
- Use workspaces for multiple environments: `terraform workspace new prod`
- Tag all resources for cost tracking
- Use remote state for team collaboration
- Review security group rules regularly
- Monitor AWS costs in billing dashboard

---

**Need Help?** Check the main [README.md](../README.md) or open an issue.
