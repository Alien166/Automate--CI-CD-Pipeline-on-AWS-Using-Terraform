# Deployment Guide

This guide provides step-by-step instructions for deploying the AWS CI/CD Pipeline infrastructure.

## Prerequisites

Before starting, ensure you have:

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0 installed
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- An AWS account with sufficient permissions
- (Optional) A Slack workspace for notifications

## 📋 Step-by-Step Deployment

### Step 1: Clone and Setup

```bash
# Clone the repository
git clone <your-repository-url>
cd aws-pipeline

# Make sure you're in the correct directory
pwd
# Should show: /path/to/aws-pipeline
```

### Step 2: Configure AWS Credentials

Choose one of the following methods:

#### Option A: AWS CLI Configuration
```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Enter your default region (e.g., us-east-1)
# Enter your default output format (e.g., json)
```

#### Option B: Environment Variables
```bash
export AWS_ACCESS_KEY_ID="your-access-key-id"
export AWS_SECRET_ACCESS_KEY="your-secret-access-key"
export AWS_DEFAULT_REGION="us-east-1"
```

#### Option C: IAM Role 
If running on AWS infrastructure, attach an IAM role with appropriate permissions.

### Step 3: Customize Configuration

```bash
# Edit the configuration
nano terraform.tfvars
# or
vim terraform.tfvars
```


### Step 4: Initialize Terraform

```bash
# Initialize Terraform and download providers
terraform init

# Verify the configuration
terraform validate
```

### Step 5: Plan the Deployment

```bash
# Create an execution plan
terraform plan

# Review the plan carefully
# Ensure all resources look correct
```

### Step 6: Deploy the Infrastructure

```bash
# Apply the configuration
terraform apply

# Type 'yes' when prompted
# This will create all AWS resources
```

### Step 7: Verify Deployment

After deployment, verify the resources:

```bash
# Check S3 bucket
aws s3 ls

# Check CodeCommit repository
aws codecommit list-repositories

# Check CodePipeline
aws codepipeline list-pipelines

# Check CloudFront distribution
aws cloudfront list-distributions
```

### Step 8: Deploy Your Website

1. **Copy your website files** to the `website/` directory:

2. **Commit and push** to CodeCommit:
   ```bash
   # Add all files
   git add .

   # Commit changes
   git commit -m "Initial website deployment"

   # Push to trigger the pipeline
   git push origin main
   ```

3. **Monitor the pipeline** in the AWS Console:
   - Go to CodePipeline service
   - Find your pipeline
   - Watch the execution progress

##  Environment-Specific Deployments

### Development Environment

```bash
terraform apply -var-file="environments/dev.tfvars"
```

### Staging Environment

```bash
terraform apply -var-file="environments/staging.tfvars"
```

### Production Environment

```bash
terraform apply -var-file="environments/prod.tfvars"
```

##  Post-Deployment Configuration


### 3. Configure Build Process

Edit the buildspec files to match your build requirements:

#### For Node.js Projects

```yaml
# buildspecs/buildspec.yml
version: 0.2
phases:
  pre_build:
    commands:
      - echo Installing dependencies...
      - npm install
  build:
    commands:
      - echo Building application...
      - npm run build
  post_build:
    commands:
      - echo Deploying to S3...
      - aws s3 sync dist/ s3://$S3_BUCKET/
```

#### For Python Projects

```yaml
# buildspecs/buildspec.yml
version: 0.2
phases:
  pre_build:
    commands:
      - echo Installing dependencies...
      - pip install -r requirements.txt
  build:
    commands:
      - echo Building application...
      - python -m build
  post_build:
    commands:
      - echo Deploying to S3...
      - aws s3 sync build/ s3://$S3_BUCKET/
```

## 🔍 Troubleshooting

### Common Issues

#### 1. Permission Denied Errors

**Problem**: Terraform fails with permission errors.

**Solution**:
- Check your AWS credentials
- Ensure your IAM user has sufficient permissions
- Verify the AWS region is correct

#### 2. Resource Already Exists

**Problem**: S3 bucket or other resources already exist.

**Solution**:
- Change the project name in `terraform.tfvars`
- Or manually delete existing resources
- Or import existing resources into Terraform state

#### 3. Build Failures

**Problem**: CodeBuild fails during execution.

**Solution**:
- Check CloudWatch logs for detailed error messages
- Verify buildspec syntax
- Ensure all required files are present

#### 4. Pipeline Not Triggering

**Problem**: CodePipeline doesn't start automatically.

**Solution**:
- Check CodeCommit repository configuration
- Verify branch names match
- Check IAM permissions

### Debug Commands

```bash
# Check Terraform state
terraform show

# List all resources
terraform state list

# Check specific resource
terraform state show aws_s3_bucket.website

# Validate configuration
terraform validate

# Format configuration
terraform fmt -recursive
```

### Log Locations

- **CodeBuild Logs**: CloudWatch Logs → `/aws/codebuild/{project-name}`
- **CodePipeline Logs**: AWS Console → CodePipeline → Execution details
- **CloudFront Logs**: S3 bucket (if enabled)

##  Cleanup

To remove all resources:

```bash
# Destroy all resources
terraform destroy

# Type 'yes' when prompted
# This will delete all AWS resources created by Terraform
```

**Warning**: This will permanently delete all resources. Make sure you have backups if needed.

##  Monitoring

### CloudWatch Dashboards

Create custom dashboards to monitor:
- Pipeline execution times
- Build success rates
- CloudFront metrics
- S3 storage usage

### Alerts

Set up CloudWatch alarms for:
- Pipeline failures
- High error rates
- Storage thresholds
- Performance metrics
---