# Ansible Configuration Management

This directory contains Ansible playbooks and roles for automated configuration management and deployment of the multi-container application.

## Quick Start

### 1. Sync Configuration from Terraform

After provisioning infrastructure with Terraform, sync the outputs to Ansible:

```bash
cd ansible
./sync-terraform-outputs.sh
```

This automatically creates `.env.ansible` with EC2 instance IP and SSH key path.

### 2. Run Playbooks

```bash
# Initial server setup (security + Docker)
./ansible.sh setup

# Deploy application
./ansible.sh deploy

# Update application
./ansible.sh update

# Check status
./ansible.sh status

# Test connectivity
./ansible.sh ping
```

## Directory Structure

```
ansible/
├── ansible.cfg              # Ansible configuration
├── ansible.sh              # Deployment wrapper script
├── sync-terraform-outputs.sh  # Sync from Terraform
├── .env.ansible            # Auto-generated config (gitignored)
├── inventory/              
│   ├── hosts               # Static inventory with env vars
│   └── hosts.example       # Example inventory file
├── group_vars/             # Group-specific variables
│   ├── all/
│   │   └── vault.yml       # Encrypted sensitive variables
│   └── web_servers.yml     # Web servers configuration
├── roles/                  # Ansible roles
│   ├── docker/            # Docker installation and configuration
│   ├── app_deploy/        # Application deployment
│   └── security/          # Security hardening
├── setup.yml              # Initial EC2 setup playbook
├── deploy.yml             # Application deployment playbook
├── update.yml             # Application update playbook
├── site.yml               # Complete setup + deploy
├── status.yml             # Check application status
└── stop.yml               # Stop application
```

## Workflow

1. **Provision Infrastructure**: Run `terraform apply` in the `terraform/` directory
2. **Sync Configuration**: Run `./sync-terraform-outputs.sh` to fetch Terraform outputs
3. **Initial Setup**: Run `./ansible.sh setup` to configure the server
4. **Deploy Application**: Run `./ansible.sh deploy` to deploy containers
5. **Updates**: Run `./ansible.sh update` to update the application

## Prerequisites

### On Control Machine (Your laptop/CI server)

Install Ansible:

```bash
# On Ubuntu/Debian
sudo apt update
sudo apt install ansible -y

# On macOS
brew install ansible

# Or using pip
pip3 install ansible
```

## Configuration
[defaults]
vault_password_file = .vault_pass
```

### 3. Test Connection

```bash
ansible -i inventory/hosts web_servers -m ping
```

Expected output:
```
app01 | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

### 4. Run Playbooks

**Initial Setup (first time only):**
```bash
ansible-playbook -i inventory/hosts setup.yml
```

This will:
- Apply security hardening
- Install Docker and Docker Compose
- Configure firewall

**Deploy Application:**
```bash
ansible-playbook -i inventory/hosts deploy.yml
```

This will:
- Copy application files
- Create .env configuration
- Build and start containers
- Run health checks

**Complete Setup + Deploy (one command):**
```bash
ansible-playbook -i inventory/hosts site.yml
```

**Update Application (without rebuild):**
```bash
ansible-playbook -i inventory/hosts update.yml
```

**Check Status:**
```bash
ansible-playbook -i inventory/hosts status.yml
```

**Stop Application:**
```bash
ansible-playbook -i inventory/hosts stop.yml
```

## Playbook Details

### setup.yml
Initial server setup including:
- Security hardening (firewall, SSH config, kernel parameters)
- Docker installation
- Docker Compose installation
- User permissions

**Usage:**
```bash
ansible-playbook -i inventory/hosts setup.yml

# Run only docker role
ansible-playbook -i inventory/hosts setup.yml --tags docker

# Run only security role
ansible-playbook -i inventory/hosts setup.yml --tags security
```

### deploy.yml
Application deployment including:
- Application files synchronization
- Environment configuration
- Container build and startup
- Health checks
- Smoke tests

**Usage:**
```bash
ansible-playbook -i inventory/hosts deploy.yml

# With vault password
ansible-playbook -i inventory/hosts deploy.yml --ask-vault-pass

# Using git repository
ansible-playbook -i inventory/hosts deploy.yml -e "git_repo=https://github.com/user/repo.git"
```

### update.yml
Update running application:
- Pull latest code
- Pull latest images (without rebuilding)
- Restart containers
- Health checks

**Usage:**
```bash
ansible-playbook -i inventory/hosts update.yml
```

