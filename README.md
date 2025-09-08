# AWS CI/CD Pipeline with Terraform

A complete Infrastructure as Code (IaC) solution for automating CI/CD pipelines on AWS using Terraform. This project provides a production-ready setup with S3, CloudFront, CodeCommit, CodeBuild, CodePipeline, and comprehensive monitoring.

### Deployed Website

![Deployed Website](img/website.png)


##  Features

- **Static Website Hosting**: S3 + CloudFront with HTTPS and global CDN
- **Source Control**: CodeCommit repository for version control
- **Build & Test**: CodeBuild with automated testing capabilities
- **CI/CD Pipeline**: CodePipeline for orchestrated deployments
- **Security**: IAM roles with least privilege access
- **Monitoring**: SNS notifications with Slack integration
- **Multi-Environment**: Support for dev, staging, and production
- **Infrastructure as Code**: Fully managed with Terraform modules

##  Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configured
- AWS Account with appropriate permissions
- (Optional) Slack webhook URL for notifications

##  Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   CodeCommit    │───▶│   CodeBuild     │───▶│   CodePipeline  │
│   (Source)      │    │   (Build/Test)  │    │   (Orchestrate) │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                                        │
                                                        ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   CloudFront    │◀───│   S3 Bucket     │◀───│   Deploy Stage  │
│   (CDN)         │    │   (Private)     │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │
         ▼
┌─────────────────┐
│   End Users     │
│   (HTTPS)       │
└─────────────────┘
```

##  Quick Start

### 1. Clone the Repository

```bash
git clone <repository-url>
cd repository
```

### 2. Configure AWS Credentials

```bash
aws configure
# or set environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION=".."
```

### 3. Customize Configuration

Edit `terraform.tfvars` with your specific values:

### 4. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply
```

### 5. Deploy Your Website

After the infrastructure is created, you can deploy your static website:

```bash
# Copy your website files to the website/ directory
cp -r your-website-files/* website/

# Commit and push to CodeCommit
git add .
git commit -m "Initial website deployment"
git push origin main
```

##  Project Structure

```
aws-pipeline/
├── main.tf                          # Main Terraform configuration
├── variables.tf                     # Variable definitions
├── outputs.tf                       # Output definitions
├── terraform.tfvars.example         # Example variables file
├── environments/                    # Environment-specific configurations
│   ├── dev.tfvars
│   ├── staging.tfvars
│   └── prod.tfvars
├── modules/                         # Terraform modules
│   ├── hosting/                     # S3 + CloudFront
│   ├── source-control/              # CodeCommit
│   ├── build/                       # CodeBuild
│   ├── pipeline/                    # CodePipeline
│   ├── iam/                         # IAM roles and policies
│   └── notifications/               # SNS notifications
├── buildspecs/                      # CodeBuild buildspec files
│   ├── buildspec.yml
│   └── test-buildspec.yml
└── website/                         # Example static website
    ├── index.html
    ├── styles.css
    ├── script.js
    └── error.html
```

##  Configuration

### Environment-Specific Deployments

Deploy to different environments:

```bash
# Development
terraform apply -var-file="environments/dev.tfvars"

# Staging
terraform apply -var-file="environments/staging.tfvars"

# Production
terraform apply -var-file="environments/prod.tfvars"
```

##  Security Features

- **Private S3 Bucket**: Content only accessible via CloudFront
- **HTTPS Only**: CloudFront enforces HTTPS
- **Least Privilege IAM**: Minimal required permissions
- **Encryption**: S3 server-side encryption enabled
- **Access Logging**: CloudWatch logs for monitoring

##  Monitoring & Notifications

### SNS Notifications

The pipeline sends notifications for:
- Pipeline state changes (SUCCESS, FAILED, STARTED)
- Build failures
- Deployment status

### Slack Integration

Configure Slack notifications by setting the `slack_webhook_url` variable:

1. Create a Slack webhook in your workspace
2. Set the webhook URL in your `terraform.tfvars`
3. Deploy the infrastructure

### CloudWatch Logs

- CodeBuild logs: `/aws/codebuild/{project-name}`
- CodePipeline logs: Available in AWS Console

##  CI/CD Pipeline Flow

1. **Code Push**: Developer pushes code to CodeCommit
2. **Trigger**: CodePipeline automatically starts
3. **Test**: CodeBuild runs tests (if configured)
4. **Build**: CodeBuild builds the application
5. **Deploy**: CodePipeline deploys to S3
6. **Distribute**: CloudFront distributes globally
7. **Notify**: SNS sends notifications

##  Customization

### Adding Custom Build Steps

Edit `buildspecs/buildspec.yml`:

### Custom Domain Setup (Optional)

1. Set `domain_name` variable
2. Configure DNS to point to CloudFront
3. Add SSL certificate (handled by CloudFront)

##  Troubleshooting

### Debug Commands

```bash
# Check Terraform state
terraform show

# Validate configuration
terraform validate

# Check AWS resources
aws s3 ls
aws codecommit list-repositories
aws codepipeline list-pipelines
```

##  Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

##  Screenshots

### Terraform Plan

![Terraform Plan](img/terrafro-plan.png)

### Terraform Apply

![Terraform Apply](img/terrafro-apply.png)


## Ownership & Credits

- Owner: Abdeltawab Wagieh
- GitHub: https://github.com/Alien166
- Linkedin: https://www.linkedin.com/in/abdeltawab-wagieh-825958226
- Contact: abdeltawab1.wagieh@gmail.com

This project is owned and maintained by the person listed above. Please attribute appropriately if you fork or reuse.