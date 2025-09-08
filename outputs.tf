output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = module.hosting.bucket_name
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = module.hosting.bucket_arn
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = module.hosting.distribution_id
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = module.hosting.domain_name
}

output "cloudfront_url" {
  description = "CloudFront distribution URL"
  value       = module.hosting.url
}

output "codebuild_project_name" {
  description = "CodeBuild project name"
  value       = module.build.project_name
}

output "codepipeline_name" {
  description = "CodePipeline name"
  value       = module.pipeline.pipeline_name
}

output "sns_topic_arn" {
  description = "SNS topic ARN for notifications"
  value       = module.notifications.topic_arn
}

output "website_url" {
  description = "Final website URL"
  value       = module.hosting.url
}
