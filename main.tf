# AWS CI/CD Pipeline with Terraform
# Main configuration file

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Local variables
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# S3 + CloudFront Module
module "hosting" {
  source = "./modules/hosting"
  
  bucket_name = "${var.project_name}-${var.environment}-${random_string.bucket_suffix.result}"
  domain_name = var.domain_name
  
  tags = local.common_tags
}

# IAM Module
module "iam" {
  source = "./modules/iam"
  
  project_name = var.project_name
  environment  = var.environment
  
  s3_bucket_arn       = module.hosting.bucket_arn
  codecommit_repo_arn = "arn:aws:codecommit:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:${var.project_name}-${var.environment}" # placeholder, not used with GitHub

  enable_notifications = var.enable_notifications
  sns_topic_arn        = module.notifications.topic_arn
  
  tags = local.common_tags
}

# CodeBuild Module
module "build" {
  source = "./modules/build"
  
  project_name = var.project_name
  environment  = var.environment
  
  service_role_arn = module.iam.codebuild_role_arn
  s3_bucket_name   = module.hosting.bucket_name
  s3_bucket_arn    = module.hosting.bucket_arn
  cloudfront_distribution_id = module.hosting.distribution_id
  
  build_image = var.build_image
  build_compute_type = var.build_compute_type
  build_timeout = var.build_timeout
  
  tags = local.common_tags
}

# CodePipeline Module (GitHub via CodeStar Connections)
module "pipeline" {
  source = "./modules/pipeline"
  
  project_name = var.project_name
  environment  = var.environment
  
  service_role_arn = module.iam.codepipeline_role_arn

  connection_arn           = var.connection_arn
  github_full_repository_id = var.github_full_repository_id
  github_branch             = var.github_branch

  codebuild_project_name = module.build.project_name
  test_project_name      = module.build.test_project_name
  s3_bucket_name         = module.hosting.bucket_name
  
  enable_approval      = var.environment == "prod"
  enable_notifications = var.enable_notifications
  sns_topic_arn        = module.notifications.topic_arn
  
  tags = local.common_tags
}

# SNS Notifications Module
module "notifications" {
  source = "./modules/notifications"
  
  project_name = var.project_name
  environment  = var.environment
  
  enable_notifications = var.enable_notifications
  notification_email = var.notification_email
  slack_webhook_url = var.slack_webhook_url
  pipeline_arn = module.pipeline.pipeline_arn
  
  tags = local.common_tags
}

# Random string for unique bucket naming
resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
  upper   = false
}
