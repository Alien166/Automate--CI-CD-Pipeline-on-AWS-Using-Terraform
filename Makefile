# AWS CI/CD Pipeline - Makefile
# Provides convenient commands for managing the infrastructure

.PHONY: help init plan apply destroy validate format clean status logs

# Default target
help: ## Show this help message
	@echo "AWS CI/CD Pipeline - Available Commands:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# Terraform commands
init: ## Initialize Terraform
	terraform init

validate: ## Validate Terraform configuration
	terraform validate

format: ## Format Terraform files
	terraform fmt -recursive

plan: ## Create Terraform execution plan
	terraform plan

apply: ## Apply Terraform configuration
	terraform apply

destroy: ## Destroy all resources
	terraform destroy

# Environment-specific deployments
dev: ## Deploy to development environment
	terraform apply -var-file="environments/dev.tfvars"

staging: ## Deploy to staging environment
	terraform apply -var-file="environments/staging.tfvars"

prod: ## Deploy to production environment
	terraform apply -var-file="environments/prod.tfvars"

# Utility commands
status: ## Show current status
	@echo "=== Terraform State ==="
	terraform show -json | jq -r '.values.root_module.resources[] | select(.type | startswith("aws_")) | "\(.type): \(.values.tags.Name // .values.name // "unnamed")"'
	@echo ""
	@echo "=== S3 Buckets ==="
	aws s3 ls
	@echo ""
	@echo "=== CodeCommit Repositories ==="
	aws codecommit list-repositories --query 'repositories[].repositoryName' --output table
	@echo ""
	@echo "=== CodePipelines ==="
	aws codepipeline list-pipelines --query 'pipelines[].name' --output table

logs: ## Show recent logs
	@echo "=== CodeBuild Logs ==="
	aws logs describe-log-groups --log-group-name-prefix "/aws/codebuild" --query 'logGroups[].logGroupName' --output table
	@echo ""
	@echo "=== Recent Pipeline Executions ==="
	aws codepipeline list-pipeline-executions --pipeline-name $(shell terraform output -raw codepipeline_name 2>/dev/null || echo "pipeline-not-found") --max-items 5 --query 'pipelineExecutionSummaries[].{Status:status,StartTime:startTime,ExecutionId:pipelineExecutionId}' --output table

# Website deployment
deploy-website: ## Deploy website files to S3
	@echo "Deploying website files..."
	aws s3 sync website/ s3://$(shell terraform output -raw s3_bucket_name)/
	@echo "Invalidating CloudFront cache..."
	aws cloudfront create-invalidation --distribution-id $(shell terraform output -raw cloudfront_distribution_id) --paths "/*"
	@echo "Website deployed successfully!"

# Cleanup commands
clean: ## Clean up temporary files
	rm -rf .terraform/
	rm -f *.tfplan
	rm -f *.tfstate.backup
	rm -f crash.log
	rm -f crash.*.log

clean-all: clean ## Clean up all temporary files and caches
	rm -rf .terraform/
	rm -f *.tfplan*
	rm -f *.tfstate*
	rm -f crash.log*
	rm -rf node_modules/
	rm -rf venv/
	rm -rf __pycache__/
	rm -rf dist/
	rm -rf build/

# Development commands
dev-setup: ## Setup development environment
	@echo "Setting up development environment..."
	cp terraform.tfvars.example terraform.tfvars
	@echo "Please edit terraform.tfvars with your configuration"
	@echo "Then run 'make init' and 'make plan'"

# Monitoring commands
monitor: ## Monitor pipeline status
	@echo "Monitoring pipeline status..."
	@while true; do \
		clear; \
		echo "=== Pipeline Status ==="; \
		aws codepipeline get-pipeline-state --name $(shell terraform output -raw codepipeline_name 2>/dev/null || echo "pipeline-not-found") --query 'stageStates[].{Stage:stageName,Status:latestExecution.status}' --output table; \
		echo ""; \
		echo "Press Ctrl+C to stop monitoring"; \
		sleep 10; \
	done

# Backup commands
backup-state: ## Backup Terraform state
	@echo "Backing up Terraform state..."
	cp terraform.tfstate terraform.tfstate.backup.$(shell date +%Y%m%d_%H%M%S)
	@echo "State backed up successfully!"

# Security commands
check-permissions: ## Check AWS permissions
	@echo "Checking AWS permissions..."
	@echo "=== S3 Permissions ==="
	aws s3 ls
	@echo "=== CodeCommit Permissions ==="
	aws codecommit list-repositories
	@echo "=== CodePipeline Permissions ==="
	aws codepipeline list-pipelines
	@echo "=== CloudFront Permissions ==="
	aws cloudfront list-distributions --query 'DistributionList.Items[].Id' --output table

# Cost estimation
cost: ## Estimate monthly costs
	@echo "=== Estimated Monthly Costs ==="
	@echo "S3 Storage: ~$1-5 (depending on content size)"
	@echo "CloudFront: ~$1-10 (depending on traffic)"
	@echo "CodeBuild: ~$5-20 (depending on build frequency)"
	@echo "CodePipeline: ~$1-5 (depending on executions)"
	@echo "CodeCommit: ~$1-5 (depending on repository size)"
	@echo "SNS: ~$0.50-2 (depending on notifications)"
	@echo ""
	@echo "Total estimated cost: $10-50/month"
	@echo "Note: Actual costs may vary based on usage"

# Documentation
docs: ## Generate documentation
	@echo "Generating documentation..."
	@echo "README.md - Main documentation"
	@echo "DEPLOYMENT.md - Deployment guide"
	@echo "Available at: https://github.com/your-repo/aws-pipeline"

# Test commands
test-config: ## Test Terraform configuration
	@echo "Testing Terraform configuration..."
	terraform validate
	terraform plan -detailed-exitcode
	@echo "Configuration test completed!"

# Quick start
quick-start: dev-setup init plan apply ## Quick start setup
	@echo "Quick start completed!"
	@echo "Next steps:"
	@echo "1. Edit terraform.tfvars with your configuration"
	@echo "2. Run 'make apply' to deploy"
	@echo "3. Run 'make deploy-website' to deploy your website"
