#!/bin/bash
# =============================================================================
# Sync Terraform Outputs to Ansible Environment
# =============================================================================
# This script fetches Terraform outputs and creates/updates .env.ansible
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TERRAFORM_DIR="$SCRIPT_DIR/../terraform"
ENV_FILE="$SCRIPT_DIR/.env.ansible"

echo "=========================================="
echo "Syncing Terraform outputs to Ansible..."
echo "=========================================="

# Check if Terraform directory exists
if [ ! -d "$TERRAFORM_DIR" ]; then
    echo "❌ Error: Terraform directory not found at $TERRAFORM_DIR"
    exit 1
fi

# Check if Terraform state exists
if [ ! -f "$TERRAFORM_DIR/terraform.tfstate" ]; then
    echo "❌ Error: Terraform state not found. Run 'terraform apply' first."
    exit 1
fi

cd "$TERRAFORM_DIR"

# Get Terraform outputs
echo "Fetching Terraform outputs..."
INSTANCE_IP=$(terraform output -raw instance_public_ip 2>/dev/null)
SSH_KEY_PATH=$(terraform output -raw private_key_path 2>/dev/null)

if [ -z "$INSTANCE_IP" ]; then
    echo "❌ Error: Could not retrieve instance_public_ip from Terraform"
    exit 1
fi

if [ -z "$SSH_KEY_PATH" ]; then
    echo "❌ Error: Could not retrieve private_key_path from Terraform"
    exit 1
fi

# Create .env.ansible file
echo "Creating $ENV_FILE..."
cat > "$ENV_FILE" << EOF
# =============================================================================
# Ansible Environment Configuration
# =============================================================================
# Auto-generated from Terraform outputs on $(date)
# =============================================================================

# EC2 Instance Configuration
export ANSIBLE_HOST="$INSTANCE_IP"
export ANSIBLE_USER="ec2-user"
export ANSIBLE_SSH_KEY="$SSH_KEY_PATH"

# Ansible Configuration
export ANSIBLE_HOST_KEY_CHECKING=False
export ANSIBLE_TIMEOUT=30
EOF

chmod 600 "$ENV_FILE"

echo "✓ Environment file created: $ENV_FILE"
echo ""
echo "Configuration:"
echo "  Host: $INSTANCE_IP"
echo "  User: ec2-user"
echo "  Key:  $SSH_KEY_PATH"
echo ""
echo "=========================================="
echo "✓ Sync complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "  1. Source the environment: source .env.ansible"
echo "  2. Run Ansible: ./ansible.sh <command>"