### site.yml
Complete end-to-end deployment (setup + deploy in sequence).

**Usage:**
```bash
ansible-playbook -i inventory/hosts site.yml
```

### status.yml
Check application health and status:
- Container status
- Health endpoint check
- Recent logs

**Usage:**
```bash
ansible-playbook -i inventory/hosts status.yml
```

### stop.yml
Stop all application containers gracefully.

**Usage:**
```bash
ansible-playbook -i inventory/hosts stop.yml
```

## Roles

### docker
Installs and configures Docker engine.

**Variables:** (see `roles/docker/defaults/main.yml`)
- `docker_compose_version`: Docker Compose version
- `docker_users`: Users to add to docker group

### app_deploy
Deploys the application using Docker Compose.

**Variables:** (see `roles/app_deploy/defaults/main.yml`)
- `app_name`: Application name
- `app_dir`: Installation directory
- `app_port`: Application port
- `git_repo`: Git repository URL (optional)
- `git_branch`: Git branch to deploy
- `deploy_action`: 'deploy' (build) or 'update' (pull)
- Database credentials (from vault)

**Templates:**
- `env.j2`: Generates `.env` file from variables

### security
Security hardening for EC2 instances.

**Variables:** (see `roles/security/defaults/main.yml`)
- `app_port`: Application port to allow in firewall
- `disable_password_auth`: Disable SSH password authentication
- `ssh_port`: Custom SSH port (optional)

**Configures:**
- Firewall (firewalld)
- SSH hardening
- Kernel security parameters
- Automatic security updates

## Configuration Variables

### Inventory Variables

Set in `inventory/hosts`:
```ini
[web_servers]
app01 ansible_host=IP ansible_user=ec2-user ansible_ssh_private_key_file=~/.ssh/key.pem

[all:vars]
ansible_python_interpreter=/usr/bin/python3
app_port=5000
```

### Group Variables

Set in `group_vars/web_servers.yml`:
```yaml
app_name: multi-container-app
environment: production
deploy_action: deploy
git_branch: main
```

### Vault Variables

Encrypt sensitive data in `group_vars/all/vault.yml`:
```yaml
vault_mysql_root_password: "secure_password"
vault_mysql_password: "secure_password"
```

### Override Variables

Override at runtime:
```bash
ansible-playbook -i inventory/hosts deploy.yml -e "app_port=8080"
ansible-playbook -i inventory/hosts deploy.yml -e "git_branch=develop"
```

## Advanced Usage

### Dry Run (Check Mode)

```bash
ansible-playbook -i inventory/hosts deploy.yml --check
```

### Verbose Output

```bash
ansible-playbook -i inventory/hosts deploy.yml -v   # Verbose
ansible-playbook -i inventory/hosts deploy.yml -vv  # More verbose
ansible-playbook -i inventory/hosts deploy.yml -vvv # Debug
```

### Run Specific Tasks

```bash
# Run only tasks with specific tags
ansible-playbook -i inventory/hosts setup.yml --tags docker

# Skip specific tags
ansible-playbook -i inventory/hosts setup.yml --skip-tags security
```

### Limit to Specific Hosts

```bash
ansible-playbook -i inventory/hosts deploy.yml --limit app01
```

### Run Ad-Hoc Commands

```bash
# Check disk space
ansible -i inventory/hosts web_servers -a "df -h"

# Check Docker status
ansible -i inventory/hosts web_servers -a "docker ps"

# Restart application
ansible -i inventory/hosts web_servers -a "cd /home/ec2-user/multi-container-app && docker compose restart"
```

## Integration with Terraform

Use Ansible after Terraform provisions infrastructure:

1. **Provision with Terraform:**
   ```bash
   cd terraform
   terraform apply
   ```

2. **Get EC2 IP from Terraform output:**
   ```bash
   terraform output instance_public_ip
   ```

3. **Update Ansible inventory:**
   ```bash
   cd ../ansible
   # Add the IP to inventory/hosts
   ```

4. **Run Ansible:**
   ```bash
   ansible-playbook -i inventory/hosts site.yml
   ```

### Automated Integration

Create a script to automate this:

```bash
#!/bin/bash
# provision-and-deploy.sh

cd terraform
terraform apply -auto-approve

# Get EC2 IP
EC2_IP=$(terraform output -raw instance_public_ip)

cd ../ansible

# Update inventory dynamically
cat > inventory/hosts <<EOF
[web_servers]
app01 ansible_host=$EC2_IP ansible_user=ec2-user ansible_ssh_private_key_file=~/.ssh/my-key.pem

[all:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

# Wait for SSH to be ready
echo "Waiting for SSH to be ready..."
sleep 30

# Deploy
ansible-playbook -i inventory/hosts site.yml
```

