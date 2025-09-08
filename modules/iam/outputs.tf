# Outputs for IAM module

output "codebuild_role_arn" {
  description = "ARN of the CodeBuild service role"
  value       = aws_iam_role.codebuild.arn
}

output "codebuild_role_name" {
  description = "Name of the CodeBuild service role"
  value       = aws_iam_role.codebuild.name
}

output "codepipeline_role_arn" {
  description = "ARN of the CodePipeline service role"
  value       = aws_iam_role.codepipeline.arn
}

output "codepipeline_role_name" {
  description = "Name of the CodePipeline service role"
  value       = aws_iam_role.codepipeline.name
}

output "events_role_arn" {
  description = "ARN of the CloudWatch Events service role"
  value       = var.enable_notifications ? aws_iam_role.events[0].arn : null
}

output "events_role_name" {
  description = "Name of the CloudWatch Events service role"
  value       = var.enable_notifications ? aws_iam_role.events[0].name : null
}
