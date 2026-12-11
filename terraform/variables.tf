
variable "aws_region" {
  description = "AWS region for the application"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "serverless-survey"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
