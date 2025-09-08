# Outputs for SNS Notifications module

output "topic_arn" {
  description = "ARN of the SNS topic"
  value       = var.enable_notifications ? aws_sns_topic.main[0].arn : null
}

output "topic_name" {
  description = "Name of the SNS topic"
  value       = var.enable_notifications ? aws_sns_topic.main[0].name : null
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function for Slack notifications"
  value       = var.enable_notifications && var.slack_webhook_url != "" ? aws_lambda_function.slack_notifier[0].arn : null
}

output "lambda_function_name" {
  description = "Name of the Lambda function for Slack notifications"
  value       = var.enable_notifications && var.slack_webhook_url != "" ? aws_lambda_function.slack_notifier[0].function_name : null
}
