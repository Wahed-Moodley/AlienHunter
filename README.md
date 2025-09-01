# 🛸 Alien Hunter Game

A vibrant, outer space-themed React game where players hunt aliens 👽, ostriches 🦓, and batman symbols 🦇 in a 60-second time challenge. Built with React and deployable via Terraform on AWS.

## 🎮 Game Features

- **60-second challenge**: Race against time to score points
- **Three target types**: Aliens, ostriches, and batman logos
- **Dynamic spawning**: Targets appear randomly across the screen
- **Witty messages**: Snarky feedback for hits, misses, and game completion
- **Outer space theme**: Animated starfield background and cosmic styling
- **Mobile responsive**: Optimized for touch devices
- **Score tracking**: Real-time scoring with witty end-game messages

## 🚀 Quick Start

### Local Development

1. **Install dependencies**:
   ```bash
   npm install
   ```

2. **Start development server**:
   ```bash
   npm start
   ```

3. **Open your browser** to `http://localhost:3000`

### Build for Production

```bash
npm run build
```

## 🏗️ Infrastructure & Deployment

This project includes complete AWS infrastructure as code using Terraform.

### Prerequisites

- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- [Terraform](https://www.terraform.io/downloads.html) installed
- An AWS account with permissions for S3, CloudFront, and Route53

### Infrastructure Setup

1. **Configure Terraform variables**:
   ```bash
   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

2. **Deploy infrastructure**:
   ```bash
   ./scripts/infrastructure.sh apply
   ```

3. **Deploy the game**:
   ```bash
   ./scripts/deploy.sh -b your-unique-bucket-name
   ```

### Infrastructure Components

- **S3 Bucket**: Static website hosting
- **CloudFront**: Global CDN for fast delivery
- **Route53**: DNS management (optional)
- **ACM Certificate**: SSL/TLS certificate (optional)

### Script Usage

#### Infrastructure Management
```bash
# Plan infrastructure changes
./scripts/infrastructure.sh plan

# Apply infrastructure
./scripts/infrastructure.sh apply

# Destroy infrastructure
./scripts/infrastructure.sh destroy

# Use different environment
./scripts/infrastructure.sh apply -e staging
```

#### Application Deployment
```bash
# Deploy to S3 bucket
./scripts/deploy.sh -b your-bucket-name

# Build only (no deployment)
./scripts/deploy.sh --build-only

# Deploy to different region
./scripts/deploy.sh -b your-bucket-name -r us-west-2
```

## 🎯 Game Rules

1. **Objective**: Click/tap on aliens 👽, ostriches 🦓, and batman symbols 🦇
2. **Time Limit**: 60 seconds to score as many points as possible
3. **Scoring**: +10 points per successful hit
4. **Targets**: Appear randomly and disappear after 2-4 seconds
5. **Feedback**: Witty messages for hits, misses, and final scores

## 🛠️ Technology Stack

- **Frontend**: React 18, CSS3 with animations
- **Infrastructure**: Terraform, AWS S3, CloudFront, Route53
- **Deployment**: Bash scripts for automated deployment
- **Styling**: CSS Grid, Flexbox, CSS animations

## 📁 Project Structure

```
alien-hunter-game/
├── src/                    # React application source
│   ├── App.js             # Main game component
│   ├── App.css            # Game styling and animations
│   └── index.js           # React entry point
├── terraform/             # Infrastructure as Code
│   ├── main.tf           # Main Terraform configuration
│   ├── variables.tf      # Input variables
│   ├── outputs.tf        # Output values
│   └── terraform.tfvars.example
├── scripts/              # Deployment and management scripts
│   ├── deploy.sh         # Application deployment
│   └── infrastructure.sh # Infrastructure management
├── public/               # Static assets
└── package.json          # NPM configuration
```

## 🌐 Custom Domain (Optional)

To use a custom domain:

1. Set `domain_name` in `terraform.tfvars`
2. Run `./scripts/infrastructure.sh apply`
3. Update your domain's nameservers to Route53 (if not already using AWS)

## 🔧 Environment Variables

Terraform variables (in `terraform.tfvars`):
- `bucket_name`: S3 bucket name (must be globally unique)
- `aws_region`: AWS region for deployment
- `environment`: Environment name (prod, staging, dev)
- `domain_name`: Custom domain (optional)

## 🎨 Customization

- **Targets**: Modify `TARGET_TYPES` and `targetEmojis` in `App.js`
- **Messages**: Update `wittyMessages` object for different responses
- **Styling**: Edit `App.css` for visual customization
- **Game Logic**: Adjust spawn rates, timing, and scoring in `App.js`

## 📱 Mobile Support

The game is fully responsive and optimized for mobile devices with touch controls and appropriate scaling.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📜 License

MIT License - feel free to use this project for your own alien hunting adventures!

## 🚀 Deploy Now

Ready to hunt some aliens? Follow the quick start guide above and get your cosmic hunting ground online in minutes!