## CI/CD Integration

### GitHub Actions Example

Add to `.github/workflows/deploy.yml`:

```yaml
name: Deploy with Ansible

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Ansible
        run: |
          pip3 install ansible
          ansible-galaxy collection install community.docker ansible.posix
      
      - name: Setup SSH
        run: |
          mkdir -p ~/.ssh
          echo "${{ secrets.SSH_PRIVATE_KEY }}" > ~/.ssh/deploy_key
          chmod 600 ~/.ssh/deploy_key
      
      - name: Create inventory
        run: |
          cat > ansible/inventory/hosts <<EOF
          [web_servers]
          app01 ansible_host=${{ secrets.EC2_HOST }} ansible_user=ec2-user ansible_ssh_private_key_file=~/.ssh/deploy_key
          EOF
      
      - name: Deploy application
        run: |
          cd ansible
          ansible-playbook -i inventory/hosts deploy.yml --vault-password-file <(echo "${{ secrets.VAULT_PASSWORD }}")
```

## Troubleshooting

### Connection Issues

**Problem:** Can't connect to EC2 instance

**Solutions:**
```bash
# Test SSH manually
ssh -i ~/.ssh/my-key.pem ec2-user@YOUR_EC2_IP

# Check security group allows SSH from your IP
# Use -vvv for debug output
ansible -i inventory/hosts web_servers -m ping -vvv
```

### Permission Denied

**Problem:** Permission denied when running Docker commands

**Solution:**
```bash
# Reset SSH connection after adding user to docker group
ansible-playbook -i inventory/hosts setup.yml

# Or manually: logout and login to EC2 instance
```

### Vault Password Issues

**Problem:** ERROR! Attempting to decrypt but no vault secrets found

**Solution:**
```bash
# Provide vault password
ansible-playbook -i inventory/hosts deploy.yml --ask-vault-pass

# Or use password file
ansible-playbook -i inventory/hosts deploy.yml --vault-password-file .vault_pass
```

### Application Not Accessible

**Problem:** Can't access app on port 5000

**Solutions:**
```bash
# Check firewall
ansible -i inventory/hosts web_servers -a "firewall-cmd --list-all"

# Check security group in AWS console
# Check containers are running
ansible -i inventory/hosts web_servers -a "docker ps"
```

### Role Not Found

**Problem:** ERROR! the role 'community.docker' was not found

**Solution:**
```bash
ansible-galaxy collection install community.docker ansible.posix
```

## Best Practices

1. **Use Ansible Vault for Secrets:**
   ```bash
   ansible-vault encrypt group_vars/all/vault.yml
   ```

2. **Test in Check Mode First:**
   ```bash
   ansible-playbook -i inventory/hosts deploy.yml --check
   ```

3. **Use Tags for Selective Runs:**
   ```bash
   ansible-playbook -i inventory/hosts site.yml --tags deploy
   ```

4. **Version Control:**
   - Commit playbooks and roles
   - DO NOT commit: inventory/hosts, .vault_pass, unencrypted secrets

5. **Idempotency:**
   - All playbooks are idempotent (safe to run multiple times)
   - No harm in re-running deployment

6. **Backup Before Changes:**
   ```bash
   ansible -i inventory/hosts web_servers -a "docker compose -f /home/ec2-user/multi-container-app/docker-compose.yml down"
   ```

## Security Considerations

1. **SSH Keys:** Use SSH keys, not passwords
2. **Vault:** Always encrypt sensitive variables
3. **Firewall:** Security role configures firewall rules
4. **Updates:** Automatic security updates enabled
5. **Root Login:** Root SSH login disabled
6. **Least Privilege:** Containers run as non-root users

## Resources

- [Ansible Documentation](https://docs.ansible.com/)
- [Ansible Best Practices](https://docs.ansible.com/ansible/latest/user_guide/playbooks_best_practices.html)
- [Docker Ansible Collection](https://docs.ansible.com/ansible/latest/collections/community/docker/)
- [Ansible Vault Guide](https://docs.ansible.com/ansible/latest/user_guide/vault.html)

## Support

For issues or questions:
1. Check playbook output for error messages
2. Run with `-vvv` for detailed debugging
3. Verify inventory configuration
4. Check AWS security groups and network ACLs
