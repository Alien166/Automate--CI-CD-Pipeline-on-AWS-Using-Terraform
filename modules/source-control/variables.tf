# Variables for CodeCommit module

variable "repository_name" {
  description = "Name of the CodeCommit repository"
  type        = string
}

variable "description" {
  description = "Description of the CodeCommit repository"
  type        = string
  default     = ""
}

variable "enable_triggers" {
  description = "Enable CodeCommit triggers"
  type        = bool
  default     = true
}

variable "pipeline_arn" {
  description = "ARN of the CodePipeline to trigger"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
