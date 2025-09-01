#!/bin/bash

# Alien Hunter Game Infrastructure Management Script
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
ACTION=""
ENVIRONMENT="prod"
AUTO_APPROVE=false

# Function to display usage
usage() {
    echo "Usage: $0 [plan|apply|destroy] [-e ENVIRONMENT] [--auto-approve]"
    echo "  plan            Show what Terraform will do"
    echo "  apply           Create/update infrastructure"
    echo "  destroy         Destroy all infrastructure"
    echo "  -e ENVIRONMENT  Environment name (default: prod)"
    echo "  --auto-approve  Skip interactive approval for apply/destroy"
    echo "  -h              Show this help message"
    exit 1
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        plan|apply|destroy)
            ACTION="$1"
            shift
            ;;
        -e|--environment)
            ENVIRONMENT="$2"
            shift 2
            ;;
        --auto-approve)
            AUTO_APPROVE=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option $1"
            usage
            ;;
    esac
done

# Check if action is provided
if [[ -z "$ACTION" ]]; then
    echo -e "${RED}Error: Action (plan/apply/destroy) is required${NC}"
    usage
fi

echo -e "${BLUE}🏗️  Managing Alien Hunter Game infrastructure...${NC}"

# Check if we're in the correct directory
if [[ ! -f "terraform/main.tf" ]]; then
    echo -e "${RED}Error: terraform/main.tf not found. Please run this script from the project root.${NC}"
    exit 1
fi

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}Error: Terraform is not installed. Please install it first.${NC}"
    echo -e "${YELLOW}Download from: https://www.terraform.io/downloads.html${NC}"
    exit 1
fi

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed. Please install it first.${NC}"
    exit 1
fi

# Check if AWS credentials are configured
if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${RED}Error: AWS credentials not configured. Please run 'aws configure' first.${NC}"
    exit 1
fi

# Change to terraform directory
cd terraform

# Initialize Terraform if needed
if [[ ! -d ".terraform" ]]; then
    echo -e "${YELLOW}🔧 Initializing Terraform...${NC}"
    terraform init
fi

# Check if terraform.tfvars exists
if [[ ! -f "terraform.tfvars" ]]; then
    echo -e "${YELLOW}⚠️  terraform.tfvars not found. Please create it from terraform.tfvars.example${NC}"
    echo -e "${BLUE}Example:${NC}"
    echo "cp terraform.tfvars.example terraform.tfvars"
    echo "# Then edit terraform.tfvars with your values"
    exit 1
fi

# Validate Terraform configuration
echo -e "${YELLOW}✅ Validating Terraform configuration...${NC}"
terraform validate

case $ACTION in
    plan)
        echo -e "${YELLOW}📋 Running Terraform plan...${NC}"
        terraform plan -var="environment=$ENVIRONMENT"
        ;;
    
    apply)
        echo -e "${YELLOW}🚀 Applying Terraform configuration...${NC}"
        if [[ "$AUTO_APPROVE" == true ]]; then
            terraform apply -var="environment=$ENVIRONMENT" -auto-approve
        else
            terraform apply -var="environment=$ENVIRONMENT"
        fi
        
        echo -e "${GREEN}🎉 Infrastructure deployment completed!${NC}"
        
        # Display outputs
        echo -e "${BLUE}📊 Infrastructure Details:${NC}"
        terraform output
        ;;
    
    destroy)
        echo -e "${RED}⚠️  This will destroy ALL infrastructure for the Alien Hunter Game!${NC}"
        echo -e "${RED}This action cannot be undone!${NC}"
        
        if [[ "$AUTO_APPROVE" == false ]]; then
            read -p "Are you sure you want to destroy all infrastructure? (yes/no): " confirmation
            if [[ "$confirmation" != "yes" ]]; then
                echo -e "${YELLOW}Destruction cancelled.${NC}"
                exit 0
            fi
        fi
        
        echo -e "${YELLOW}💥 Destroying infrastructure...${NC}"
        if [[ "$AUTO_APPROVE" == true ]]; then
            terraform destroy -var="environment=$ENVIRONMENT" -auto-approve
        else
            terraform destroy -var="environment=$ENVIRONMENT"
        fi
        
        echo -e "${GREEN}🗑️  Infrastructure destroyed successfully!${NC}"
        ;;
esac

# Return to original directory
cd ..

echo -e "${GREEN}✅ Infrastructure management completed!${NC}"