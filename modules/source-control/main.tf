# CodeCommit Module
# Source control layer

resource "aws_codecommit_repository" "main" {
  repository_name = var.repository_name
  description     = var.description
  default_branch  = "main"

  tags = var.tags
}

# CodeCommit Repository Triggers
resource "aws_codecommit_trigger" "main" {
  count = var.enable_triggers ? 1 : 0

  repository_name = aws_codecommit_repository.main.repository_name

  trigger {
    name            = "all"
    destination_arn = var.pipeline_arn
    branches        = ["main"]
    events          = ["all"]
  }
}