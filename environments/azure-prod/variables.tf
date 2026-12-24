variable "location" {
  type        = string
  default     = "eastus2"
  description = "Azure region for Phase 1 smoke test"
}

variable "resource_group_name" {
  type        = string
  default     = "rg-devops17-iac-smoke"
  description = "Resource group name for Phase 1 pipeline verification"
}

variable "environment" {
  type        = string
  default     = "prod"
  description = "Deployment environment tag"
}
