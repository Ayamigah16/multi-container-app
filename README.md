# 🐳 Secure Two-Tier Containerized Application 

[![CI/CD Pipeline](https://github.com/yourusername/multi-container-app/actions/workflows/ci-cd.yml/badge.svg)](https://github.com/yourusername/multi-container-app/actions)
[![Security Scan](https://img.shields.io/badge/security-trivy-blue)](./SECURITY.md)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

A production-ready, security-hardened two-tier web application demonstrating DevSecOps best practices. Built with Flask (Python) and MySQL, deployed using Docker Compose on AWS EC2 with Ansible configuration management.

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Security Features](#security-features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Deployment Guide](#deployment-guide)
- [Configuration Management](#configuration-management-with-ansible)
- [API Documentation](#api-documentation)
- [Security](#security)
- [Monitoring & Logging](#monitoring--logging)
- [CI/CD Pipeline](#cicd-pipeline)
- [Infrastructure as Code](#infrastructure-as-code)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)

---

## 🎯 Overview

This project implements a secure, containerized two-tier application with:

- **Web Tier**: Flask REST API with health checks
- **Data Tier**: MySQL database with persistent storage
- **Security**: Comprehensive DevSecOps controls
- **Infrastructure**: AWS EC2 with Terraform IaC
- **Configuration**: Ansible for automated configuration management
- **CI/CD**: GitHub Actions with automated testing and security scanning

### Key Features

✅ Multi-stage hardened Docker images  
✅ Non-root container execution  
✅ Least privilege database access  
✅ Network isolation and resource limits  
✅ Health checks and auto-restart  
✅ Structured JSON logging  
✅ Automated vulnerability scanning  
✅ Infrastructure as Code (Terraform)  
✅ Configuration Management (Ansible)  
✅ CI/CD pipeline with security gates  
✅ AWS Free Tier compatible  

---

## 🏗 Architecture

```
┌─────────────────────────────────────────────┐
│             AWS EC2 Instance                │
│  ┌───────────────────────────────────────┐  │
│  │      Docker Compose Environment       │  │
│  │                                       │  │
│  │  ┌──────────┐      ┌──────────────┐  │  │
│  │  │   Web    │◄────►│      DB      │  │  │
│  │  │  Flask   │      │    MySQL     │  │  │
│  │  │ :5000    │      │   (internal) │  │  │
│  │  └────┬─────┘      └──────┬───────┘  │  │
│  │       │                   │          │  │
│  │       │    Docker Network │          │  │
│  │       │   (172.20.0.0/16) │          │  │
│  │       │                   │          │  │
│  │       │            ┌──────▼───────┐  │  │
│  │       │            │   Volume     │  │  │
│  │       │            │  (mysql_data)│  │  │
│  │       │            └──────────────┘  │  │
│  └───────┼───────────────────────────────┘  │
│          │                                  │
│  ┌───────▼──────┐                           │
│  │ Security     │                           │
│  │ Group        │                           │
│  │ - Port 22    │ (Admin IP)                │
│  │ - Port 5000  │ (Your IP)                 │
│  └──────────────┘                           │
└─────────────────────────────────────────────┘
```

### Component Details

| Component | Technology | Purpose |
|-----------|-----------|---------|
| Web Application | Flask 3.0.0 | REST API with CRUD operations |
| Database | MySQL 8.0.36 | Persistent data storage |
| Container Runtime | Docker 25+ | Container orchestration |
| Orchestration | Docker Compose v2+ | Multi-container management |
| Cloud Platform | AWS EC2 (t3.micro) | Compute infrastructure |
| IaC | Terraform | Infrastructure provisioning |
| CI/CD | GitHub Actions | Automated testing & deployment |

---

## 🔒 Security Features

This project implements comprehensive security controls following industry best practices:

### Container Security
- ✅ **Minimal Base Images**: Alpine Linux (~50MB vs ~900MB)
- ✅ **Multi-Stage Builds**: Separates build and runtime dependencies
- ✅ **Version Pinning**: Exact package versions for reproducibility
- ✅ **Non-Root Execution**: UID 1001 (appuser)
- ✅ **Dropped Capabilities**: Only essential Linux capabilities
- ✅ **Security Options**: no-new-privileges enabled
- ✅ **Read-Only Filesystem**: Where applicable

### Network Security
- ✅ **Internal Network**: Database not exposed externally
- ✅ **Port Restrictions**: Only port 5000 exposed
- ✅ **Network Segmentation**: Isolated Docker bridge network

### Database Security
- ✅ **Least Privilege**: App user has minimal grants
- ✅ **Separate Users**: Root vs application user
- ✅ **No External Access**: MySQL accessible only via internal network
- ✅ **Parameterized Queries**: SQL injection prevention

### Secrets Management
- ✅ **Environment Variables**: No hardcoded secrets
- ✅ **.gitignore**: Secrets excluded from version control
- ✅ **.env.example**: Template for configuration

### Infrastructure Security
- ✅ **Security Groups**: IP-restricted access
- ✅ **IAM Roles**: No hardcoded AWS credentials
- ✅ **IMDSv2**: Metadata service security
- ✅ **Encrypted Storage**: EBS volume encryption

### Monitoring & Compliance
- ✅ **Health Checks**: Automated container health monitoring
- ✅ **Structured Logging**: JSON logs for SIEM integration
- ✅ **Vulnerability Scanning**: Trivy integration
- ✅ **SBOM Generation**: Software bill of materials

📖 **See [SECURITY.md](SECURITY.md) for detailed security documentation**

---

## 📦 Prerequisites

### Required Software
- **Docker**: v25.0 or higher ([Install](https://docs.docker.com/engine/install/))
- **Docker Compose**: v2.0 or higher
- **Git**: For cloning repository
- **AWS Account**: Free Tier eligible

### Optional Tools (Recommended)
- **Trivy**: Container vulnerability scanner
- **Terraform**: Infrastructure provisioning (v1.0+)
- **AWS CLI**: For AWS resource management

### System Requirements
- **OS**: Amazon Linux 2, Ubuntu 20.04+, or similar
- **RAM**: 2GB minimum (4GB recommended)
- **Disk**: 10GB minimum
- **CPU**: 2 cores minimum

---

## 🚀 Quick Start

### Local Development (5 minutes)

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/multi-container-app.git
cd multi-container-app
```

2. **Create environment file**
```bash
cp .env.example .env
# Edit .env and change the default passwords!
nano .env
```

3. **Deploy the application**
```bash
./deploy.sh
```

4. **Test the application**
```bash
# Health check
curl http://localhost:5000/health

# List users
curl http://localhost:5000/users

# Create a user
curl -X POST http://localhost:5000/users \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","email":"john@example.com"}'
```

5. **View logs**
```bash
docker compose logs -f
```

6. **Cleanup**
```bash
docker compose down --volumes
```

---

## 📚 Deployment Guide

### 🔧 Manual Deployment on AWS EC2

#### Step 1: Launch EC2 Instance

1. **Log in to AWS Console** and navigate to EC2
2. **Click "Launch Instance"**
3. **Configure the instance:**
   - **Name**: `multi-container-app`
   - **AMI**: Amazon Linux 2023 (or Amazon Linux 2)
   - **Instance Type**: `t3.micro` or `t2.micro` (Free Tier)
   - **Key Pair**: Create new or select existing
   - **Network Settings**:
     - Create security group with:
       - **SSH (22)**: Your IP only
       - **Custom TCP (5000)**: Your IP only
       - **Notes**: NEVER use 0.0.0.0/0 for production!
   - **Storage**: 10 GB gp3 (encrypted recommended)
   - **Advanced Details**:
     - **IAM Instance Profile**: Create role with SSM access (optional)
     - **User Data**: Upload `ec2-setup.sh` for automated setup (optional)

4. **Launch** and note the public IP address

#### Step 2: Connect to EC2

```bash
# Replace with your key file and IP
chmod 400 your-key.pem
ssh -i your-key.pem ec2-user@<EC2_PUBLIC_IP>
```

#### Step 3: Install Docker (Automated)

```bash
# Download and run the setup script
curl -O https://raw.githubusercontent.com/yourusername/multi-container-app/main/ec2-setup.sh
chmod +x ec2-setup.sh
./ec2-setup.sh
```

**Or manually:**
```bash
# Update system
sudo yum update -y

# Install Docker
sudo yum install docker -y
sudo systemctl start docker
sudo systemctl enable docker

# Add user to docker group
sudo usermod -aG docker ec2-user

# Install Docker Compose
sudo yum install docker-compose-plugin -y

# Install Git and tools
sudo yum install git curl wget -y

# Logout and login for group changes
exit
```

#### Step 4: Deploy Application

```bash
# Reconnect to EC2
ssh -i your-key.pem ec2-user@<EC2_PUBLIC_IP>

# Clone repository
git clone https://github.com/yourusername/multi-container-app.git
cd multi-container-app

# Create and configure .env
cp .env.example .env
nano .env  # Change passwords!

# Deploy
./deploy.sh
```

#### Step 5: Verify Deployment

```bash
# Check container status
docker compose ps

# Test health endpoint
curl http://localhost:5000/health

# Test from your local machine
curl http://<EC2_PUBLIC_IP>:5000/health
```

#### Step 6: Capture Evidence

```bash
# Run evidence capture script
./capture-evidence.sh

# Download evidence folder to your local machine
scp -i your-key.pem -r ec2-user@<EC2_PUBLIC_IP>:~/multi-container-app/evidence_* ./
```

---

### 🏗 Infrastructure as Code (Terraform)

#### Prerequisites
```bash
# Install Terraform
brew install terraform  # macOS
# OR
sudo yum install terraform  # Amazon Linux

# Configure AWS CLI
aws configure
```

#### Deployment Steps

1. **Configure Terraform variables**
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars  # Update with your values
```

2. **Initialize Terraform**
```bash
terraform init
```

3. **Plan deployment**
```bash
terraform plan
```

4. **Apply infrastructure**
```bash
terraform apply
# Type 'yes' to confirm
```

5. **Get outputs**
```bash
terraform output
# instance_public_ip = "54.123.45.67"
# ssh_command = "ssh -i your-key.pem ec2-user@54.123.45.67"
# application_url = "http://54.123.45.67:5000"
```

6. **SSH and deploy application**
```bash
# Use the SSH command from output
ssh -i your-key.pem ec2-user@<IP_FROM_OUTPUT>

# Clone and deploy
git clone https://github.com/yourusername/multi-container-app.git
cd multi-container-app
cp .env.example .env
nano .env  # Change passwords
./deploy.sh
```

---

## 🤖 Configuration Management with Ansible

**Recommended Approach**: Use Ansible for automated, repeatable configuration management and deployment.

### Why Ansible?

- ✅ **Idempotent**: Safe to run multiple times
- ✅ **Declarative**: Describe desired state, not steps
- ✅ **Agentless**: Uses SSH, no agents required
- ✅ **Version Controlled**: Infrastructure as Code
- ✅ **Scalable**: Manage multiple servers easily

### Prerequisites

Install Ansible on your control machine (laptop/CI server):

```bash
# On Ubuntu/Debian
sudo apt update && sudo apt install ansible -y

# On macOS
brew install ansible

# On RHEL/Amazon Linux
sudo yum install ansible -y

# Or using pip
pip3 install ansible
```

Install required collections:

```bash
cd ansible
ansible-galaxy install -r requirements.yml
```

### Quick Start with Ansible

#### 1. Configure Inventory

Update the inventory with your EC2 details:

```bash
cd ansible
cp inventory/hosts.example inventory/hosts
nano inventory/hosts
```

Example inventory:

```ini
[web_servers]
app01 ansible_host=54.123.45.67 ansible_user=ec2-user ansible_ssh_private_key_file=~/.ssh/my-key.pem
```

#### 2. Configure Secrets

Edit vault file with your passwords:

```bash
ansible-vault edit group_vars/all/vault.yml
```

Update with strong passwords:

```yaml
vault_mysql_root_password: "your_strong_root_password"
vault_mysql_password: "your_strong_user_password"
```

#### 3. Test Connection

```bash
ansible -i inventory/hosts web_servers -m ping
```

Expected output:
```
app01 | SUCCESS => { "ping": "pong" }
```

#### 4. Deploy Complete Stack

**Option A: Using Ansible playbooks directly**

```bash
# Initial setup (security + docker)
ansible-playbook -i inventory/hosts setup.yml

# Deploy application
ansible-playbook -i inventory/hosts deploy.yml --ask-vault-pass

# Or do both in one command
ansible-playbook -i inventory/hosts site.yml --ask-vault-pass
```

**Option B: Using the wrapper script**

```bash
# One-command setup and deployment
./ansible.sh site

# Or separate steps
./ansible.sh setup
./ansible.sh deploy

# Check application status
./ansible.sh status

# Update application (pull images without rebuild)
./ansible.sh update

# Stop application
./ansible.sh stop

# Test connectivity
./ansible.sh ping
```

#### 5. Verify Deployment

```bash
# Check status
ansible-playbook -i inventory/hosts status.yml

# Or using wrapper
./ansible.sh status

# Test from your machine
curl http://<EC2_IP>:5000/health
```

### Ansible Playbooks

| Playbook | Purpose | Usage |
|----------|---------|-------|
| `setup.yml` | Initial server setup | Security hardening, Docker installation |
| `deploy.yml` | Deploy application | Build and start containers |
| `update.yml` | Update application | Pull latest images without rebuild |
| `site.yml` | Complete deployment | Setup + Deploy in sequence |
| `status.yml` | Check app status | Container status, health checks, logs |
| `stop.yml` | Stop application | Gracefully stop containers |

### Terraform + Ansible Integration

Best practice: Use Terraform for infrastructure, Ansible for configuration.

**Automated workflow:**

```bash
#!/bin/bash
# deploy-complete.sh

# 1. Provision infrastructure with Terraform
cd terraform
terraform apply -auto-approve
EC2_IP=$(terraform output -raw instance_public_ip)

# 2. Update Ansible inventory
cd ../ansible
cat > inventory/hosts <<EOF
[web_servers]
app01 ansible_host=$EC2_IP ansible_user=ec2-user ansible_ssh_private_key_file=~/.ssh/my-key.pem
EOF

# 3. Wait for SSH
echo "Waiting for SSH..."
sleep 30

# 4. Deploy with Ansible
ansible-playbook -i inventory/hosts site.yml --ask-vault-pass
```

For detailed Ansible documentation, see [ansible/README.md](ansible/README.md).

---

7. **Destroy infrastructure** (when done)
```bash
terraform destroy
# Type 'yes' to confirm
```

---

## 📡 API Documentation

### Base URL
```
http://<EC2_PUBLIC_IP>:5000
```

### Endpoints

#### 1. Home / API Info
```bash
GET /
```

**Response:**
```json
{
  "message": "Welcome to Flask + MySQL Multi-Container App",
  "endpoints": {
    "/": "This help message",
    "/health": "Health check",
    "/users": "GET - List all users / POST - Create user",
    "/users/<id>": "GET - Get user by ID"
  }
}
```

#### 2. Health Check
```bash
GET /health
```

**Response (Healthy):**
```json
{
  "status": "healthy",
  "database": "connected"
}
```

**Response (Unhealthy):**
```json
{
  "status": "unhealthy",
  "database": "disconnected",
  "error": "Connection error details"
}
```

#### 3. List All Users
```bash
GET /users
```

**Response:**
```json
{
  "success": true,
  "count": 5,
  "users": [
    {
      "id": 1,
      "name": "John Doe",
      "email": "john.doe@example.com",
      "created_at": "2024-01-15 10:30:00"
    }
  ]
}
```

#### 4. Get User by ID
```bash
GET /users/{id}
```

**Response (Found):**
```json
{
  "success": true,
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john.doe@example.com",
    "created_at": "2024-01-15 10:30:00"
  }
}
```

**Response (Not Found):**
```json
{
  "success": false,
  "error": "User not found"
}
```

#### 5. Create User
```bash
POST /users
Content-Type: application/json

{
  "name": "Jane Smith",
  "email": "jane.smith@example.com"
}
```

**Response:**
```json
{
  "success": true,
  "message": "User created successfully",
  "user_id": 6
}
```

**Error Response:**
```json
{
  "success": false,
  "error": "Missing required fields: name and email"
}
```

### Example cURL Commands

```bash
# Health check
curl http://localhost:5000/health

# List all users
curl http://localhost:5000/users | jq

# Get specific user
curl http://localhost:5000/users/1 | jq

# Create new user
curl -X POST http://localhost:5000/users \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Alice Johnson",
    "email": "alice@example.com"
  }' | jq

# Create user with timestamp-based email (for testing)
curl -X POST http://localhost:5000/users \
  -H "Content-Type: application/json" \
  -d "{
    \"name\": \"Test User\",
    \"email\": \"test$(date +%s)@example.com\"
  }" | jq
```

---

## 🔐 Security

### Security Scanning

Run vulnerability scans before deployment:

```bash
# Install Trivy (if not already installed)
./ec2-setup.sh  # Choose 'y' when prompted for Trivy

# Run security scan
./security-scan.sh
```

### Security Checklist

**Before Deployment:**
- [ ] Changed all default passwords in `.env`
- [ ] Updated security group IP restrictions to your IP
- [ ] Reviewed resource limits in `docker-compose.yml`
- [ ] Ran `./security-scan.sh` - no HIGH/CRITICAL vulnerabilities
- [ ] Verified no secrets in git history: `git log --all --full-history --source -- '*password*'`

**During Deployment:**
- [ ] Containers running as non-root: `docker inspect flask_app --format='{{.Config.User}}'`
- [ ] Health checks passing: `docker compose ps`
- [ ] MySQL not exposed externally: `netstat -tlnp | grep 3306` (should be empty or 127.0.0.1)
- [ ] Web app responsive: `curl http://localhost:5000/health`

**After Deployment:**
- [ ] External access from your IP only
- [ ] Database credentials rotated from defaults
- [ ] Evidence captured: `./capture-evidence.sh`
- [ ] Monitoring configured (optional)

### Common Security Issues

| Issue | Check | Fix |
|-------|-------|-----|
| Running as root | `docker inspect flask_app --format='{{.Config.User}}'` | Rebuild image |
| MySQL exposed | `docker ps` - check ports column | Remove port mapping from compose file |
| Default passwords | Check `.env` | Update and restart: `docker compose up -d` |
| 0.0.0.0/0 in SG | AWS Console → Security Groups | Restrict to your IP |

📖 **Full security documentation: [SECURITY.md](SECURITY.md)**

---

## 📊 Monitoring & Logging

### View Logs

```bash
# All logs
docker compose logs

# Follow logs in real-time
docker compose logs -f

# Specific service
docker compose logs web
docker compose logs db

# Last 100 lines
docker compose logs --tail=100

# Filter by time
docker compose logs --since=10m
```

### Container Health Status

```bash
# Check health status
docker compose ps

# Detailed container info
docker inspect flask_app | jq '.[0].State.Health'
```

### Resource Usage

```bash
# Container stats (CPU, Memory, Network)
docker stats

# Disk usage
docker system df
```

### Log Locations (on host)

```bash
# Docker logs directory
sudo ls -lh /var/lib/docker/containers/*/

# Application logs (if configured)
ls -lh ./logs/
```

### Structured Logging

The application uses JSON-formatted logs for easy parsing:

```json
{
  "timestamp": "2024-02-06T10:30:45Z",
  "level": "INFO",
  "message": "Database connection successful",
  "module": "app",
  "function": "get_db_connection"
}
```

### Integration with Log Aggregation (Optional)

To send logs to CloudWatch, Datadog, or similar:

```yaml
# Add to docker-compose.yml
logging:
  driver: "awslogs"
  options:
    awslogs-region: "eu-west-1"
    awslogs-group: "multi-container-app"
```

---

## 🔄 CI/CD Pipeline

This project includes a GitHub Actions workflow with:

- ✅ Security scanning (Trivy)
- ✅ SBOM generation
- ✅ Automated testing
- ✅ Image analysis
- ✅ Optional EC2 deployment

### Setup CI/CD

1. **Fork/copy repository to GitHub**

2. **Configure secrets** (for deployment):
   - Go to: Settings → Secrets and variables → Actions
   - Add secrets:
     - `EC2_HOST`: Your EC2 public IP
     - `EC2_USER`: `ec2-user`
     - `SSH_PRIVATE_KEY`: Your private key content

3. **Run workflow**:
   - Automatically runs on push to `main` or `develop`
   - Manually trigger: Actions → CI/CD Pipeline → Run workflow

### Pipeline Stages

```
┌─────────────────┐
│ Security Scan   │  Trivy vulnerability detection
└────────┬────────┘
         │
┌────────▼────────┐
│ SBOM Generation │  Software Bill of Materials
└────────┬────────┘
         │
┌────────▼────────┐
│ Build & Test    │  Docker build + endpoint tests
└────────┬────────┘
         │
┌────────▼────────┐
│ Image Analysis  │  Size check + non-root verification
└────────┬────────┘
         │
┌────────▼────────┐
│ Deploy (opt)    │  Deploy to EC2 production
└─────────────────┘
```

### Local CI/CD Testing

```bash
# Run tests locally
./test.sh

# Security scan
./security-scan.sh

# Full validation
./deploy.sh && ./test.sh && ./capture-evidence.sh
```

---

## 🛠 Troubleshooting

### Common Issues

#### 1. Containers won't start

**Problem:** `docker compose up -d` fails

**Diagnosis:**
```bash
docker compose logs
docker compose ps -a
```

**Solutions:**
- Check `.env` file exists and has correct format
- Verify port 5000 is not in use: `sudo lsof -i :5000`
- Ensure Docker daemon is running: `sudo systemctl status docker`
- Check disk space: `df -h`

#### 2. Database connection errors

**Problem:** Flask can't connect to MySQL

**Diagnosis:**
```bash
docker compose logs db
docker compose logs web
```

**Solutions:**
- Wait for MySQL to fully initialize (30-40 seconds)
- Check database health: `docker compose ps`
- Verify network: `docker network inspect secure_app_network`
- Restart services: `docker compose restart`

#### 3. Permission denied errors

**Problem:** Docker commands require sudo

**Solution:**
```bash
# Add user to docker group
sudo usermod -aG docker $USER

# Logout and login
exit
# SSH back in

# Verify
docker ps  # Should work without sudo
```

#### 4. Port already in use

**Problem:** `Error: port 5000 already in use`

**Solutions:**
```bash
# Find process using port 5000
sudo lsof -i :5000

# Kill the process
sudo kill -9 <PID>

# Or change port in docker-compose.yml
# ports:
#   - "8080:5000"
```

#### 5. Image build fails

**Problem:** Docker build errors during alpine package installation

**Solutions:**
```bash
# Clear Docker cache
docker system prune -a

# Rebuild without cache
docker compose build --no-cache

# Check internet connectivity
ping -c 4 dl-cdn.alpinelinux.org
```

#### 6. Health check failing

**Problem:** Container shows as `unhealthy`

**Diagnosis:**
```bash
docker inspect flask_app | jq '.[0].State.Health'
```

**Solutions:**
- Check application logs: `docker compose logs web`
- Verify health endpoint manually: `docker exec flask_app curl localhost:5000/health`
- Increase health check start period in `docker-compose.yml`

#### 7. EC2 connection timeout

**Problem:** Can't access http://EC2_IP:5000

**Solutions:**
- Verify security group allows your IP on port 5000
- Check EC2 instance is running
- Verify Docker container is running: `docker compose ps`
- Test from EC2: `curl localhost:5000/health` (should work)
- Check EC2 public IP hasn't changed

### Debugging Commands

```bash
# Container status and health
docker compose ps
docker compose top

# Detailed logs
docker compose logs --tail=100 -f

# Enter container shell
docker exec -it flask_app sh
docker exec -it mysql_db bash

# Network debugging
docker network ls
docker network inspect secure_app_network

# Test database from web container
docker exec flask_app sh -c 'nc -zv mysql_db 3306'

# MySQL connection from inside container
docker exec -it mysql_db mysql -u appuser -p appdb

# Resource usage
docker stats

# Cleanup everything
docker compose down --volumes --remove-orphans
docker system prune -a
```

---

## 📁 Project Structure

```
multi-container-app/
├── .env.example                # Environment variables template
├── .gitignore                  # Git ignore rules
├── docker-compose.yml          # Container orchestration
├── README.md                   # This file
├── SECURITY.md                 # Security documentation
├── SUBMISSION_CHECKLIST.md     # Project submission guide
├── deploy.sh                   # Deployment script
├── test.sh                     # Testing script
├── capture-evidence.sh         # Evidence collection
├── ec2-setup.sh                # EC2 automated setup
├── security-scan.sh            # Vulnerability scanning
│
├── web/                        # Flask application
│   ├── app.py                  # Main application
│   ├── requirements.txt        # Python dependencies
│   ├── Dockerfile              # Multi-stage secure image
│   └── .dockerignore           # Docker build exclusions
│
├── db/                         # Database
│   └── init.sql                # Schema and seed data
│
├── terraform/                  # Infrastructure as Code
│   ├── main.tf                 # Main Terraform config
│   ├── variables.tf            # Input variables
│   ├── backend.tf              # State backend (optional)
│   ├── user-data.sh            # EC2 initialization
│   └── terraform.tfvars.example # Variable values template
│
├── .github/workflows/          # CI/CD
│   └── ci-cd.yml               # GitHub Actions pipeline
│
├── screenshots/                # Deployment evidence
├── logs/                       # Application logs
└── evidence_*/                 # Generated evidence folders
```

---

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

### Branching Strategy
- `main`: Production-ready code
- `develop`: Development branch
- `feature/*`: New features
- `bugfix/*`: Bug fixes
- `hotfix/*`: Production hotfixes

### Pull Request Process

1. **Fork the repository**
2. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```
3. **Make your changes**
4. **Test thoroughly**
   ```bash
   ./deploy.sh
   ./test.sh
   ./security-scan.sh
   ```
5. **Commit with clear messages**
   ```bash
   git commit -m "feat: add new health check endpoint"
   ```
6. **Push and create PR**
   ```bash
   git push origin feature/your-feature-name
   ```

### Code Standards
- Follow PEP 8 for Python
- Use descriptive variable names
- Add comments for complex logic
- Update documentation
- Include security considerations

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [CIS Docker Benchmark](https://www.cisecurity.org/benchmark/docker)
- [OWASP Container Security](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html)
- [AWS Free Tier](https://aws.amazon.com/free/)

---

## 📞 Support & Contact

- **Documentation**: This README and [SECURITY.md](SECURITY.md)
- **Issues**: [GitHub Issues](https://github.com/yourusername/multi-container-app/issues)
- **Security Issues**: security@example.com
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/multi-container-app/discussions)

---

## 🎯 Next Steps

After successful deployment, consider:

1. **Enhance Security**:
   - Implement TLS/HTTPS with Let's Encrypt
   - Add WAF (Web Application Firewall)
   - Set up Secrets Manager integration
   - Enable CloudTrail logging

2. **Improve Monitoring**:
   - Set up CloudWatch dashboards
   - Configure alerting with SNS
   - Integrate with Datadog/New Relic
   - Implement distributed tracing

3. **Scale Application**:
   - Move to ECS/EKS for orchestration
   - Add load balancer (ALB/NLB)
   - Implement auto-scaling
   - Add Redis caching layer

4. **Database Enhancements**:
   - Migrate to RDS for managed database
   - Implement read replicas
   - Set up automated backups
   - Add connection pooling

5. **CI/CD Improvements**:
   - Add automated rollbacks
   - Implement blue-green deployment
   - Add performance testing
   - Set up staging environment

---

## 📚 Additional Resources

### Learning Materials
- [Docker Mastery Course](https://www.udemy.com/course/docker-mastery/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [DevSecOps Best Practices](https://www.devsecops.org/)

### Tools & Utilities
- [Trivy](https://github.com/aquasecurity/trivy) - Container vulnerability scanner
- [Docker Bench Security](https://github.com/docker/docker-bench-security)
- [Hadolint](https://github.com/hadolint/hadolint) - Dockerfile linter
- [Terraform AWS Modules](https://github.com/terraform-aws-modules)

### Related Projects
- [Awesome Docker](https://github.com/veggiemonk/awesome-docker)
- [Awesome Terraform](https://github.com/shuaibiyy/awesome-terraform)
- [Awesome DevSecOps](https://github.com/TaptuIT/awesome-devsecops)

---

<div align="center">

**⭐ If you found this project helpful, please give it a star! ⭐**

Made with ❤️ by DevSecOps Team

</div>
cd multi-container-app

# Or create the files manually and upload
```

## 🏃 Running the Application

### Start the Application

```bash
# Build and start containers
docker compose up -d

# View logs
docker compose logs -f

# Check container status
docker compose ps
```

### Verify Deployment

Wait 10-15 seconds for services to start, then test:

```bash
# Test from EC2 instance
curl http://localhost:5000

# Expected response:
# {
#   "message": "Welcome to Flask + MySQL Multi-Container App",
#   "endpoints": { ... }
# }
```

```bash
# Health check
curl http://localhost:5000/health

# Get all users
curl http://localhost:5000/users

# Get specific user
curl http://localhost:5000/users/1

# Create new user
curl -X POST http://localhost:5000/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@example.com"}'
```

### Test from Your Local Machine

Update EC2 Security Group to allow port 5000 from your IP, then:

```bash
curl http://<EC2-PUBLIC-IP>:5000
curl http://<EC2-PUBLIC-IP>:5000/health
curl http://<EC2-PUBLIC-IP>:5000/users
```

Or open in browser:
```
http://<EC2-PUBLIC-IP>:5000
```

## 🧹 Cleanup

### Stop and Remove Containers

```bash
# Stop containers and remove volumes
docker compose down --volumes

# Verify cleanup
docker compose ps
docker volume ls
docker network ls
```

### Additional Cleanup (if needed)

```bash
# Remove all stopped containers
docker container prune -f

# Remove unused images
docker image prune -a -f

# Remove unused volumes
docker volume prune -f

# Remove unused networks
docker network prune -f
```

## 📊 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | Home page with API information |
| GET | `/health` | Health check (database connectivity) |
| GET | `/users` | List all users |
| GET | `/users/<id>` | Get user by ID |
| POST | `/users` | Create new user (JSON body) |

### Example API Calls

**Create User:**
```bash
curl -X POST http://localhost:5000/users \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Sarah Connor",
    "email": "sarah.connor@example.com"
  }'
```

**Response:**
```json
{
  "success": true,
  "message": "User created successfully",
  "user_id": 6
}
```

## 🔍 Troubleshooting

### Check Container Logs

```bash
# All containers
docker compose logs

# Specific service
docker compose logs web
docker compose logs db

# Follow logs in real-time
docker compose logs -f web
```

### Access Container Shell

```bash
# Flask container
docker exec -it flask_app /bin/bash

# MySQL container
docker exec -it mysql_db mysql -u appuser -p
# Password: apppassword
```

### Common Issues

1. **Port already in use:**
   ```bash
   # Check what's using port 5000
   sudo lsof -i :5000
   # Kill the process or change port in docker-compose.yml
   ```

2. **Database connection failed:**
   - Wait 10-15 seconds after starting containers
   - Check if MySQL is ready: `docker compose logs db`

3. **Permission denied (Docker):**
   - Ensure user is in docker group
   - Log out and back in, or use: `newgrp docker`

## 🛠️ Configuration

### Environment Variables

Edit [docker-compose.yml](docker-compose.yml) to change:
- `MYSQL_ROOT_PASSWORD`: Root password
- `MYSQL_DATABASE`: Database name
- `MYSQL_USER`: Application user
- `MYSQL_PASSWORD`: Application password

### Database Initialization

Edit [db/init.sql](db/init.sql) to customize:
- Table schema
- Initial seed data
- Database indexes

### Flask Application

Edit [web/app.py](web/app.py) to:
- Add new endpoints
- Modify business logic
- Change database queries

## 📦 Docker Compose Services

### Web Service
- **Image**: Built from `./web/Dockerfile`
- **Port**: 5000 (host) → 5000 (container)
- **Dependencies**: MySQL database
- **Health**: Auto-restart unless stopped

### Database Service
- **Image**: MySQL 8.0
- **Port**: 3306 (host) → 3306 (container)
- **Volumes**: Persistent data storage
- **Init Script**: Runs `init.sql` on first start

## 📸 Evidence & Screenshots

### Taking Screenshots

1. **Container Status:**
   ```bash
   docker compose ps
   ```

2. **Application Response:**
   ```bash
   curl http://localhost:5000
   curl http://localhost:5000/users
   ```

3. **Logs:**
   ```bash
   docker compose logs
   ```

4. **Cleanup Verification:**
   ```bash
   docker compose down --volumes
   docker compose ps
   ```

Save terminal output or take screenshots of each command and response.

## 🎯 AWS Free Tier Notes

- **EC2 Instance**: t2.micro (750 hours/month free)
- **Data Transfer**: 15 GB outbound free per month
- **Remember to STOP or TERMINATE** instances when done to avoid charges
- **Monitor usage** in AWS Cost Explorer

### Stop EC2 Instance

```bash
# From AWS Console: EC2 > Instances > Select > Instance State > Stop
# Or using AWS CLI:
aws ec2 stop-instances --instance-ids <instance-id>
```

## 📝 Submission Checklist

- ✅ [docker-compose.yml](docker-compose.yml) - Service configuration
- ✅ [web/app.py](web/app.py) - Flask application
- ✅ [web/requirements.txt](web/requirements.txt) - Python dependencies
- ✅ [web/Dockerfile](web/Dockerfile) - Web container image
- ✅ [db/init.sql](db/init.sql) - Database schema
- ✅ [README.md](README.md) - Documentation
- ✅ Screenshots/logs of:
  - `docker compose up` output
  - `curl http://localhost:5000` response
  - `docker compose ps` showing running containers
  - `docker compose down --volumes` cleanup

## � Documentation

This project includes comprehensive documentation:

| Document | Description |
|----------|-------------|
| [README.md](README.md) | Main project documentation (this file) |
| [SECURITY.md](SECURITY.md) | Security features, best practices, and hardening guide |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Guidelines for contributing to the project |
| [ansible/README.md](ansible/README.md) | Complete Ansible configuration management guide |
| [ansible/DYNAMIC_INVENTORY.md](ansible/DYNAMIC_INVENTORY.md) | Dynamic inventory with environment variables |
| [terraform/README.md](terraform/README.md) | Terraform infrastructure provisioning guide |

**Quick Links:**
- 🐳 [Docker Setup & Usage](#quick-start)
- 🤖 [Ansible Configuration Management](#configuration-management-with-ansible)
- 🏗️ [Terraform Infrastructure](#infrastructure-as-code)
- 🔒 [Security Documentation](SECURITY.md)

## �🔗 Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [AWS EC2 Free Tier](https://aws.amazon.com/free/)

## 📄 License

This project is for educational purposes.

---

**Created for**: Two-Tier Application Deployment Exercise
**Tech Stack**: Flask, MySQL, Docker, Docker Compose
**Platform**: AWS EC2 (Amazon Linux 2)
