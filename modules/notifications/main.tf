# SNS Notifications Module

# SNS Topic
resource "aws_sns_topic" "main" {
  count = var.enable_notifications ? 1 : 0
  name  = "${var.project_name}-${var.environment}-notifications"

  tags = var.tags
}

# SNS Topic Policy
resource "aws_sns_topic_policy" "main" {
  count = var.enable_notifications ? 1 : 0
  arn   = aws_sns_topic.main[0].arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCodePipelineToPublish"
        Effect    = "Allow"
        Principal = {
          Service = "codepipeline.amazonaws.com"
        }
        Action   = "sns:Publish"
        Resource = aws_sns_topic.main[0].arn
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      },
      {
        Sid       = "AllowEventsToPublish"
        Effect    = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action   = "sns:Publish"
        Resource = aws_sns_topic.main[0].arn
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })
}

# Email Subscription
resource "aws_sns_topic_subscription" "email" {
  count     = var.enable_notifications && var.notification_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.main[0].arn
  protocol  = "email"
  endpoint  = var.notification_email
}

# Slack Subscription (Lambda function)
resource "aws_lambda_function" "slack_notifier" {
  count = var.enable_notifications && var.slack_webhook_url != "" ? 1 : 0

  filename          = data.archive_file.slack_notifier[0].output_path
  function_name     = "${var.project_name}-${var.environment}-slack-notifier"
  role              = aws_iam_role.lambda_slack[0].arn
  handler           = "index.handler"
  source_code_hash  = data.archive_file.slack_notifier[0].output_base64sha256
  runtime           = "python3.9"
  timeout           = 30

  environment {
    variables = {
      SLACK_WEBHOOK_URL = var.slack_webhook_url
    }
  }

  tags = var.tags
}

# Lambda function code
data "archive_file" "slack_notifier" {
  count = var.enable_notifications && var.slack_webhook_url != "" ? 1 : 0

  type        = "zip"
  output_path = "/tmp/slack_notifier.zip"
  source {
    content  = templatefile("${path.module}/slack_notifier.py", { slack_webhook_url = var.slack_webhook_url })
    filename = "index.py"
  }
}

# Lambda IAM Role
resource "aws_iam_role" "lambda_slack" {
  count = var.enable_notifications && var.slack_webhook_url != "" ? 1 : 0
  name  = "${var.project_name}-${var.environment}-lambda-slack-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# Lambda IAM Policy
resource "aws_iam_role_policy" "lambda_slack" {
  count = var.enable_notifications && var.slack_webhook_url != "" ? 1 : 0
  name  = "${var.project_name}-${var.environment}-lambda-slack-policy"
  role  = aws_iam_role.lambda_slack[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# SNS Subscription for Lambda
resource "aws_sns_topic_subscription" "lambda" {
  count     = var.enable_notifications && var.slack_webhook_url != "" ? 1 : 0
  topic_arn = aws_sns_topic.main[0].arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.slack_notifier[0].arn
}

# Lambda Permission for SNS
resource "aws_lambda_permission" "allow_sns" {
  count         = var.enable_notifications && var.slack_webhook_url != "" ? 1 : 0
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.slack_notifier[0].function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.main[0].arn
}

# Data sources
data "aws_caller_identity" "current" {}
