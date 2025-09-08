# Outputs for CodeCommit module

output "repository_name" {
  description = "Name of the CodeCommit repository"
  value       = aws_codecommit_repository.main.repository_name
}

output "repository_arn" {
  description = "ARN of the CodeCommit repository"
  value       = aws_codecommit_repository.main.arn
}

output "repository_url" {
  description = "URL of the CodeCommit repository"
  value       = aws_codecommit_repository.main.clone_url_http
}

output "repository_ssh_url" {
  description = "SSH URL of the CodeCommit repository"
  value       = aws_codecommit_repository.main.clone_url_ssh
}

output "repository_id" {
  description = "ID of the CodeCommit repository"
  value       = aws_codecommit_repository.main.repository_id
}
