#!/bin/bash
# =============================================================================
# Ansible Deployment Wrapper Script
# =============================================================================
# Simplifies common Ansible operations
# Automatically sources .env.ansible for configuration
# =============================================================================

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
ANSIBLE_DIR="$SCRIPT_DIR"
ENV_FILE="$SCRIPT_DIR/.env.ansible"
INVENTORY="$ANSIBLE_DIR/inventory/hosts"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Source environment file if it exists
if [ -f "$ENV_FILE" ]; then
    source "$ENV_FILE"
else
    echo -e "${YELLOW}Warning: .env.ansible not found${NC}"
    echo -e "Run ${GREEN}./sync-terraform-outputs.sh${NC} to generate it from Terraform outputs"
    echo ""
fi

print_usage() {
    cat <<EOF
${BLUE}Ansible Deployment Helper${NC}

Usage: $0 [command] [options]

Commands:
    setup       Initial server setup (security + docker)
    deploy      Deploy application
    update      Update application (pull images without rebuild)
    site        Complete setup + deploy
    status      Check application status
    stop        Stop application
    ping        Test connectivity to servers
    
Options:
    -v, --verbose          Verbose output
    -c, --check            Check mode (dry run)
    -h, --help             Show this help

Configuration:
    Run ./sync-terraform-outputs.sh to auto-generate .env.ansible from Terraform

Examples:
    # Sync from Terraform and run setup
    ./sync-terraform-outputs.sh
    $0 setup

    # Deploy application
    $0 deploy

    # Check mode with verbose output
    $0 deploy --check --verbose

EOF
}

# Check if ansible is installed
if ! command -v ansible-playbook &> /dev/null; then
    echo -e "${RED}Error: Ansible is not installed${NC}"
    echo "Install with: pip3 install ansible"
    exit 1
fi

# Check if environment variables are set
if [ -z "$ANSIBLE_HOST" ] || [ -z "$ANSIBLE_USER" ] || [ -z "$ANSIBLE_SSH_KEY" ]; then
    echo -e "${RED}Error: Required environment variables not set${NC}"
    echo -e "Run ${GREEN}./sync-terraform-outputs.sh${NC} to generate .env.ansible from Terraform"
    echo ""
    exit 1
fi

# Parse command
COMMAND="${1:-}"
shift || true

# Parse options
VERBOSE=""
CHECK_MODE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -v|--verbose)
            VERBOSE="-vvv"
            shift
            ;;
        -c|--check)
            CHECK_MODE="--check"
            shift
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            print_usage
            exit 1
            ;;
    esac
done

# Display configuration (quiet, single line)
echo -e "${BLUE}Target:${NC} ${GREEN}$ANSIBLE_HOST${NC} ${BLUE}User:${NC} ${GREEN}$ANSIBLE_USER${NC}"
echo ""

# Process inventory file with environment variables
PROCESSED_INVENTORY=$(mktemp)
trap "rm -f $PROCESSED_INVENTORY" EXIT
envsubst < "$INVENTORY" > "$PROCESSED_INVENTORY"

# Execute command
case "$COMMAND" in
    setup)
        ansible-playbook -i "$PROCESSED_INVENTORY" "$ANSIBLE_DIR/setup.yml" $VERBOSE $CHECK_MODE
        ;;
    deploy)
        ansible-playbook -i "$PROCESSED_INVENTORY" "$ANSIBLE_DIR/deploy.yml" $VERBOSE $CHECK_MODE
        ;;
    update)
        ansible-playbook -i "$PROCESSED_INVENTORY" "$ANSIBLE_DIR/update.yml" $VERBOSE $CHECK_MODE
        ;;
    site)
        ansible-playbook -i "$PROCESSED_INVENTORY" "$ANSIBLE_DIR/site.yml" $VERBOSE $CHECK_MODE
        ;;
    status)
        ansible-playbook -i "$PROCESSED_INVENTORY" "$ANSIBLE_DIR/status.yml" $VERBOSE
        ;;
    stop)
        ansible-playbook -i "$PROCESSED_INVENTORY" "$ANSIBLE_DIR/stop.yml" $VERBOSE
        ;;
    ping)
        ansible -i "$PROCESSED_INVENTORY" web_servers -m ping $VERBOSE
        ;;
    "")
        echo -e "${RED}Error: No command specified${NC}"
        print_usage
        exit 1
        ;;
    *)
        echo -e "${RED}Error: Unknown command: $COMMAND${NC}"
        print_usage
        exit 1
        ;;
esac

echo -e "${GREEN}✓ Done!${NC}"
