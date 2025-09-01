#!/bin/bash

# Alien Hunter Game Deployment Script
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
ENVIRONMENT="prod"
BUCKET_NAME=""
AWS_REGION="us-east-1"
BUILD_ONLY=false

# Function to display usage
usage() {
    echo "Usage: $0 -b BUCKET_NAME [-e ENVIRONMENT] [-r AWS_REGION] [--build-only]"
    echo "  -b BUCKET_NAME    S3 bucket name for deployment (required)"
    echo "  -e ENVIRONMENT    Environment (default: prod)"
    echo "  -r AWS_REGION     AWS region (default: us-east-1)"
    echo "  --build-only      Only build the app, don't deploy"
    echo "  -h                Show this help message"
    exit 1
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -b|--bucket)
            BUCKET_NAME="$2"
            shift 2
            ;;
        -e|--environment)
            ENVIRONMENT="$2"
            shift 2
            ;;
        -r|--region)
            AWS_REGION="$2"
            shift 2
            ;;
        --build-only)
            BUILD_ONLY=true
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

# Check if bucket name is provided (required unless build-only)
if [[ -z "$BUCKET_NAME" && "$BUILD_ONLY" == false ]]; then
    echo -e "${RED}Error: Bucket name is required unless --build-only is specified${NC}"
    usage
fi

echo -e "${BLUE}🚀 Starting Alien Hunter Game deployment...${NC}"

# Check if we're in the correct directory
if [[ ! -f "package.json" ]]; then
    echo -e "${RED}Error: package.json not found. Please run this script from the project root.${NC}"
    exit 1
fi

# Install dependencies if node_modules doesn't exist
if [[ ! -d "node_modules" ]]; then
    echo -e "${YELLOW}📦 Installing dependencies...${NC}"
    npm install
fi

# Build the React app
echo -e "${YELLOW}🔨 Building React application...${NC}"
npm run build

if [[ "$BUILD_ONLY" == true ]]; then
    echo -e "${GREEN}✅ Build completed successfully!${NC}"
    echo -e "${BLUE}Build artifacts are in the 'build' directory${NC}"
    exit 0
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

# Check if S3 bucket exists
echo -e "${YELLOW}🔍 Checking if S3 bucket exists...${NC}"
if ! aws s3 ls "s3://$BUCKET_NAME" --region "$AWS_REGION" &> /dev/null; then
    echo -e "${RED}Error: S3 bucket '$BUCKET_NAME' does not exist or you don't have access to it.${NC}"
    echo -e "${YELLOW}Please create the bucket using Terraform or AWS console first.${NC}"
    exit 1
fi

# Sync build files to S3
echo -e "${YELLOW}📤 Uploading files to S3 bucket: $BUCKET_NAME...${NC}"
aws s3 sync build/ "s3://$BUCKET_NAME" \
    --region "$AWS_REGION" \
    --delete \
    --cache-control "public, max-age=31536000" \
    --exclude "*.html" \
    --exclude "service-worker.js" \
    --exclude "manifest.json"

# Upload HTML files with shorter cache control
echo -e "${YELLOW}📤 Uploading HTML files with shorter cache...${NC}"
aws s3 sync build/ "s3://$BUCKET_NAME" \
    --region "$AWS_REGION" \
    --cache-control "public, max-age=0, must-revalidate" \
    --content-type "text/html" \
    --include "*.html"

# Upload service worker and manifest with shorter cache
aws s3 sync build/ "s3://$BUCKET_NAME" \
    --region "$AWS_REGION" \
    --cache-control "public, max-age=0, must-revalidate" \
    --include "service-worker.js" \
    --include "manifest.json"

# Get CloudFront distribution ID if it exists
echo -e "${YELLOW}🔍 Looking for CloudFront distribution...${NC}"
DISTRIBUTION_ID=""
if command -v terraform &> /dev/null && [[ -f "terraform/terraform.tfstate" ]]; then
    DISTRIBUTION_ID=$(cd terraform && terraform output -raw cloudfront_distribution_id 2>/dev/null || echo "")
fi

# If we couldn't get it from Terraform, try to find it by origin domain
if [[ -z "$DISTRIBUTION_ID" ]]; then
    BUCKET_DOMAIN="$BUCKET_NAME.s3-website-$AWS_REGION.amazonaws.com"
    DISTRIBUTION_ID=$(aws cloudfront list-distributions \
        --query "DistributionList.Items[?Origins.Items[?DomainName=='$BUCKET_DOMAIN']].Id" \
        --output text 2>/dev/null || echo "")
fi

# Invalidate CloudFront cache if distribution found
if [[ -n "$DISTRIBUTION_ID" && "$DISTRIBUTION_ID" != "None" ]]; then
    echo -e "${YELLOW}🔄 Invalidating CloudFront cache (Distribution: $DISTRIBUTION_ID)...${NC}"
    aws cloudfront create-invalidation \
        --distribution-id "$DISTRIBUTION_ID" \
        --paths "/*" \
        --query 'Invalidation.Id' \
        --output text
    echo -e "${GREEN}✅ CloudFront invalidation created${NC}"
else
    echo -e "${YELLOW}⚠️  No CloudFront distribution found. Skipping cache invalidation.${NC}"
fi

# Get website URL
if [[ -n "$DISTRIBUTION_ID" && "$DISTRIBUTION_ID" != "None" ]]; then
    CLOUDFRONT_DOMAIN=$(aws cloudfront get-distribution \
        --id "$DISTRIBUTION_ID" \
        --query 'Distribution.DomainName' \
        --output text 2>/dev/null || echo "")
    if [[ -n "$CLOUDFRONT_DOMAIN" ]]; then
        WEBSITE_URL="https://$CLOUDFRONT_DOMAIN"
    else
        WEBSITE_URL="http://$BUCKET_NAME.s3-website-$AWS_REGION.amazonaws.com"
    fi
else
    WEBSITE_URL="http://$BUCKET_NAME.s3-website-$AWS_REGION.amazonaws.com"
fi

echo -e "${GREEN}🎉 Deployment completed successfully!${NC}"
echo -e "${BLUE}🌐 Website URL: $WEBSITE_URL${NC}"
echo -e "${BLUE}🎮 Your Alien Hunter Game is now live!${NC}"