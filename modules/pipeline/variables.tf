# Variables for CodePipeline module

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
}

variable "service_role_arn" {
  description = "ARN of the service role for CodePipeline"
  type        = string
}

variable "connection_arn" {
  description = "CodeStar Connections ARN for GitHub"
  type        = string
}

variable "github_full_repository_id" {
  description = "GitHub repo in the form owner/repo"
  type        = string
}

variable "github_branch" {
  description = "GitHub branch name"
  type        = string
  default     = "main"
}

variable "codebuild_project_name" {
  description = "Name of the CodeBuild project"
  type        = string
}

variable "test_project_name" {
  description = "Name of the test CodeBuild project"
  type        = string
  default     = ""
}

variable "s3_bucket_name" {
  description = "Name of the S3 bucket for deployment"
  type        = string
}

variable "enable_approval" {
  description = "Enable manual approval stage"
  type        = bool
  default     = false
}

variable "enable_notifications" {
  description = "Enable CloudWatch notifications"
  type        = bool
  default     = true
}

variable "sns_topic_arn" {
  description = "ARN of the SNS topic for notifications"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
